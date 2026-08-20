#!/usr/bin/env python3
"""
F8 v7 Carousel — Slide assembler (Mom-Toddler Dynamic variant).

Same milkhealth-style layout as v5 (9:16 1080x1920, full-bleed photo, stacked
white rounded-rect stickers, handle watermark).

Differences from build_f8_v5_slides.py:
- Photo base dir is /Users/rachel/ComfyUI/output/ (flat layout, no slide subfolders)
- File naming: f8v7_{slide_key}_v{NN}_00001_.png
- WINNERS dict is set after vision-QA picks the best variant per slide
"""

from PIL import Image, ImageDraw, ImageFont
import os

W, H = 1080, 1920

PAD_OUTER = 60
STICKER_RADIUS = 28
STICKER_PAD_X = 36
STICKER_PAD_Y = 22
STICKER_GAP = 24
PILL_FONT_SIZE = 30
TEXT_FONT_SIZE = 52
TEXT_FONT_SIZE_SMALL = 44
MAX_TEXT_WIDTH = W - (PAD_OUTER * 2) - (STICKER_PAD_X * 2)

FONT_BOLD_PATH = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
FONT_BLACK_PATH = "/System/Library/Fonts/Supplemental/Arial Black.ttf"
FONT_REG_PATH = "/System/Library/Fonts/Supplemental/Arial.ttf"


def get_font(size, weight="bold"):
    if weight == "black":
        path = FONT_BLACK_PATH
    elif weight == "regular":
        path = FONT_REG_PATH
    else:
        path = FONT_BOLD_PATH
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


def wrap_text(text, font, max_width, draw):
    words = text.split()
    lines = []
    cur = []
    for w in words:
        trial = " ".join(cur + [w])
        bbox = draw.textbbox((0, 0), trial, font=font)
        if bbox[2] - bbox[0] <= max_width:
            cur.append(w)
        else:
            if cur:
                lines.append(" ".join(cur))
            cur = [w]
    if cur:
        lines.append(" ".join(cur))
    return lines


def render_sticker(draw, text, x_center, y, font, fill=(0, 0, 0), bg=(255, 255, 255, 235)):
    lines = wrap_text(text, font, MAX_TEXT_WIDTH, draw)
    line_heights = []
    line_widths = []
    for ln in lines:
        bbox = draw.textbbox((0, 0), ln, font=font)
        line_heights.append(bbox[3] - bbox[1])
        line_widths.append(bbox[2] - bbox[0])
    box_w = max(line_widths) + STICKER_PAD_X * 2
    box_h = sum(line_heights) + STICKER_PAD_Y * 2 + (len(lines) - 1) * 6
    x0 = int(x_center - box_w / 2)
    y0 = int(y)
    x1 = x0 + int(box_w)
    y1 = y0 + int(box_h)
    draw.rounded_rectangle([x0, y0, x1, y1], radius=STICKER_RADIUS, fill=bg)
    total_text_h = sum(line_heights) + (len(lines) - 1) * 6
    text_y = y0 + (box_h - total_text_h) // 2 - 4
    for i, ln in enumerate(lines):
        bbox = draw.textbbox((0, 0), ln, font=font)
        lw = bbox[2] - bbox[0]
        text_x = x_center - lw // 2
        draw.text((text_x, text_y), ln, fill=fill, font=font)
        text_y += line_heights[i] + 6
    return y1


def render_handle(draw, handle="@rachelbuilds"):
    font = get_font(28, weight="regular")
    bbox = draw.textbbox((0, 0), handle, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    x = W - PAD_OUTER - tw
    y = H - PAD_OUTER - th
    draw.text((x + 1, y + 1), handle, fill=(0, 0, 0, 180), font=font)
    draw.text((x, y), handle, fill=(255, 255, 255, 220), font=font)


def assemble_slide(photo_path, text_boxes, out_path):
    img = Image.open(photo_path).convert("RGB")
    iw, ih = img.size
    target_ratio = W / H
    src_ratio = iw / ih
    if src_ratio > target_ratio:
        new_w = int(ih * target_ratio)
        x0 = (iw - new_w) // 2
        img = img.crop((x0, 0, x0 + new_w, ih))
    else:
        new_h = int(iw / target_ratio)
        y0 = (ih - new_h) // 2
        img = img.crop((0, y0, iw, y0 + new_h))
    img = img.resize((W, H), Image.LANCZOS)
    canvas = img.convert("RGBA")
    draw = ImageDraw.Draw(canvas)
    x_center = W // 2
    y = int(H * 0.16)
    for tb_text in text_boxes:
        if len(tb_text) > 110:
            f = get_font(TEXT_FONT_SIZE_SMALL, weight="black")
        else:
            f = get_font(TEXT_FONT_SIZE, weight="black")
        bottom = render_sticker(draw, tb_text, x_center, y, f)
        y = bottom + STICKER_GAP
    render_handle(draw)
    canvas.convert("RGB").save(out_path, "PNG", optimize=True)
    return out_path


# -----------------------------------------------------------------------------
# WINNERS — set after vision-QA picks the best variant per slide.
# Format: slide_key -> variant number (1-8)
# -----------------------------------------------------------------------------
# WINNERS — populated incrementally as variants land.
# Default (S1 only): 01_hook = v01 (44/50 SHIP winner, perfect mom-toddler dynamic).
# Override via --winners '{"02_party_circuit": N, ...}' once those picks land.
import json as _json
import sys as _sys

WINNERS = {"01_hook": 1}  # S1 v01 — 44/50 SHIP, both figures touching the envelope

if "--winners" in _sys.argv:
    _idx = _sys.argv.index("--winners")
    try:
        _extra = _json.loads(_sys.argv[_idx + 1])
        WINNERS.update(_extra)
    except Exception as _e:
        print(f"Could not parse --winners arg: {_e}")

# -----------------------------------------------------------------------------
# SLIDES — v7 captions (per f8_captions_v6_mom_research.md, applied to v7 visuals)
# -----------------------------------------------------------------------------
SLIDES = [
    {
        "photo_key": "01_hook",
        "text_boxes": [
            "rent. groceries. savings.",
            "every budget template has those.",
            "here are the 4 envelopes that ACTUALLY run this house.",
        ],
    },
    {
        "photo_key": "02_party_circuit",
        "text_boxes": [
            "nobody warns you",
            "about other people's kids' birthdays.",
            "i was buying $25 gifts",
            "twice a month",
            "and calling it \"just this once.\"",
            "until i added it up.",
        ],
    },
    {
        "photo_key": "03_school_randoms",
        "text_boxes": [
            "school randoms.",
            "book fair. field trip money.",
            "the class gift. picture day.",
            "i never budgeted",
            "for any of these.",
            "i just paid.",
        ],
    },
    {
        "photo_key": "04_kid_activities",
        "text_boxes": [
            "kid activities has a limit.",
            "when the envelope runs out,",
            "we don't add more.",
            "the $40 tumbling class",
            "lost to library tuesday.",
            "the messy drawing COUNTS.",
        ],
    },
    {
        "photo_key": "05_sick_day",
        "text_boxes": [
            "the sick-day fund SAVED us in february.",
            "the week my toddler got flu",
            "and i got it next",
            "and my partner got it next.",
            "sitter. co-pay. missed shifts.",
            "$380 in five days.",
            "not an emergency.",
            "a line item.",
        ],
    },
]


def main():
    photo_base = "/Users/rachel/ComfyUI/output"
    out_dir = "/Volumes/JC/projects/Apps/foldz/marketing/f8_carousel/04_assembled_slides_v7"
    os.makedirs(out_dir, exist_ok=True)
    if not WINNERS:
        print("ERROR: WINNERS dict is empty. Vision-QA the 40 variants and set WINNERS first.")
        return
    total = len(SLIDES)
    n_done = 0
    for i, s in enumerate(SLIDES, 1):
        key = s["photo_key"]
        if key not in WINNERS:
            print(f"[{i}/{total}] {key} -> skipped (winner not yet picked)")
            continue
        n = WINNERS[key]
        photo = os.path.join(photo_base, f"f8v7_{key}_v{n:02d}_00001_.png")
        if not os.path.exists(photo):
            print(f"  MISSING: {photo}")
            continue
        out = os.path.join(out_dir, f"slide_{i:02d}.png")
        print(f"[{i}/{total}] {key}/v{n:02d} -> {out}")
        assemble_slide(photo, s["text_boxes"], out)
        n_done += 1
    print(f"\nDone. {n_done}/{total} slides in {out_dir}")
    if n_done < total:
        print(f"  {total - n_done} pending — re-run when remaining variants land.")


if __name__ == "__main__":
    main()