#!/usr/bin/env python3
"""Build a per-arm FLOW contact sheet for a single carousel arm.

J's directive 2026-08-05: "the purpose of the contact sheet for me is to see the
images together with the photo caption. this allows me to see how the entire flow
would be like. attached an example. so only build the contact sheet when you have
the images ready."

Layout: 2x4 grid of slides (8 slides per arm), with the actual carousel image
on the left/top of each cell, and the per-slide sticker text on the right/bottom.
The whole sheet reads as a 4x2 reading order: S1 (hook) → S2 → S3 → S4 → S5 →
S6 → S7 → S8 (CTA).

Header: arm name, format, source, caption topic
Footer: short caption + long caption snippet + the comment-keyword CTA

Usage:
    python3 contact_sheet_arm.py <output.png> --arm arm.json

arm.json schema:
{
  "name": "Arm A — Process Reveal",
  "tag": "Process Reveal (source: @TGBudgeting, 18 saves)",
  "short_caption": "i gave every dollar a name...",
  "long_caption_first_500": "the full long caption, first 500 chars",
  "cta": "comment ENVELOPE and i send my 7-envelope starter list",
  "slides": [
    {"num": 1, "label": "HOOK", "sticker": "the hook text on slide 1", "img": "/abs/path.png"},
    ...8 slides
  ]
}
"""
import argparse
import json
import os
import textwrap
from PIL import Image, ImageDraw, ImageFont


def load_font(size, bold=False):
    candidates = [
        "/System/Library/Fonts/Avenir.ttc",
        "/System/Library/Fonts/Supplemental/Avenir.ttc",
        "/Library/Fonts/Avenir.ttc",
        "/System/Library/Fonts/Helvetica.ttc",
    ]
    for p in candidates:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def word_wrap_to_width(draw, text, font, max_w):
    """Word-wrap a string to fit max_w pixels. Returns list of lines."""
    words = text.split()
    if not words:
        return [""]
    wrapped = []
    cur = ""
    for w in words:
        test = (cur + " " + w).strip()
        bbox = draw.textbbox((0, 0), test, font=font)
        if bbox[2] - bbox[0] <= max_w:
            cur = test
        else:
            if cur:
                wrapped.append(cur)
            cur = w
    if cur:
        wrapped.append(cur)
    return wrapped


def build(arm, output_path):
    slides = arm["slides"]
    n = len(slides)
    assert n == 8, f"expected 8 slides, got {n}"

    # 4 cols x 2 rows. Each cell = 480 wide x 700 tall.
    CELL_W, CELL_H = 480, 720
    COLS, ROWS = 4, 2
    W = 80 + COLS * CELL_W + (COLS - 1) * 30  # 2030
    H = 380 + ROWS * CELL_H + 60  # ~1780

    BG = (250, 247, 240)
    INK = (35, 30, 25)
    SAGE = (130, 155, 130)
    MUTED = (130, 115, 95)
    CREAM = (245, 240, 230)

    canvas = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(canvas)

    f_huge = load_font(56, bold=True)
    f_med = load_font(34, bold=True)
    f_sub = load_font(24)
    f_sticker = load_font(20, bold=True)
    f_label = load_font(18, bold=True)
    f_tiny = load_font(18)
    f_caption = load_font(20)

    # Header
    draw.text((80, 60), arm["name"], font=f_huge, fill=INK)
    draw.text((80, 130), arm.get("tag", ""), font=f_sub, fill=MUTED)
    # short caption on the right
    short_lines = word_wrap_to_width(draw, arm.get("short_caption", ""), f_sub, 700)
    sy = 130
    for line in short_lines:
        draw.text((W - 80 - 700, sy), line, font=f_sub, fill=INK)
        sy += 32

    # Rule line
    draw.line([(80, 240), (W - 80, 240)], fill=SAGE, width=2)

    # 8 slides, 4 cols × 2 rows
    IMG_W, IMG_H = 440, 440
    STICKER_H = 220
    LABEL_H = 30

    for i, slide in enumerate(slides):
        col = i % COLS
        row = i // COLS
        x = 80 + col * (CELL_W + 30)
        y = 280 + row * (CELL_H + 30)

        # Cell border
        draw.rectangle([x, y, x + CELL_W, y + CELL_H], outline=SAGE, width=2)

        # Label (S1 HOOK, S2 PROBLEM, etc)
        label_text = f"S{slide['num']} · {slide.get('label', 'SLIDE')}"
        draw.text((x + 10, y + 8), label_text, font=f_label, fill=SAGE)

        # Image
        img = Image.open(slide["img"]).convert("RGB")
        img.thumbnail((IMG_W, IMG_H), Image.LANCZOS)
        ix = x + (CELL_W - img.width) // 2
        iy = y + LABEL_H + 5
        canvas.paste(img, (ix, iy))
        # subtle border
        draw.rectangle([ix - 1, iy - 1, ix + img.width + 1, iy + img.height + 1],
                       outline=MUTED, width=1)

        # Sticker text (the photo caption for this slide)
        sy = iy + img.height + 14
        sticker = slide.get("sticker", "").strip()
        if sticker:
            # white rounded background
            sticker_lines = word_wrap_to_width(draw, sticker, f_sticker, CELL_W - 30)
            # Background panel
            panel_top = sy - 6
            panel_bot = sy + len(sticker_lines) * 26 + 6
            draw.rectangle([x + 6, panel_top, x + CELL_W - 6, panel_bot],
                           fill=CREAM)
            for li, line in enumerate(sticker_lines):
                draw.text((x + 14, sy + li * 26), line, font=f_sticker, fill=INK)

    # Footer: long caption snippet + CTA
    fy = H - 220
    draw.line([(80, fy - 30), (W - 80, fy - 30)], fill=SAGE, width=2)
    draw.text((80, fy), "LONG CAPTION (first 500 chars):", font=f_label, fill=SAGE)
    long_cap = arm.get("long_caption_first_500", "")
    if len(long_cap) > 500:
        long_cap = long_cap[:497] + "..."
    long_lines = word_wrap_to_width(draw, long_cap, f_caption, W - 160)
    cy = fy + 28
    for line in long_lines[:8]:  # cap at 8 lines
        draw.text((80, cy), line, font=f_caption, fill=INK)
        cy += 24
    # CTA
    cta = arm.get("cta", "comment ENVELOPE")
    draw.text((80, H - 50), cta, font=f_med, fill=SAGE)

    # Save
    ext = os.path.splitext(output_path)[1].lower()
    if ext in (".jpg", ".jpeg"):
        canvas.save(output_path, "JPEG", quality=92)
    else:
        canvas.save(output_path, "PNG")
    print(f"Saved: {output_path}  ({os.path.getsize(output_path) / 1024:.1f} KB)")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("output", help="output path (.png or .jpg)")
    p.add_argument("--arm", required=True, help="JSON file with arm data")
    args = p.parse_args()
    with open(args.arm) as f:
        arm = json.load(f)
    build(arm, args.output)


if __name__ == "__main__":
    main()
