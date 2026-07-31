#!/usr/bin/env python3
"""
F8 v5 Carousel — Slide assembler.

Milkhealth-style: 9:16 (1080x1920) vertical carousel.
Full-bleed photo bg. 2-4 white rounded-rect text stickers stacked vertically,
bold black sans-serif, center-aligned. Strategic ALL-CAPS for punch words.
Bottom-right @rachelbuilds watermark (low contrast). NO slide counter pill —
listicle format uses caption-only chrome per Kimi v5 review.

Photos come from /Users/rachel/ComfyUI/output/f8/{slide_key}/v{NN}_00001_.png
(Winners selected via vision-QA, listed in WINNERS dict below.)

To pick winners: vision-analyze all 8 variants per slide, set WINNERS[slide_key] = N.
"""

from PIL import Image, ImageDraw, ImageFont
import os
import sys

# Canvas: 9:16 vertical
W, H = 1080, 1920

# Text layout
PAD_OUTER = 60
STICKER_RADIUS = 28
STICKER_PAD_X = 36
STICKER_PAD_Y = 22
STICKER_GAP = 24
PILL_FONT_SIZE = 30
TEXT_FONT_SIZE = 52
TEXT_FONT_SIZE_SMALL = 44  # for long stickers
MAX_TEXT_WIDTH = W - (PAD_OUTER * 2) - (STICKER_PAD_X * 2)

# Brand fonts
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
    """Greedy word-wrap. Returns list of lines."""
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
    """Render a single white sticker, centered at (x_center, y). Returns bottom y."""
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
    """Bottom-right low-contrast handle watermark."""
    font = get_font(28, weight="regular")
    bbox = draw.textbbox((0, 0), handle, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    x = W - PAD_OUTER - tw
    y = H - PAD_OUTER - th
    # Soft shadow for legibility on any photo
    draw.text((x + 1, y + 1), handle, fill=(0, 0, 0, 180), font=font)
    draw.text((x, y), handle, fill=(255, 255, 255, 220), font=font)


def assemble_slide(photo_path, text_boxes, out_path):
    """Assemble one F8 slide: vertical photo + stacked stickers + handle."""
    img = Image.open(photo_path).convert("RGB")
    iw, ih = img.size
    target_ratio = W / H  # 9:16 = 0.5625
    src_ratio = iw / ih
    if src_ratio > target_ratio:
        # photo is wider — crop sides
        new_w = int(ih * target_ratio)
        x0 = (iw - new_w) // 2
        img = img.crop((x0, 0, x0 + new_w, ih))
    else:
        # photo is taller — crop top/bottom
        new_h = int(iw / target_ratio)
        y0 = (ih - new_h) // 2
        img = img.crop((0, y0, iw, y0 + new_h))
    img = img.resize((W, H), Image.LANCZOS)

    canvas = img.convert("RGBA")
    draw = ImageDraw.Draw(canvas)

    # Stickers stacked vertically starting at ~18% down
    x_center = W // 2
    y = int(H * 0.16)
    for tb_text in text_boxes:
        # Smaller font for very long stickers
        if len(tb_text) > 110:
            f = get_font(TEXT_FONT_SIZE_SMALL, weight="black")
        else:
            f = get_font(TEXT_FONT_SIZE, weight="black")
        bottom = render_sticker(draw, tb_text, x_center, y, f)
        y = bottom + STICKER_GAP

    # Handle watermark bottom-right
    render_handle(draw)

    canvas.convert("RGB").save(out_path, "PNG", optimize=True)
    return out_path


# -----------------------------------------------------------------------------
# WINNERS — set after vision-QA picks the best variant per slide.
# Format: slide_key -> variant number (1-8)
# -----------------------------------------------------------------------------
WINNERS = {
    "01_hook": 5,           # 7.5/10: best so far — two mugs, coffee carafe, warm sconce light, no AI tells
    "02_party_circuit": 4,  # 7/10: actually shows party circuit props (candle, gifts, envelopes)
    "03_school_randoms": 5,  # 8/10: envelope with yellow slip + dollar bills + vintage docs, convincing
    "04_kid_activities": 2,  # 8/10: small kid's head + drawing + warm evening light, kitchen context
    "05_sick_day": 6,       # 8/10: PERFECT — toddler with messy hair, thermometer 38.7°, envelope, kitchen counter
}

# -----------------------------------------------------------------------------
# SLIDES — Kimi v5 reframe text (per f8_captions_v5_reframe.md)
# -----------------------------------------------------------------------------
SLIDES = [
    {
        # 1/5 — HOOK
        "photo_key": "01_hook",
        "text_boxes": [
            "rent. groceries. savings.",
            "every budget template has those.",
            "here are the 4 envelopes that ACTUALLY run this house.",
        ],
    },
    {
        # 2/5 — PARTY CIRCUIT
        "photo_key": "02_party_circuit",
        "text_boxes": [
            "nobody warns you about",
            "other people's kids' birthdays.",
            "$25 a gift. twice a month. every month.",
            "the party-circuit envelope means i never",
            "panic-buy a present at target at 8am.",
        ],
    },
    {
        # 3/5 — SCHOOL RANDOMS
        "photo_key": "03_school_randoms",
        "text_boxes": [
            "school randoms.",
            "book fair. field trip money. the class gift. picture day.",
            "it's never more than $20.",
            "it's never only ONCE.",
        ],
    },
    {
        # 4/5 — KID ACTIVITIES
        "photo_key": "04_kid_activities",
        "text_boxes": [
            "kid activities has a limit.",
            "when the envelope runs out, we don't add more.",
            "the $40 tumbling class lost to library tuesday.",
            "the messy drawing COUNTS.",
        ],
    },
    {
        # 5/5 — SICK-DAY FUND
        "photo_key": "05_sick_day",
        "text_boxes": [
            "the sick-day fund SAVED us in february.",
            "the week we all got flu at the same time.",
            "sitter. co-pay. missed shifts. $380 in five days.",
            "not an emergency. a line item.",
        ],
    },
]


def main():
    photo_base = "/Users/rachel/ComfyUI/output/f8"
    out_dir = "/Volumes/JC/projects/Apps/foldz/marketing/f8_carousel/04_assembled_slides"
    os.makedirs(out_dir, exist_ok=True)
    total = len(SLIDES)
    for i, s in enumerate(SLIDES, 1):
        key = s["photo_key"]
        n = WINNERS[key]
        photo = os.path.join(photo_base, key, f"v{n:02d}_00001_.png")
        if not os.path.exists(photo):
            print(f"  ✗ MISSING: {photo}")
            continue
        out = os.path.join(out_dir, f"slide_{i:02d}.png")
        print(f"[{i}/{total}] {key}/v{n:02d} -> {out}")
        assemble_slide(photo, s["text_boxes"], out)
    print(f"\nDone. {total} slides in {out_dir}")


if __name__ == "__main__":
    main()
