#!/usr/bin/env python3
"""
Foldz Posts 8-10 Text Burner — same style as posts 5-7.
White text, 55% darkened background, Avenir font, 1086x1448 (3:4 portrait).
Each slide gets: background photo + per-slide text overlay.
"""

from PIL import Image, ImageDraw, ImageFont
import os
import numpy as np

BASE_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/posts'
OUTPUT_DIR = f'{BASE_DIR}/slides_v3'

# Background photos (raw images, text NOT burned yet)
PHOTO_POST8 = f'{BASE_DIR}/post8/post8_image.png'
PHOTO_POST9 = f'{BASE_DIR}/post9/post9_image.png'
PHOTO_POST10 = f'{BASE_DIR}/post10/post10_image.png'

CANVAS_W, CANVAS_H = 1086, 1448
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


def add_text_block(img, lines, font, start_x, start_y, align='center'):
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


def split_headline_body(text, max_head_chars=60):
    """Split text into headline + body at natural break (period, sentence boundary).
    If first sentence is short → use as headline.
    Otherwise take first sentence as headline.
    """
    text = text.strip()
    # Try to split at sentence boundary
    for sep in ['.\n', '.\r', '?\n', '?\r', '!\n', '!\r']:
        if sep in text:
            parts = text.split(sep, 1)
            headline = (parts[0] + sep.rstrip()).strip()
            body = parts[1].strip() if len(parts) > 1 else ''
            if len(headline) <= max_head_chars and body:
                return headline, body
    # Fallback: first line = headline, rest = body
    lines = text.split('\n')
    if len(lines) >= 2:
        return lines[0].strip(), '\n'.join(lines[1:]).strip()
    # Single paragraph — try splitting by sentence
    import re
    sentences = re.split(r'(?<=[.!?])\s+', text)
    if len(sentences) >= 2:
        return sentences[0].strip(), ' '.join(sentences[1:]).strip()
    return text, ''


def wrap_text_to_lines(text, font, max_width):
    """Wrap text to fit within max_width pixels, return list of lines."""
    import textwrap
    # Estimate characters that fit at this font size (avg char width ~0.55 * font_size for Avenir)
    avg_char_width = int(font.getbbox('Ay')[2] * 0.55)
    cols = max(10, int(max_width / avg_char_width))
    paragraphs = text.strip().split('\n')
    lines = []
    for para in paragraphs:
        if not para.strip():
            lines.append('')
        else:
            wrapped = textwrap.wrap(para.strip(), width=cols)
            lines.extend(wrapped if wrapped else [para.strip()])
    while lines and lines[-1] == '':
        lines.pop()
    return lines


def make_lines(text, font=None, max_width=None):
    """Convert text string to list of non-empty lines, with wrapping."""
    if not text:
        return []
    if font and max_width:
        return wrap_text_to_lines(text, font, max_width)
    return [ln.strip() for ln in text.split('\n') if ln.strip()]


def burn_slide(base_photo_path, headline_text, body_text, output_path, slide_num, align='center'):
    photo = Image.open(base_photo_path).convert('RGB')
    photo = crop_to_fill(photo, CANVAS_W, CANVAS_H)
    photo = darken_image(photo, factor=0.55)

    font_head = load_font(FONT_SIZE_HEAD)
    font_body = load_font(FONT_SIZE_BODY)

    max_text_w = CANVAS_W - 2 * MARGIN_X
    headline_lines = make_lines(headline_text, font_head, max_text_w)
    body_lines = make_lines(body_text, font_body, max_text_w)

    add_text_block(photo, headline_lines, font_head, MARGIN_X, MARGIN_TOP, align=align)

    if body_lines and any(l.strip() for l in body_lines):
        head_bbox = font_head.getbbox("Ay")
        head_lh = head_bbox[3] - head_bbox[1]
        body_start_y = MARGIN_TOP + len(headline_lines) * int(head_lh * LINE_SPACING) + int(head_lh * 0.6)
        add_text_block(photo, body_lines, font_body, MARGIN_X, body_start_y, align=align)

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    photo.save(output_path, 'PNG', quality=92)
    print(f"  [slide{slide_num:02d}] {os.path.basename(output_path)}")
    return output_path


# ── POST 8: I HAVE THE VIDEO. I LOST THE MEMORY. (5 slides) ───────────────────
POST8_SLIDES = [
    ("I have so many videos of my son.\nBut sometimes I scroll back to one from months ago and think…\nwhy did I record this?"),
    ("He's just walking around the living room.\nHolding a spoon.\nBabbling something I can't understand anymore.\nBut I know there was a reason I reached for my phone.\nSomething about that completely ordinary moment made me think:\nI want to remember this."),
    ("And I did save it.\nI just didn't save why.\nMaybe he'd just started making that sound.\nMaybe he'd carried that spoon everywhere for three days.\nMaybe there was something he did all the time then that I've already forgotten."),
    ("I always thought taking so many videos meant I was saving his childhood.\nBut the camera only remembers what happened.\nIt doesn't remember what I noticed."),
    ("And maybe those are the things I'm most afraid of losing.\nNot the birthdays.\nThe tiny things that were once so normal I couldn't imagine forgetting them."),
]

# ── POST 9: I'M BEHIND ALMOST EVERY PHOTO (4 slides) ─────────────────────────
POST9_SLIDES = [
    ("POV:\nYou're the person who remembers to take photos of everyone with your child."),
    ("Then one day you look through the photos…\nand realise you're barely in them.\nNot because you weren't there.\nBecause you were behind almost every one."),
    ("And I don't really want more photos of us looking at the camera.\nI want the photos I would have taken of us…\nif I wasn't the one holding it."),
    ("Him climbing onto me when he's tired.\nHolding my hand without looking.\nBoth of us sitting on the floor doing absolutely nothing worth photographing.\nI was there for so much of his childhood.\nI want to be in the memories too."),
]

# ── POST 10: I'M BUDGETING FOR SOMEONE WHO KEEPS CHANGING (6 slides) ─────────
POST10_SLIDES = [
    ("One strange thing about budgeting for my son:\nsometimes I finish deciding what he needs…\nand then he changes."),
    ("The clothes I thought would last don't.\nSomething he was obsessed with three weeks ago is suddenly forgotten.\nSomething I didn't think we'd need becomes incredibly useful.\nHe's not even two.\nChanging is basically his full-time job."),
    ("But I noticed I wasn't giving our budget the same freedom to change.\nOnce I'd decided:\nthis much for this,\nthis much for that,\nchanging it somehow felt like I'd planned badly.\nWhich is quite funny when the person I'm planning for can have different feet, interests and opinions by next month."),
    ("I used to think being good at budgeting meant making a good plan and sticking to it.\nMotherhood has made me think about that differently.\nMaybe a good plan is also one you're allowed to change when you know something you didn't know before.\nThe plan was made for our life.\nOur life wasn't made to obey the plan."),
    ("That's something I wanted to keep simple with Foldz.\nI like envelopes because I can decide what our money is for and see those decisions clearly.\nBut they're still my decisions.\nI'm allowed to change them when our life changes."),
    ("Foldz is the simple envelope budgeting app I built for my iPhone.\nI set an amount for each envelope, log what I spend and see what's left.\nThe plan stays visible.\nThe decisions still belong to me.\nFoldz is on the App Store.\nlink in bio ↓"),
]


def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output: {OUTPUT_DIR}\n")

    # Post 8
    print("=== Post 8: I HAVE THE VIDEO. I LOST THE MEMORY. (5 slides) ===")
    for i, text in enumerate(POST8_SLIDES, 1):
        headline, body = split_headline_body(text)
        out = f"{OUTPUT_DIR}/post8_slide{i:02d}.png"
        burn_slide(PHOTO_POST8, headline, body, out, i, align='center')

    # Post 9
    print("\n=== Post 9: I'M BEHIND ALMOST EVERY PHOTO (4 slides) ===")
    for i, text in enumerate(POST9_SLIDES, 1):
        headline, body = split_headline_body(text)
        out = f"{OUTPUT_DIR}/post9_slide{i:02d}.png"
        burn_slide(PHOTO_POST9, headline, body, out, i, align='center')

    # Post 10
    print("\n=== Post 10: I'M BUDGETING FOR SOMEONE WHO KEEPS CHANGING (6 slides) ===")
    for i, text in enumerate(POST10_SLIDES, 1):
        headline, body = split_headline_body(text)
        out = f"{OUTPUT_DIR}/post10_slide{i:02d}.png"
        burn_slide(PHOTO_POST10, headline, body, out, i, align='center')

    print(f"\nDone.")


if __name__ == '__main__':
    run()
