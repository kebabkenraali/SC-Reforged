#!/usr/bin/env python3
"""Eristetty DOSBox-X -oracle-instanssi.

Jokainen instanssi saa oman TCP-portin, komentojonon, lokit ja captures-
hakemiston, jotta rinnakkaiset sessiot (tai toiset projektit) eivät mene
ristiin. Instanssin tila: build/oracle_instances/<nimi>/instance.json.

Käyttö:
    python tools/oracle_instance.py start            # nimi: oletus
    python tools/oracle_instance.py start --name a1  # nimetty instanssi
    python tools/oracle_instance.py list
    python tools/oracle_instance.py stop --name a1

Instanssin portti ja jono saa muut työkalut instance.json:sta, esim.
    python tools/dbx_control.py exec "EV EIP" --port 5161
"""
from __future__ import annotations

import argparse
import json
import re
import socket
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INSTANCES = ROOT / "build" / "oracle_instances"
TEMPLATE = ROOT / "tmp" / "dos_oracle" / "dbx" / "dbx_instance_template.conf"
DOSBOX = ROOT / "tools" / "dosbox-x" / "bin" / "x64" / "Release" / "dosbox-x.exe"
PORT_FIRST = 5160
PORT_LAST = 5199


def _port_free(port: int) -> bool:
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    try:
        s.bind(("127.0.0.1", port))
        return True
    except OSError:
        return False
    finally:
        s.close()


def _instance_dir(name: str) -> Path:
    safe = re.sub(r"[^A-Za-z0-9_.-]", "_", name)
    return INSTANCES / safe


def _alive(pid: int) -> bool:
    try:
        out = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/NH"],
                             capture_output=True, text=True).stdout
        return str(pid) in out
    except OSError:
        return False


def _used_ports() -> set[int]:
    used: set[int] = set()
    if INSTANCES.is_dir():
        for js in INSTANCES.glob("*/instance.json"):
            try:
                d = json.loads(js.read_text(encoding="utf-8"))
            except (OSError, ValueError):
                continue
            if any(_alive(int(p)) for p in d.get("pids", []) if p):
                used.add(int(d.get("port", -1)))
    return used


def _write_conf(src: Path, dst: Path, port: int, inst: Path) -> None:
    text = src.read_text(encoding="utf-8", errors="replace")
    text = re.sub(r"(?m)^mcp_server\s*=.*$", lambda _m: f"mcp_server = {port}", text)
    logs = inst / "logs"
    logs.mkdir(parents=True, exist_ok=True)
    (inst / "captures").mkdir(parents=True, exist_ok=True)
    text = re.sub(r"(?m)^logfile\s*=.*$", lambda _m: f"logfile = {logs / 'dosbox-x.log'}", text)
    text = re.sub(r"(?m)^captures\s*=.*$", lambda _m: f"captures = {inst / 'captures'}", text)
    dst.write_text(text, encoding="utf-8")


def cmd_start(args: argparse.Namespace) -> int:
    name = args.name
    inst = _instance_dir(name)
    meta = inst / "instance.json"
    if meta.exists():
        d = json.loads(meta.read_text(encoding="utf-8"))
        if any(_alive(int(p)) for p in d.get("pids", []) if p):
            print(f"instanssi '{name}' on jo käynnissä (portti {d.get('port')}). "
                  f"Pysäytä: oracle_instance.py stop --name {name}", file=sys.stderr)
            return 1
    inst.mkdir(parents=True, exist_ok=True)
    queue = inst / "queue"
    queue.mkdir(exist_ok=True)

    used = _used_ports()
    port = args.port
    if port is None:
        port = next((p for p in range(PORT_FIRST, PORT_LAST + 1)
                     if p not in used and _port_free(p)), None)
        if port is None:
            print("vapaa portti ei löytynyt väliltä 5160-5199", file=sys.stderr)
            return 1
    elif not _port_free(port):
        print(f"portti {port} on varattu", file=sys.stderr)
        return 1

    conf = inst / "dosbox.conf"
    _write_conf(TEMPLATE, conf, port, inst)

    flags = subprocess.CREATE_NO_WINDOW if sys.platform == "win32" else 0
    bridge = subprocess.Popen(
        [sys.executable, str(ROOT / "tools" / "dbx_control.py"), "serve",
         "--port", str(port), "--queue", str(queue), "--timeout", str(args.timeout)],
        cwd=str(inst), creationflags=flags,
        stdout=open(inst / "logs" / "bridge.out.log", "a", encoding="utf-8"),
        stderr=subprocess.STDOUT)
    time.sleep(1.0)
    dosbox = subprocess.Popen(
        [str(DOSBOX), "-conf", str(conf)], cwd=str(inst),
        creationflags=flags)
    meta.write_text(json.dumps({
        "name": name, "port": port, "queue": str(queue), "conf": str(conf),
        "pids": [bridge.pid, dosbox.pid],
        "started": time.strftime("%Y-%m-%dT%H:%M:%S"),
    }, indent=2), encoding="utf-8")
    print(f"instanssi '{name}' käynnistetty: portti {port}, jono {queue}")
    print(f"  DOSBox-X yhdistää siltaan automaattisesti; pelaa ikkunassa.")
    print(f"  Ohjaa: python tools/oracle_instance.py send --name {name} \"EXEC EV EIP\"")
    return 0


def cmd_send(args: argparse.Namespace) -> int:
    inst = _instance_dir(args.name)
    meta = inst / "instance.json"
    if not meta.exists():
        print(f"instanssia '{args.name}' ei ole", file=sys.stderr)
        return 1
    d = json.loads(meta.read_text(encoding="utf-8"))
    if not any(_alive(int(p)) for p in d.get("pids", []) if p):
        print(f"instanssi '{args.name}' ei ole käynnissä", file=sys.stderr)
        return 1
    queue = Path(d["queue"])
    queue.mkdir(parents=True, exist_ok=True)
    fname = f"cmd_{int(time.time() * 1000):013d}"
    cmd = queue / f"{fname}.cmd"
    cmd.write_text(args.lines.replace("\\n", "\n") + "\n", encoding="utf-8")
    out = queue / f"{fname}.out"
    deadline = time.time() + args.timeout
    while time.time() < deadline:
        if out.exists():
            text = out.read_text(encoding="utf-8", errors="replace")
            try:
                out.unlink()
            except OSError:
                pass
            print(text)
            return 0 if text.startswith("OK") else 2
        time.sleep(0.1)
    print(f"ei vastausta {args.timeout:.0f} s – jääkö komento jonoosi?", file=sys.stderr)
    return 1


def cmd_list(_args: argparse.Namespace) -> int:
    if not INSTANCES.is_dir():
        print("ei instansseja")
        return 0
    for js in sorted(INSTANCES.glob("*/instance.json")):
        d = json.loads(js.read_text(encoding="utf-8"))
        alive = any(_alive(int(p)) for p in d.get("pids", []) if p)
        print(f"{d['name']:<12} portti {d['port']:<5} {'KÄYNNISSÄ' if alive else 'pysäytetty'}  {d['queue']}")
    return 0


def cmd_stop(args: argparse.Namespace) -> int:
    inst = _instance_dir(args.name)
    meta = inst / "instance.json"
    if not meta.exists():
        print(f"instanssia '{args.name}' ei ole", file=sys.stderr)
        return 1
    d = json.loads(meta.read_text(encoding="utf-8"))
    for pid in d.get("pids", []):
        if pid and _alive(int(pid)):
            subprocess.run(["taskkill", "/PID", str(pid), "/T", "/F"],
                           capture_output=True)
            print(f"pysäytetty PID {pid}")
    meta.unlink()
    print(f"instanssi '{args.name}' pysäytetty")
    return 0


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    st = sub.add_parser("start")
    st.add_argument("--name", default="oletus")
    st.add_argument("--port", type=int, default=None)
    st.add_argument("--timeout", type=float, default=7200.0)
    sub.add_parser("list")
    se = sub.add_parser("send")
    se.add_argument("lines", help='esim. "PING\\nEXEC EV EIP" (\\n = rivinvaihto)')
    se.add_argument("--name", default="oletus")
    se.add_argument("--timeout", type=float, default=30.0)
    sp = sub.add_parser("stop")
    sp.add_argument("--name", default="oletus")
    args = ap.parse_args()
    raise SystemExit({"start": cmd_start, "list": cmd_list, "send": cmd_send,
                      "stop": cmd_stop}[args.cmd](args))


if __name__ == "__main__":
    main()
