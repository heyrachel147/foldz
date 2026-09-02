#!/usr/bin/env python3
"""
Foldz PIN 1 Carousel — Creator-Native Style
============================================
Spec: 1080x1350 (4:5), Avenir Next ~50px, center-aligned, white text with soft shadow.
Same photo reused for all slides. No darkening. No logo/branding.
"""

from PIL import Image, ImageDraw, ImageFont
import os

# ── Paths ──────────────────────────────────────────────────────────────────────
MASTER_PHOTO = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/base_photos/pin1_new.png'
OUTPUT_DIR   = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/carousel_slides'

# ── Canvas ──────────────────────────────────────────────────────────────────────
CANVAS_W, CANVAS_H = 1080, 1350

# ── Typography ──────────────────────────────────────────────────────────────────
FONT_PRIMARY = '/System/Library/Fonts/Avenir Next.ttc'
FONT_SIZE    = 50        # primary px — spec range 46-52
FONT_RANGE   = (46, 54)  # acceptable range
TEXT_COLOR   = (255, 255, 255, 255)

# Shadow — soft, subtle (per spec: 20-30% opacity, 3-5px blur, 1-2px offset)
SHADOW_COLOR = (0, 0, 0, 64)   # ~25% opacity black
SHADOW_BLUR = 4
SHADOW_OX   = 0
SHADOW_OY   = 2    # 2px down (spec: 1-2px)

# Text block — center-aligned, 65-78% canvas width (per spec)
TEXT_BLOCK_W = int(CANVAS_W * 0.72)   # 778px ≈ 72% of canvas

# Vertical position — 45-65% down canvas (per spec)
TEXT_TOP_MIN = int(CANVAS_H * 0.45)
TEXT_TOP_MAX = int(CANVAS_H * 0.65)

# Line spacing — 1.10-1.20 × font size (per spec)
LINE_SPACING = 1.15


def load_font(size):
    """Load Avenir Next at specified size."""
    try:
        return ImageFont.truetype(FONT_PRIMARY, size)
    except Exception:
        return ImageFont.load_default()


def measure_text(text, font):
    """Return (width, height) of rendered text."""
    if hasattr(font, 'getbbox'):
        bbox = font.getbbox(text)
        return bbox[2] - bbox[0], bbox[3] - bbox[1]
    return font.getsize(text)


def wrap_text(text, font, max_width):
    """Wrap text to fit within max_width, returning list of lines."""
    words = text.split()
    lines, current = [], ''
    for word in words:
        test = (current + ' ' + word).strip()
        if measure_text(test, font)[0] <= max_width:
            current = test
        else:
            if current:
                lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def burn_slide(slide_num, copy_lines, output_path):
    """Burn CENTER-ALIGNED lowercase conversational text onto master photo."""
    # ── Load & resize photo ──────────────────────────────────────────────────
    img = Image.open(MASTER_PHOTO).convert('RGBA')
    photo_w, photo_h = img.size
    target_ratio = CANVAS_W / CANVAS_H   # 0.800

    if photo_w / photo_h > target_ratio:
        # Photo wider — scale to height, center-crop width
        scale_h = CANVAS_H
        scale_w = int(photo_w * (CANVAS_H / photo_h))
        img = img.resize((scale_w, scale_h), Image.LANCZOS)
        left = (scale_w - CANVAS_W) // 2
        img = img.crop((left, 0, left + CANVAS_W, CANVAS_H))
    else:
        # Photo taller — scale to width, center-crop height
        scale_w = CANVAS_W
        scale_h = int(photo_h * (CANVAS_W / photo_w))
        img = img.resize((scale_w, scale_h), Image.LANCZOS)
        top = (scale_h - CANVAS_H) // 2
        img = img.crop((0, top, CANVAS_W, top + CANVAS_H))

    img_rgb = img.convert('RGB')

    # ── Font sizing ──────────────────────────────────────────────────────────
    total_chars = sum(len(l) for l in copy_lines)
    if len(copy_lines) == 1 and len(copy_lines[0]) <= 12:
        # Brand-end card — larger
        fsize = FONT_RANGE[1]   # 54px
    elif total_chars < 60:
        fsize = FONT_RANGE[1]   # 54px
    elif total_chars > 140:
        fsize = FONT_RANGE[0] - 2  # 44px
    elif total_chars > 100:
        fsize = FONT_RANGE[0]   # 46px
    else:
        fsize = FONT_SIZE  # 50px

    font = load_font(fsize)

    # ── Wrap copy ─────────────────────────────────────────────────────────────
    wrapped = []
    for line in copy_lines:
        if not line.strip():
            wrapped.append('')
        elif measure_text(line, font)[0] <= TEXT_BLOCK_W:
            wrapped.append(line)
        else:
            wrapped.extend(wrap_text(line, font, TEXT_BLOCK_W))

    # ── Vertical position — center in 45-65% band ─────────────────────────────
    line_h = int(fsize * LINE_SPACING)
    total_text_h = len(wrapped) * line_h
    band_height = TEXT_TOP_MAX - TEXT_TOP_MIN
    text_top = TEXT_TOP_MIN + max(0, (band_height - total_text_h) // 2)

    # Center the text block horizontally
    center_x = CANVAS_W // 2

    # ── Build final RGBA image ────────────────────────────────────────────────
    img_final = img_rgb.convert('RGBA')
    draw = ImageDraw.Draw(img_final)

    # ── Draw each line — CENTER-ALIGNED ──────────────────────────────────────
    for i, line in enumerate(wrapped):
        line_w, line_h_actual = measure_text(line, font)
        y = text_top + i * line_h
        x = center_x - line_w // 2   # horizontally centered

        # Soft shadow — single blurred pass
        for blur_i in range(SHADOW_BLUR):
            alpha = int(SHADOW_COLOR[3] * (1 - blur_i / SHADOW_BLUR))
            shadow_clr = (*SHADOW_COLOR[:3], alpha)
            draw.text((x + SHADOW_OX, y + SHADOW_OY + blur_i),
                      line, font=font, fill=shadow_clr)

        # Main text
        draw.text((x, y), line, font=font, fill=TEXT_COLOR)

    # ── Convert to RGB ───────────────────────────────────────────────────────
    rgb = Image.new('RGB', img_final.size, (255, 255, 255))
    rgb.paste(img_final, mask=img_final.split()[3] if img_final.mode == 'RGBA' else None)

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    rgb.save(output_path, 'PNG', quality=95)
    print(f"  Slide {slide_num:02d}: {os.path.basename(output_path)}")
    return output_path


# ── PIN 1 COPY — Why Foldz Exists ─────────────────────────────────────────────
PIN1_SLIDES = [
    # Slide 1 — hook
    {"num": 1,  "lines": ["i didn't stop believing in budgeting.",
                          "motherhood just changed what my days look like."]},
    # Slide 2
    {"num": 2,  "lines": ["before TJ...",
                          "i used to love setting up my budgeting envelopes.",
                          "every sunday. paper and pen. it was my thing."]},
    # Slide 3
    {"num": 3,  "lines": ["then i became a mum.",
                          "and the rituals stopped.",
                          "not because i stopped caring —",
                          "because the days stopped looking like mine."]},
    # Slide 4
    {"num": 4,  "lines": ["every sunday ritual got swallowed",
                          "by 'just survive today.'"]},
    # Slide 5
    {"num": 5,  "lines": ["i didn't fall out of love with budgeting.",
                          "i just ran out of minutes in the day",
                          "to sit down and do it properly."]},
    # Slide 6
    {"num": 6,  "lines": ["the envelopes never stopped making sense.",
                          "my life just stopped looking like",
                          "something they were designed for."]},
    # Slide 7
    {"num": 7,  "lines": ["so i started working on something.",
                          "not a finance app.",
                          "a budgeting tool that fits around a mum's real day."]},
    # Slide 8
    {"num": 8,  "lines": ["the kind of tool that doesn't ask you",
                          "to find 20 minutes at a desk.",
                          "because sometimes you don't have 20 seconds."]},
    # Slide 9 — brand
    {"num": 9,  "lines": ["foldz."]},
]


def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output: {OUTPUT_DIR}")
    print(f"Master: {MASTER_PHOTO}\n")
    for slide in PIN1_SLIDES:
        out = f"{OUTPUT_DIR}/pin1_s{slide['num']:02d}.png"
        burn_slide(slide['num'], slide['lines'], out)
    print(f"\nDone. {len(PIN1_SLIDES)} slides.")


if __name__ == '__main__':
    run()
