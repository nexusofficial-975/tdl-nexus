#!/usr/bin/env python3
"""Render the captured terminal transcripts in docs/screenshots/*.txt to PNGs.

Usage: python3 scripts/screenshots.py
Fonts: DejaVu Sans Mono (bundled with most Linux distros).
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
DIR = ROOT / "docs" / "screenshots"
FONT_PATH = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"

BG = (13, 17, 23)
BAR = (22, 27, 34)
FG = (201, 209, 217)
GOLD = (240, 180, 41)
GREEN = (63, 185, 80)
CYAN = (88, 166, 255)
MUTED = (110, 118, 129)
SIZE = 17
LINE = 25
PAD = 26
BAR_H = 42
WIDTH = 1020
WRAP = 92

font = ImageFont.truetype(FONT_PATH, SIZE)


def color_for(line: str):
    s = line.strip()
    if s.startswith("✔") or "[OK]" in s or "Download complete" in s:
        return GREEN
    if s.startswith("✘") or s.startswith("!"):
        return (248, 81, 73)
    if s.startswith("tdl ") or "TERMINAL DOWNLOADER" in s:
        return GOLD
    if s.startswith("URL>") or s.startswith("  "):
        return FG
    return FG


def wrap(line: str):
    if len(line) <= WRAP:
        return [line]
    out, cur = [], ""
    for word in line.split(" "):
        if len(cur) + len(word) + 1 > WRAP and cur:
            out.append(cur)
            cur = word
        else:
            cur = f"{cur} {word}" if cur else word
    out.append(cur)
    return out


def render(txt: Path):
    raw = txt.read_text(errors="replace").splitlines()
    lines = [w for line in raw for w in wrap(line.rstrip())]
    while lines and not lines[0].strip():
        lines.pop(0)
    while lines and not lines[-1].strip():
        lines.pop()
    height = BAR_H + PAD * 2 + LINE * len(lines)
    img = Image.new("RGB", (WIDTH, height), BG)
    d = ImageDraw.Draw(img)
    d.rectangle((0, 0, WIDTH, BAR_H), fill=BAR)
    for x, c in zip((18, 34, 50), [(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
        d.ellipse((x, 15, x + 12, 27), fill=c)
    d.text((76, 12), "tdl — terminal", font=font, fill=MUTED)
    y = BAR_H + PAD
    for line in lines:
        d.text((PAD, y), line, font=font, fill=color_for(line))
        y += LINE
    out = txt.with_suffix(".png")
    img.save(out)
    print(f"wrote {out.name} ({WIDTH}x{height})")


if __name__ == "__main__":
    for f in sorted(DIR.glob("[0-9]*.txt")):
        render(f)
