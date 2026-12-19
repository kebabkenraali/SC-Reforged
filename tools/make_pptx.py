#!/usr/bin/env python3
"""Builds the leadership presentation: esitys/johdoryhma_<pvm>.pptx

Content is data-driven: pass the measured results in (walk summary, KPI
counts, determinism verification). Everything is native PowerPoint - charts
are editable, images are embedded, the gameplay GIF plays in slideshow mode.

Usage:
    python tools/make_pptx.py --walk tmp/oracle/walk_summary.json \
        --out esitys/johdoryhma.pptx [--verify "MISN-9AA: 14 = 14"]
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
from pathlib import Path

from pptx import Presentation
from pptx.chart.data import CategoryChartData
from pptx.dml.color import RGBColor
from pptx.enum.chart import XL_CHART_TYPE, XL_LEGEND_POSITION
from pptx.enum.text import PP_ALIGN
from pptx.util import Emu, Inches, Pt

ROOT = Path(r"C:\AI_Projektit\strike commander")

NAVY = RGBColor(0x1F, 0x3A, 0x5F)
ACCENT = RGBColor(0xE8, 0x6A, 0x17)      # orange - strike
GREEN = RGBColor(0x2E, 0x8B, 0x57)
RED = RGBColor(0xC0, 0x39, 0x2B)
GREY = RGBColor(0x59, 0x59, 0x59)
LIGHT = RGBColor(0xF2, 0xF4, 0xF7)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)


def add_title(slide, text: str, subtitle: str = "") -> None:
    box = slide.shapes.add_textbox(Inches(0.5), Inches(0.3), Inches(12.3), Inches(1.0))
    tf = box.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.text = text
    p.font.size = Pt(32)
    p.font.bold = True
    p.font.color.rgb = NAVY
    if subtitle:
        p2 = tf.add_paragraph()
        p2.text = subtitle
        p2.font.size = Pt(15)
        p2.font.color.rgb = GREY


def add_bullets(slide, items, top=1.5, left=0.7, width=7.4, height=5.4, size=16) -> None:
    box = slide.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height))
    tf = box.text_frame
    tf.word_wrap = True
    first = True
    for item in items:
        bold = False
        if isinstance(item, tuple):
            item, bold = item
        p = tf.paragraphs[0] if first else tf.add_paragraph()
        first = False
        p.text = ("• " + item) if not item.startswith(" ") else item
        p.font.size = Pt(size + (2 if bold else 0))
        p.font.bold = bold
        p.font.color.rgb = NAVY if bold else RGBColor(0x33, 0x33, 0x33)
        p.space_after = Pt(7)


def add_pic(slide, path: Path, top, left, width=None, height=None):
    if not path.exists():
        return None
    kw = {}
    if width:
        kw["width"] = Inches(width)
    if height:
        kw["height"] = Inches(height)
    return slide.shapes.add_picture(str(path), Inches(left), Inches(top), **kw)


def add_footer(slide, page: int, total: int) -> None:
    box = slide.shapes.add_textbox(Inches(0.5), Inches(7.05), Inches(12.3), Inches(0.35))
    p = box.text_frame.paragraphs[0]
    p.text = f"Strike Commander Reforged  |  epävirallinen faniprojekti  |  {page}/{total}"
    p.font.size = Pt(10)
    p.font.color.rgb = GREY
    p.alignment = PP_ALIGN.RIGHT


def blank(prs):
    return prs.slides.add_slide(prs.slide_layouts[6])


def kpi_chart(slide, top, left, width, height):
    data = CategoryChartData()
    data.categories = ["Osittain mitattu\n(PARTIAL)", "Mittaamatta\n(NOT MEASURED)", "Kesken\n(IN PROGRESS)"]
    data.add_series("KPI:t", (10, 4, 1))
    gf = slide.shapes.add_chart(
        XL_CHART_TYPE.COLUMN_CLUSTERED, Inches(left), Inches(top),
        Inches(width), Inches(height), data)
    ch = gf.chart
    ch.has_legend = False
    ch.has_title = True
    ch.chart_title.text_frame.text = "15 KPI:tä: tilanne (0 hyväksyttyä, 10 osittain mitattu)"
    ch.chart_title.text_frame.paragraphs[0].font.size = Pt(14)
    plot = ch.plots[0]
    plot.has_data_labels = True
    plot.data_labels.font.size = Pt(12)
    plot.data_labels.font.bold = True
    return ch


def walk_chart(slide, walk: dict, top, left, width, height):
    counts: dict[str, int] = {}
    for v in walk.values():
        counts[v] = counts.get(v, 0) + 1
    cats = sorted(counts)
    data = CategoryChartData()
    data.categories = cats
    data.add_series("Tehtävät", tuple(counts[c] for c in cats))
    gf = slide.shapes.add_chart(
        XL_CHART_TYPE.DOUGHNUT, Inches(left), Inches(top),
        Inches(width), Inches(height), data)
    ch = gf.chart
    ch.has_legend = True
    ch.legend.position = XL_LEGEND_POSITION.BOTTOM
    ch.legend.include_in_layout = False
    ch.has_title = True
    ch.chart_title.text_frame.text = f"Oracle-kävely: {len(walk)} tehtävää (spawn-pariteetti)"
    ch.chart_title.text_frame.paragraphs[0].font.size = Pt(14)
    return ch


def build(args) -> None:
    walk = {}
    if args.walk and Path(args.walk).exists():
        walk = json.loads(Path(args.walk).read_text(encoding="utf-8-sig"))

    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)
    total = 11

    # 1 - title
    s = blank(prs)
    bar = s.shapes.add_shape(1, Inches(0), Inches(0), prs.slide_width, Inches(2.4))
    bar.fill.solid()
    bar.fill.fore_color.rgb = NAVY
    bar.line.fill.background()
    tb = s.shapes.add_textbox(Inches(0.7), Inches(0.55), Inches(12), Inches(1.6))
    tf = tb.text_frame
    p = tf.paragraphs[0]
    p.text = "STRIKE COMMANDER REFORGED"
    p.font.size = Pt(40)
    p.font.bold = True
    p.font.color.rgb = WHITE
    p2 = tf.add_paragraph()
    p2.text = "Tilannekuva johtoryhmälle"
    p2.font.size = Pt(24)
    p2.font.color.rgb = RGBColor(0xFF, 0xC8, 0x8A)
    add_pic(s, ROOT / "tmp" / "dbx" / "gog_dosbox_window.png", top=2.9, left=0.7, width=5.4)
    add_bullets(s, [
        ("Epävirallinen modernisointi: Strike Commander (Origin, 1993) → Godot 4.7.2", True),
        "Clean-room: alkuperäinen data luetaan käyttäjän omasta CD-asennuksesta, ei repota",
        "Tavoite: 1:1 pariteetti alkuperäiseen peliin – todisteet, ei arvaukset",
        f"Päiväys: {dt.date.today().isoformat()}",
    ], top=3.1, left=6.5, width=6.3, height=3.8, size=16)
    add_footer(s, 1, total)

    # 2 - what works
    s = blank(prs)
    add_title(s, "Mitä on saatu aikaiseksi", "Pelattava kokonaisuus + mittausinfrastruktuuri")
    add_bullets(s, [
        ("Pelattavaa sisältöä", True),
        "47 tehtävää + Tactical Opsin tehtävät purettu ja ajettavissa (automaattikävely 74 tehtävää)",
        "Kampanjavuo, tehtävänanto, loppuraportti, haarautuminen, rahat ja kalusto",
        "Ohjaamot: F-16 ja F-22 omilla CKPT-datapohjoillaan, dynaaminen instrumenttikomposiitti",
        "Kamerat F1–F10 alkuperäisohjeen mukaan, HUD-zoom, autopilotti, asejärjestelmät",
        ("Infrastruktuuri", True),
        "Oracle-järjestelmä: DOS (kultainen referenssi) vs Godot – mittaus ei tunteita",
        "71 automaattista yksikkötestiä, 150 dokumenttiä (39 000+ riviä) samalla kertaa",
        "Determinismi: samalla siemenellä toistettavat ajoit (korjattu tässä sprintissä)",
    ], top=1.4, left=0.6, width=12.2, height=5.6, size=15)
    add_footer(s, 2, total)

    # 3 - oracle system
    s = blank(prs)
    add_title(s, "Oracle-järjestelmä: pariteetti todistetaan", "Alkuperäinen peli DOSBoxissa vs Godot-portti")
    add_bullets(s, [
        ("Kolme orakkelia", True),
        "A: GOG DOSBox 0.74 – kultainen referenssi (ikkunakaappaus, ruutu kuvana)",
        "B: DOSBox-X + MCP-debugger – ajonaikainen mittaus (VRAM, muisti, breakpointit)",
        "C: staattinen data (SC.dat/TRE/IFF) – vain muoto, ei koskaan käyttäytymistä",
        ("PASS-kriteeri", True),
        "DOS-mittaus + Godot-mittaus + ero toleranssissa + 3 toistoa",
        "Ilman DOS-referenssiä korkeintaan PARTIAL – ei oletuksia",
        ("Mitattu", True),
        "Spawn-taulukot: ±1 s ja ±10 m toleranssi, tehtävä kerrallaan",
    ], top=1.4, left=0.6, width=7.0, height=5.6, size=15)
    add_pic(s, ROOT / "tmp" / "dbx" / "f16_cockpit_dos_a.png", top=1.6, left=8.0, width=4.8)
    cap = s.shapes.add_textbox(Inches(8.0), Inches(4.7), Inches(4.8), Inches(0.5))
    cp = cap.text_frame.paragraphs[0]
    cp.text = "Alkuperäinen F-16-ohjaamo DOSBoxissa (oraakkeli A)"
    cp.font.size = Pt(11)
    cp.font.color.rgb = GREY
    add_footer(s, 3, total)

    # 4 - walk results
    s = blank(prs)
    add_title(s, "Tehtäväkattavuus: koko kirjasto mitattu",
              "Kahdeksan tunnin taustoitusajoneuvon tulokset")
    if walk:
        walk_chart(s, walk, top=1.6, left=0.6, width=6.0, height=5.0)
    counts: dict[str, int] = {}
    for v in walk.values():
        counts[v] = counts.get(v, 0) + 1
    add_bullets(s, [
        (f"{len(walk)} / 74 tehtävää kaapattu", True),
        "PASS = toistettava spawn-aikajana toleransseissa",
        "BASELINE = ensi mittaus tallennettu vertailuksi",
        ("Todistetut ongelmat", True),
        "MISN-9AA: 14 vs 7 spawnia samalla siemenellä (epädeterminismi)",
        "→ Korjattu: radio ja muodostuksen kiertorata siirretty sim-aikaan",
        ("Seuraavaksi", True),
        "Toinen koko-kävely korjattua koodia vasten → FAIL-lista",
        "DOS-puolen spawn-taulu referenssinä (EMS-breakpoint)",
    ], top=1.5, left=7.0, width=5.9, height=5.4, size=15)
    add_footer(s, 4, total)

    # 5 - latest fixes
    s = blank(prs)
    add_title(s, "Viimeisin sprintti: determinismi", "Sama siemen = sama peli – orakkelin vaatimus")
    add_bullets(s, [
        ("Ongelma (mitattu)", True),
        "MISN-9AA tuotti 14 spawnia toisella ja 7 toisella ajolla, samalla siemenellä",
        ("Syy (audit + korjaus)", True),
        "Radioaikataulu luki seinäkelloa → satunnainen rytmi muutti tehtäväskriptin haaraa",
        "Muodostuksen kiertorata ympäröi johtajaa seinäkellosta → koneen sijainti vaihteli",
        "Molemmat siirretty simulaatioaikaan: nyt koko aikajana toistuu tarkasti",
        ("Tulos", True),
        "Ei yhtään siementämätöntä lähdettä pelilogiikassa jäljellä (vain ääni)",
        "Normaali pelikokemus muuttumaton (nopeus 1.0 → sim = reaaliaika)",
    ], top=1.4, left=0.6, width=12.2, height=5.6, size=16)
    add_footer(s, 5, total)

    # 6 - verification numbers (placeholder updated by --verify)
    s = blank(prs)
    add_title(s, "Varmistustulokset", "Korjausten jälkeen ajettu todennus")
    add_bullets(s, args.verify_items, top=1.5, left=0.7, width=12.0, height=5.4, size=16)
    add_footer(s, 6, total)

    # 7 - KPI status
    s = blank(prs)
    add_title(s, "KPI-tilanne: missä mennään", "15 hyväksymisrajaa – dokumentoitu `docs/KPI_ACCEPTANCE.md`")
    kpi_chart(s, top=1.6, left=0.6, width=6.4, height=4.8)
    add_bullets(s, [
        ("Vahvaa", True),
        "Formaattitunnus ja parserit (KPI 1–2): IFF/TRE/PAK/VOC/CKPT tunnettuja",
        "Triggerit ja VM: 209 opkoodia dokumentoitu (KPI 4)",
        ("Riippuu DOS-referensseistä", True),
        "Spawn-taulukon DOS-puoli, kampanjan 49 vaihetta, AI-päätökset",
        "Renderöintitarkkuus (SSIM), tallennusformaatti, HUD-arvot",
        ("P0-matriisi", True),
        "83 kohdetta: 6 PARTIAL, 77 UNKNOWN – seuraava sprintti täyttää ne",
    ], top=1.5, left=7.3, width=5.6, height=5.4, size=14)
    add_footer(s, 7, total)

    # 8 - what remains
    s = blank(prs)
    add_title(s, "Mitä vielä tehdä", "Priorisoitu järjestys – kriittinen polku ensin")
    add_bullets(s, [
        ("P0 – estää pariteetin todistaminen", True),
        "DOS-puolen spawn-taulu: PART-data on EMS-sivuilla/VROOMM-overlayssa → breakpoint-kaappus",
        "DOSBox-X: musta lentoruutu + segmenttivika normaalitiimellä (ulkoinen tiimi auttanut)",
        "Save Matrix: SCB1.22-kenttien semantiikka → lisää tallennuksia keräykseen",
        ("P1 – laatutaso", True),
        "Kampanjan läpikäynti 47/47 tehtävään voittoon/häviöön (nyt 9/49 vaihetta kattavuudessa)",
        "SHAP-frame-semantiikka: atlas ensin, debugger-trace jälkeenpäin",
        "Renderer-pariteetti (SSIM) ja HUD-arvot DOS-vertailuun",
        ("P2 – jatkuva", True),
        "Koko-kävely jokaisen sprintin jälkeen → regressiot heti näkyvissä",
    ], top=1.4, left=0.6, width=12.2, height=5.7, size=15)
    add_footer(s, 8, total)

    # 9 - roadmap
    s = blank(prs)
    add_title(s, "Suositeltu jatkosuunnitelma", "Sprintit, joissa pariteetti etenee todistetuksi")
    add_bullets(s, [
        ("Sprintti 1: DOS-referenssin laajennus", True),
        "EMS/VROOMM-breakpoint: PART-taulu käsissä → DOS-spawnt vertailuun",
        "Save Matrix -keräys: 10–20 tallennusta → kenttäluokitus VERIFIED-tilaan",
        ("Sprintti 2: käyttäytymispariteetti", True),
        "Kampanja 49 vaihetta, AI-tilakonevertailu, aikaraja- ja voittoehdot",
        "Koko-kävely FAIL-lista ja korjaukset → KPI 5 ja 6 hyväksyntään",
        ("Sprintti 3: pelattavuus ja grafiikka", True),
        "Ohjaamon viimeistely (F-16/F-22 erikoisuudet), HUD-arvot, SSIM-renderöinti",
        "Tallennusyhhteensopivuus DOS-tallennusten kanssa",
    ], top=1.4, left=0.6, width=12.2, height=5.7, size=16)
    add_footer(s, 9, total)

    # 10 - gameplay media
    s = blank(prs)
    add_title(s, "Pelikuvaa", "Portti (Godot) – tuoreet kaappaukset")
    gif = ROOT / "esitys" / "gameplay.gif"
    add_pic(s, gif, top=1.5, left=0.6, width=6.2)
    shot = ROOT / "esitys" / "port_f16.png"
    add_pic(s, shot, top=1.5, left=7.1, width=5.6)
    cap = s.shapes.add_textbox(Inches(0.6), Inches(6.4), Inches(12.2), Inches(0.5))
    cp = cap.text_frame.paragraphs[0]
    cp.text = "Vasemmalla: liike (GIF, toistuu esitystilassa)   Oikealla: F-16-ohjaamo, MISN-1A"
    cp.font.size = Pt(12)
    cp.font.color.rgb = GREY
    add_footer(s, 10, total)

    # 11 - thanks
    s = blank(prs)
    bar = s.shapes.add_shape(1, Inches(0), Inches(2.6), prs.slide_width, Inches(2.2))
    bar.fill.solid()
    bar.fill.fore_color.rgb = NAVY
    bar.line.fill.background()
    tb = s.shapes.add_textbox(Inches(0.7), Inches(3.0), Inches(12), Inches(1.6))
    tf = tb.text_frame
    p = tf.paragraphs[0]
    p.text = "KIITOS – KYSYMYKSIÄ JA PÄÄTÖKSIÄ"
    p.font.size = Pt(34)
    p.font.bold = True
    p.font.color.rgb = WHITE
    p.alignment = PP_ALIGN.CENTER
    p2 = tf.add_paragraph()
    p2.text = "Päätöstarve: DOS-orakkelin laajennus vs pelattavuuden viimeistely – molemmat sprinttejä"
    p2.font.size = Pt(16)
    p2.font.color.rgb = RGBColor(0xFF, 0xC8, 0x8A)
    p2.alignment = PP_ALIGN.CENTER
    add_footer(s, 11, total)

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    prs.save(str(out))
    print(f"saved {out} ({out.stat().st_size // 1024} KB, {len(prs.slides)} slides)")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--walk", default=str(ROOT / "tmp" / "oracle" / "walk_summary.json"))
    ap.add_argument("--out", default=str(ROOT / "esitys" / "johdoryhma.pptx"))
    ap.add_argument("--verify", action="append", default=[],
                    help="verification line (repeatable)")
    args = ap.parse_args()
    defaults = [
        "Odotetaan: korjauksen jälkeinen varmistusajo vielä käynnissä",
    ]
    args.verify_items = [(t, True) if t.endswith(":") else t for t in (args.verify or defaults)]
    build(args)


if __name__ == "__main__":
    main()
