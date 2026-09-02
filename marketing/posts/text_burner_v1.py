#!/usr/bin/env python3
"""
Foldz Posts 5-7 Text Burner — same style as pinned posts (text_burner_v11.py)
One darkened background photo + featured slide text per post.
"""

from PIL import Image, ImageDraw, ImageFont
import os
import numpy as np

# ── Config ────────────────────────────────────────────────────────────────────
BASE_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/posts'
OUTPUT_DIR = f'{BASE_DIR}/slides_v1'

# Background photos (saved from Discord cache)
PHOTO_POST5 = f'{BASE_DIR}/post5_why_is_it_easier_to_spend_40_bg.jpg'   # bedroom flat-lay
PHOTO_POST6 = f'{BASE_DIR}/post6_the_40_class_bg.jpg'                    # PLAYHOOD play café
PHOTO_POST7 = f'{BASE_DIR}/post7_i_budgeted_for_this_bg.jpg'             # Montessori boy, Japandi room

CANVAS_W, CANVAS_H = 1086, 1448   # 3:4 portrait — same as pinned posts
FONT_PATH = '/System/Library/Fonts/Avenir.ttc'
FONT_SIZE_HEAD = 52
FONT_SIZE_BODY = 42
TEXT_COLOR = (255, 255, 255)
SHADOW_COLOR = (15, 8, 3)
SHADOW_OFFSET = 1
MARGIN_X = int(CANVAS_W * 0.09)
MARGIN_TOP = int(CANVAS_H * 0.38)
LINE_SPACING = 0.95


def load_font(size):
    try:
        return ImageFont.truetype(FONT_PATH, size)
    except Exception as e:
        print(f"  [!] Font load failed: {e}")
        return ImageFont.load_default()


def darken_image(img, factor=0.55):
    arr = np.array(img).astype(np.float32)
    arr = arr * factor
    arr = np.clip(arr, 0, 255).astype(np.uint8)
    return Image.fromarray(arr)


def crop_to_fill(img, target_w, target_h):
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


def add_text_block(img, lines, font, start_x, start_y, align='left'):
    draw = ImageDraw.Draw(img)
    w = img.size[0]

    bbox = font.getbbox("Ay")
    lh = int((bbox[3] - bbox[1]) * LINE_SPACING)

    for i, line in enumerate(lines):
        if not line.strip():
            continue
        y = start_y + i * lh

        bbox_text = draw.textbbox((0, 0), line, font=font)
        tw = bbox_text[2] - bbox_text[0]

        if align == 'right':
            x = w - MARGIN_X - tw
        elif align == 'center':
            x = (w - tw) // 2
        else:
            x = start_x

        draw.text((x + SHADOW_OFFSET, y + SHADOW_OFFSET), line, font=font, fill=SHADOW_COLOR)
        draw.text((x, y), line, font=font, fill=TEXT_COLOR)


def burn_slide(base_photo_path, headline_lines, body_lines, output_path, slide_label, align='center'):
    photo = Image.open(base_photo_path).convert('RGB')
    photo = crop_to_fill(photo, CANVAS_W, CANVAS_H)
    photo = darken_image(photo, factor=0.55)

    font_head = load_font(FONT_SIZE_HEAD)
    font_body = load_font(FONT_SIZE_BODY)

    add_text_block(photo, headline_lines, font_head, MARGIN_X, MARGIN_TOP, align=align)

    if body_lines and any(l.strip() for l in body_lines):
        head_bbox = font_head.getbbox("Ay")
        head_lh = head_bbox[3] - head_bbox[1]
        body_start_y = MARGIN_TOP + len(headline_lines) * int(head_lh * LINE_SPACING) + int(head_lh * 0.6)
        add_text_block(photo, body_lines, font_body, MARGIN_X, body_start_y, align=align)

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    photo.save(output_path, 'PNG', quality=92)
    print(f"  [{slide_label}] → {os.path.basename(output_path)}")
    return output_path


# ── Post 5 — Why Is It Easier to Spend $40 on Him? ───────────────────────────
# Hook: the asymmetry — spending on son is effortless, spending on herself needs justification
POST5_SLIDE = {
    "headline": ['Something for him:', '"He\'ll love this."'],
    "body": ['Something for me:', '"Do I really need this?"'],
    "align": "center"
}

# ── Post 6 — The $40 Class ───────────────────────────────────────────────────
# Hook: the mental load of figuring out if you can afford it — without needing the whole budget
POST6_SLIDE = {
    "headline": ['I don\'t need to think about', 'the whole budget to answer that.'],
    "body": ['I need one number:', "what's left for kids stuff?"],
    "align": "center"
}

# ── Post 7 — I Budgeted for This ──────────────────────────────────────────────
# Hook: the relief of seeing there's room — not a warning, a green light
POST7_SLIDE = {
    "headline": ['"$60 left."'],
    "body": ["That number isn't a warning.", "It's a relief.", "There's room for this."],
    "align": "center"
}


def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output: {OUTPUT_DIR}\n")

    print("=== Post 5: Why Is It Easier to Spend $40 on Him? ===")
    burn_slide(
        PHOTO_POST5,
        POST5_SLIDE["headline"],
        POST5_SLIDE["body"],
        f"{OUTPUT_DIR}/post5_slide01.png",
        "Post5",
        align=POST5_SLIDE["align"]
    )

    print("\n=== Post 6: The $40 Class ===")
    burn_slide(
        PHOTO_POST6,
        POST6_SLIDE["headline"],
        POST6_SLIDE["body"],
        f"{OUTPUT_DIR}/post6_slide01.png",
        "Post6",
        align=POST6_SLIDE["align"]
    )

    print("\n=== Post 7: I Budgeted for This ===")
    burn_slide(
        PHOTO_POST7,
        POST7_SLIDE["headline"],
        POST7_SLIDE["body"],
        f"{OUTPUT_DIR}/post7_slide01.png",
        "Post7",
        align=POST7_SLIDE["align"]
    )

    print(f"\nDone. 3 slides → {OUTPUT_DIR}")


if __name__ == '__main__':
    run()
