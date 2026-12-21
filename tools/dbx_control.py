#!/usr/bin/env python3
"""Ohjaa DOSBox-X:n debuggeria suoraan sen tekstiprotokollalla.

DOSBox-X toimii TCP-asiakkaana: se yhdistää osoitteeseen 127.0.0.1:<port>
ja odottaa rivipohjaista protokollaa:

    REQ <id> PING
    REQ <id> BREAK
    REQ <id> EXEC <debugger-komento>

Vastaus:
    BEGIN <id> OK
    ... (debuggerin tulostus)
    END <id>

Käyttö:
    python tools/dbx_control.py ping
    python tools/dbx_control.py break
    python tools/dbx_control.py exec "CPU"
    python tools/dbx_control.py batch "PING" "BREAK" "EXEC CPU" "EXEC MEMDUMPBIN 8029:0004 100 C:\\...\\dump.bin"

batch pitää YHDEN yhteyden auki kaikille komennoille – DOSBox-X ei
välttämättä yhdistä uudelleen yhteyden katkettua, joten batch on suositeltu
tapa useaan komentoon.

Huom:
- Käynnistä tämä työkalu ensin; DOSBox-X yhdistää taustalla uudelleen.
- BREAK pysäyttää emulaation debuggeriin; EXEC RUN jatkaa suoritusta.
- Vain yksi pyyntö kerrallaan.
"""
from __future__ import annotations

import argparse
import socket
import sys
from pathlib import Path

DEFAULT_PORT = 5151


def connect(port: int, timeout: float) -> socket.socket:
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", port))
    srv.listen(1)
    srv.settimeout(timeout)
    print(f"kuunnellaan 127.0.0.1:{port} (DOSBox-X yhdistää)…", file=sys.stderr)
    try:
        conn, addr = srv.accept()
    except socket.timeout:
        srv.close()
        raise
    finally:
        srv.close()
    conn.settimeout(timeout)
    print(f"yhteys: {addr[0]}:{addr[1]}", file=sys.stderr)
    return conn


def run_request(conn: socket.socket, req_id: int, request: str) -> tuple[bool, list[str]]:
    conn.sendall(f"REQ {req_id} {request}\n".encode("latin-1"))
    buf = b""
    out: list[str] = []
    ok = False
    while True:
        chunk = conn.recv(4096)
        if not chunk:
            return ok, out
        buf += chunk
        while b"\n" in buf:
            line, buf = buf.split(b"\n", 1)
            text = line.decode("latin-1").rstrip("\r")
            if text.startswith(f"BEGIN {req_id}"):
                ok = text.endswith("OK")
                continue
            if text.startswith(f"END {req_id}"):
                return ok, out
            out.append(text)


def serve(port: int, timeout: float, queue_dir: Path) -> int:
    """Pidä yksi yhteys auki ja suorita komennot <queue_dir>/*.cmd-tiedostoista.

    Tiedosto voi sisältää useita rivejä (yksi debugger-pyyntö per rivi) ja
    REPEAT <n> <pyyntö> -makron. Vastaukset kirjoitetaan samannimiseen .out-
    tiedostoon ja .cmd poistetaan. Rivi QUIT lopettaa palvelun.
    """
    import time

    queue_dir.mkdir(parents=True, exist_ok=True)
    req_id = 0
    conn = None
    while True:
        if conn is None:
            try:
                conn = connect(port, timeout)
            except socket.timeout:
                continue
            print("serve: yhteys muodostettu, seurataan jonoa", flush=True)
        try:
            for f in sorted(queue_dir.glob("*.cmd")):
                raw = f.read_text(encoding="utf-8").splitlines()
                lines: list[str] = []
                for ln in raw:
                    ln = ln.strip()
                    if not ln or ln.startswith("#"):
                        continue
                    if ln.startswith("REPEAT "):
                        _, n, rest = ln.split(" ", 2)
                        lines.extend([rest] * int(n))
                    else:
                        lines.append(ln)
                outs: list[str] = []
                ok_all = True
                for ln in lines:
                    if ln == "QUIT":
                        f.with_suffix(".out").write_text("OK\nLOPETETAAN\n", encoding="utf-8")
                        f.unlink()
                        conn.close()
                        return 0
                    req_id += 1
                    ok, out = run_request(conn, req_id, ln)
                    ok_all &= ok
                    outs.append(f"$ {ln}")
                    outs.extend(out)
                f.with_suffix(".out").write_text(("OK\n" if ok_all else "ERR\n")
                                                 + "\n".join(outs), encoding="utf-8")
                f.unlink()
            time.sleep(0.2)
        except (ConnectionResetError, BrokenPipeError, OSError) as exc:
            print(f"serve: yhteys katkesi ({exc}); odotetaan uutta yhteyttä", flush=True)
            try:
                conn.close()
            except OSError:
                pass
            conn = None


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["ping", "break", "exec", "batch", "serve"])
    ap.add_argument("arg", nargs="*", help='EXEC-komento tai batch-komennot')
    ap.add_argument("--port", type=int, default=DEFAULT_PORT)
    ap.add_argument("--timeout", type=float, default=30.0)
    ap.add_argument("--queue", type=Path, default=Path("build/dbx_queue"))
    args = ap.parse_args()

    if args.cmd == "serve":
        raise SystemExit(serve(args.port, args.timeout, args.queue))

    if args.cmd == "batch":
        if not args.arg:
            raise SystemExit("batch vaatii komennot, esim. \"PING\" \"BREAK\"")
        requests = list(args.arg)
    elif args.cmd == "ping":
        requests = ["PING"]
    elif args.cmd == "break":
        requests = ["BREAK"]
    else:
        if not args.arg:
            raise SystemExit('exec vaatii komennon, esim. "CPU"')
        requests = ["EXEC " + " ".join(args.arg)]

    try:
        conn = connect(args.port, args.timeout)
    except socket.timeout:
        raise SystemExit(f"ei yhteyttä {args.timeout}s aikana – onko DOSBox-X käynnissä?")
    rc = 0
    try:
        for i, request in enumerate(requests, start=1):
            print(f"--- [{i}/{len(requests)}] {request}", file=sys.stderr)
            ok, out = run_request(conn, i, request)
            print("\n".join(out))
            if not ok:
                rc = 2
    except socket.timeout:
        print("aikakatkaisu", file=sys.stderr)
        rc = 1
    finally:
        conn.close()
    raise SystemExit(rc)


if __name__ == "__main__":
    main()
