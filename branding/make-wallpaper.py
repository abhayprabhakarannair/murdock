#!/usr/bin/env python3
"""Draw the fastfetch ASCII logo, centred on pure black, as an SVG wallpaper.

Usage: make-wallpaper.py WIDTHxHEIGHT | rsvg-convert -o WIDTHxHEIGHT.png
Plasma picks the image matching the screen size, so the text is never rescaled.
"""
import html
import re
import sys

LOGO = "files/system/usr/share/murdock/fastfetch-logo.txt"
COLORS = {"1": "#e33346", "2": "#a91d2f", "3": "#f4eee7"}  # same as /etc/xdg/fastfetch/config.jsonc
WIDTH, HEIGHT = map(int, sys.argv[1].split("x"))
FONT_SIZE = round(HEIGHT / 64)  # logo is about a third of the screen tall
CHAR_W, LINE_H = FONT_SIZE * 0.6, FONT_SIZE * 1.2  # monospace cell

lines = open(LOGO).read().rstrip("\n").split("\n")
cols = max(len(re.sub(r"\$\d", "", line)) for line in lines)
x0 = (WIDTH - cols * CHAR_W) / 2
y0 = (HEIGHT - len(lines) * LINE_H) / 2 + FONT_SIZE

print(f'<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{HEIGHT}">')
print(f'<rect width="{WIDTH}" height="{HEIGHT}" fill="#000"/>')
print(f'<g font-family="Noto Sans Mono" font-weight="bold" font-size="{FONT_SIZE}" xml:space="preserve">')
color = "1"
for row, line in enumerate(lines):
    col = 0
    for part in re.split(r"(\$\d)", line):
        if re.fullmatch(r"\$\d", part):
            color = part[1]
            continue
        if part.strip():
            print(f'<text x="{x0 + col * CHAR_W:.1f}" y="{y0 + row * LINE_H:.1f}" fill="{COLORS[color]}" '
                  f'textLength="{len(part) * CHAR_W:.1f}">{html.escape(part)}</text>')
        col += len(part)
print("</g></svg>")
