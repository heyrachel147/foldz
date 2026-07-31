#!/usr/bin/env python3
"""Build a 5x1 contact sheet of all 5 F8 v5 slides for at-a-glance review.

Each thumbnail is 270x480 (half-size of 540x960 = 9:16).
5 thumbnails + padding in a row.
"""
from PIL import Image, ImageDraw, ImageFont
import os

THUMB_W = 270
THUMB_H = 480
PAD = 24
TITLE_H = 80

slides_dir = "/Volumes/JC/projects/Apps/foldz/marketing/f8_carousel/04_assembled_slides"
out_path = "/Volumes/JC/projects/Apps/foldz/marketing/f8_carousel/06_contact_sheet/contact_sheet.jpg"

sheet_w = 5 * THUMB_W + 6 * PAD
sheet_h = TITLE_H + THUMB_H + 2 * PAD

sheet = Image.new("RGB", (sheet_w, sheet_h), (245, 239, 224))  # cream bg
draw = ImageDraw.Draw(sheet)

try:
    font_title = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Black.ttf", 36)
    font_sub = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 18)
except Exception:
    font_title = ImageFont.load_default()
    font_sub = ImageFont.load_default()

draw.text((PAD, 18), "FOLDZ · F8 v5 carousel · 1-5", fill=(38, 38, 38), font=font_title)
draw.text((PAD, 58), "@rachelbuilds · 4 envelopes no budget template has a line for · comment ENVELOPE", fill=(100, 100, 100), font=font_sub)

for i in range(1, 6):
    src = os.path.join(slides_dir, f"slide_{i:02d}.png")
    img = Image.open(src).convert("RGB").resize((THUMB_W, THUMB_H), Image.LANCZOS)
    x = PAD + (i - 1) * (THUMB_W + PAD)
    y = TITLE_H + PAD
    sheet.paste(img, (x, y))

sheet.save(out_path, "JPEG", quality=90, optimize=True)
print(f"Contact sheet: {out_path}")
print(f"Size: {sheet.size}")
