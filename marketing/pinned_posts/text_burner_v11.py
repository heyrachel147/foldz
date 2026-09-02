#!/usr/bin/env python3
"""
Foldz PIN Post Text Burner v11 — Avenir style, quote-image-treatment principles
===============================================================================
Based on: quote-image-treatment skill + J's feedback 2026-08-28

Key changes from v10:
- Single Avenir font (Regular 400) — no Brush Script
- Mild darkening (55% retention) — photo still feels natural
- 1px subtle warm shadow — almost invisible
- 9% horizontal margins
- Headline + tight body in unified block
- 3-line body layout where needed for readability
"""

from PIL import Image, ImageDraw, ImageFont
import textwrap
import os
import numpy as np

# ── Config ────────────────────────────────────────────────────────────────────
BASE_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts'
OUTPUT_DIR = f'{BASE_DIR}/v11c_slides'
PHOTO_PIN1 = f'{BASE_DIR}/base_photos/img_331b86291f9a.png'  # kitchen
PHOTO_PIN2 = f'{BASE_DIR}/base_photos/img_daef5d310196.png'  # living room

CANVAS_W, CANVAS_H = 1086, 1448   # 3:4 portrait (same as source photos)
FONT_PATH = '/System/Library/Fonts/Avenir.ttc'
FONT_SIZE_HEAD = 52   # pt — headline
FONT_SIZE_BODY = 42   # pt — body
TEXT_COLOR = (255, 255, 255)
SHADOW_COLOR = (15, 8, 3)   # warm dark, nearly invisible
SHADOW_OFFSET = 1           # 1px offset
MARGIN_X = int(CANVAS_W * 0.09)   # 9% margins
MARGIN_TOP = int(CANVAS_H * 0.38)  # text starts at 38% from top (upper-middle)
LINE_SPACING = 0.95         # tight — lines close but not overlapping


def load_font(size):
    try:
        return ImageFont.truetype(FONT_PATH, size)
    except Exception as e:
        print(f"  [!] Font load failed: {e}")
        return ImageFont.load_default()


def darken_image(img, factor=0.55):
    """Darken image to factor (0-1). Solves readability without heavy treatment."""
    arr = np.array(img).astype(np.float32)
    arr = arr * factor
    arr = np.clip(arr, 0, 255).astype(np.uint8)
    return Image.fromarray(arr)


def crop_to_fill(img, target_w, target_h):
    """Resize to cover target frame, center-cropping excess."""
    img_w, img_h = img.size
    target_ratio = target_w / target_h
    img_ratio = img_w / img_h

    if img_ratio > target_ratio:
        scale_h = target_h
        scale_w = int(img_w * (target_h / img_h))
        img = img.resize((scale_w, scale_h), Image.LANCZOS)
        left = (scale_w - target_w) // 2
        img = img.crop((left, 0, left + target_w, target_h))
    else:
        scale_w = target_w
        scale_h = int(img_h * (target_w / img_w))
        img = img.resize((scale_w, scale_h), Image.LANCZOS)
        top = (scale_h - target_h) // 2
        img = img.crop((0, top, target_w, top + target_h))

    return img


def measure_text(draw, text, font):
    bbox = draw.textbbox((0, 0), text, font=font)
    return bbox[2] - bbox[0], bbox[3] - bbox[1]


def add_text_block(img, lines, font, start_x, start_y, align='left'):
    """Add block of text lines with tight line spacing and 1px shadow."""
    draw = ImageDraw.Draw(img)
    w = img.size[0]

    # Get line height from font
    bbox = font.getbbox("Ay")
    lh = int((bbox[3] - bbox[1]) * LINE_SPACING)

    for i, line in enumerate(lines):
        if not line.strip():
            continue  # skip empty lines
        y = start_y + i * lh

        # Calculate x position based on alignment
        bbox_text = draw.textbbox((0, 0), line, font=font)
        tw = bbox_text[2] - bbox_text[0]

        if align == 'right':
            x = w - MARGIN_X - tw
        elif align == 'center':
            x = (w - tw) // 2
        else:  # left
            x = start_x

        # Shadow (1px offset, warm dark)
        draw.text((x + SHADOW_OFFSET, y + SHADOW_OFFSET), line, font=font, fill=SHADOW_COLOR)
        # Main text (pure white)
        draw.text((x, y), line, font=font, fill=TEXT_COLOR)


def burn_slide(base_photo_path, headline_lines, body_lines, output_path, slide_num, align='left'):
    """Burn headline + body text onto a photo."""
    # Load and prepare photo
    photo = Image.open(base_photo_path).convert('RGB')
    photo = crop_to_fill(photo, CANVAS_W, CANVAS_H)
    photo = darken_image(photo, factor=0.55)

    w, h = photo.size

    font_head = load_font(FONT_SIZE_HEAD)
    font_body = load_font(FONT_SIZE_BODY)

    # ── Headline block ────────────────────────────────────────────────────────
    add_text_block(photo, headline_lines, font_head, MARGIN_X, MARGIN_TOP, align=align)

    # ── Body block ─────────────────────────────────────────────────────────────
    if body_lines and any(l.strip() for l in body_lines):
        # Body starts below headline, with small gap
        head_bbox = font_head.getbbox("Ay")
        head_lh = head_bbox[3] - head_bbox[1]
        body_start_y = MARGIN_TOP + len(headline_lines) * int(head_lh * LINE_SPACING) + int(head_lh * 0.6)

        add_text_block(photo, body_lines, font_body, MARGIN_X, body_start_y, align=align)

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    photo.save(output_path, 'PNG', quality=92)
    print(f"  Slide {slide_num:02d}: {os.path.basename(output_path)}")
    return output_path


# ── PIN 1: WHY FOLDZ EXISTS (kitchen) — CENTER-aligned ─────────────────────────
PIN1_SLIDES = [
    {"num": 1,  "headline": ["i didn't stop believing", "in budgeting."], "body": ["motherhood just changed", "what my days look like."], "align": "center"},
    {"num": 2,  "headline": ["Before TJ…"], "body": ["I loved envelope budgeting.", "It was simple.", "Every dollar already had", "somewhere to go."], "align": "center"},
    {"num": 3,  "headline": ["Then my days started", "looking different."], "body": ["Packing daycare bags.", "Remembering favourite cups.", "Buying one more thing", "on the way home.", "Trying to fit everything into", "the tiny spaces between", "everything else."], "align": "center"},
    {"num": 4,  "headline": ["The envelopes never", "stopped making sense."], "body": ["My life just stopped looking", "like something they were", "designed for."], "align": "center"},
    {"num": 5,  "headline": ["I tried budgeting", "apps instead."], "body": ["Most of them asked me to", "sit down later.", "Review spending.", "Categorise transactions.", "Catch up."], "align": "center"},
    {"num": 6,  "headline": ["But motherhood had", "already taught me", "something."], "body": ["If something needs \"later\"…", "later usually belongs", "to someone else."], "align": "center"},
    {"num": 7,  "headline": ["I didn't need another", "budgeting app."], "body": ["I needed envelope budgeting…", "that could come with me."], "align": "center"},
    {"num": 8,  "headline": ["So I built Foldz."], "body": ["Not because the world needed", "another finance app.", "Because I did."], "align": "center"},
    {"num": 9,  "headline": ["Foldz wasn't the idea."], "body": ["Motherhood was.", "Foldz was simply the answer."], "align": "center"},
]

# ── PIN 2: INTRODUCTION TO RACHEL (living room) — CENTER-aligned ───────────────
PIN2_SLIDES = [
    {"num": 1,  "headline": ["Foldz is the first app", "I've built."], "body": ["I don't think it'll", "be the last."], "align": "center"},
    {"num": 2,  "headline": ["Motherhood made me", "notice something."], "body": ["The hardest parts of life", "usually aren't the biggest", "problems. They're the", "tiny ones."], "align": "center"},
    {"num": 3,  "headline": ["The things that make", "you sigh…"], "body": ["Every single day."], "align": "center"},
    {"num": 4,  "headline": ["Most people forget", "about them."], "body": ["I keep thinking", "about them."], "align": "center"},
    {"num": 5,  "headline": ["Eventually…"], "body": ["I stop wondering why nobody", "has fixed them.", "I start wondering", "if I can."], "align": "center"},
    {"num": 6,  "headline": ["Foldz is one of", "those moments."], "body": ["It started as a tiny", "frustration. Not a business", "plan."], "align": "center"},
    {"num": 7,  "headline": ["I'm building in public", "because…"], "body": ["The interesting part isn't", "only the finished app.", "It's watching an ordinary", "problem slowly become", "something useful."], "align": "center"},
    {"num": 8,  "headline": ["Some ideas will", "stay ideas."], "body": ["Some won't work.", "Some might become", "the next app."], "align": "center"},
    {"num": 9,  "headline": ["If you're curious about", "what happens when a mum", "keeps turning everyday", "frustrations into", "software…"], "body": ["Welcome.", "You're here from", "the beginning."], "align": "center"},
]


def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output: {OUTPUT_DIR}\n")

    print("=== PIN 1: Why Foldz Exists (kitchen, right-aligned) ===")
    for slide in PIN1_SLIDES:
        out = f"{OUTPUT_DIR}/pin1_slide{slide['num']:02d}.png"
        burn_slide(PHOTO_PIN1, slide['headline'], slide['body'], out, slide['num'], align=slide['align'])

    print("\n=== PIN 2: Introduction to Rachel (living room, left-aligned) ===")
    for slide in PIN2_SLIDES:
        out = f"{OUTPUT_DIR}/pin2_slide{slide['num']:02d}.png"
        burn_slide(PHOTO_PIN2, slide['headline'], slide['body'], out, slide['num'], align=slide['align'])

    print(f"\nDone. {len(PIN1_SLIDES) + len(PIN2_SLIDES)} slides → {OUTPUT_DIR}")


if __name__ == '__main__':
    run()
