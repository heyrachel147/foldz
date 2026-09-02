#!/usr/bin/env python3
"""
Foldz PIN Post Text Burner v9 — Wild.rooted.mama Style
======================================================
Style: WHITE text directly on dark scrim OVERLAY (no text box)
- Dark scrim at top (gradient from ~50% black to 0%)
- White text (#FFFFFF), SF Pro or MarkerFelt
- Soft drop shadow for readability
- Text positioned upper-center, left-aligned blocks
- Matches dark-moody lifestyle photo aesthetic
"""

from PIL import Image, ImageDraw, ImageFont
import textwrap
import os

# Font choices — try handwriting first, fall back to system
HANDWRITING_FONTS = [
    '/System/Library/Fonts/MarkerFelt.ttc',
    '/System/Library/Fonts/Supplemental/Brush Script.ttf',
    '/System/Library/Fonts/NewYorkItalic.ttf',
]
SANS_FONT = '/System/Library/Fonts/STHeiti Light.ttc'
FONT_SIZE = 36
TEXT_COLOR = (255, 255, 255)
SHADOW_COLOR = (0, 0, 0, 140)
SCRIM_TOP_OPACITY = 0.55  # dark scrim at top
SCRIM_HEIGHT_PCT = 0.40   # scrim covers top 40% of image
OUTPUT_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/v9_slides'

def load_font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except:
        pass
    try:
        return ImageFont.truetype(path, size)
    except:
        return ImageFont.load_default()

def get_font():
    """Try handwriting fonts, fall back to STHeiti"""
    for path in HANDWRITING_FONTS:
        if os.path.exists(path):
            f = load_font(path, FONT_SIZE)
            if f != ImageFont.load_default():
                return f, path
    return load_font(SANS_FONT, FONT_SIZE), SANS_FONT

def wrap_text(text, font, max_width):
    """Wrap text to fit within max_width pixels."""
    # Estimate characters per line based on font size
    avg_char_width = FONT_SIZE * 0.55
    cols = int(max_width / avg_char_width)
    paragraphs = text.split('\n')
    lines = []
    for para in paragraphs:
        if not para.strip():
            lines.append("")
        else:
            # Manual wrap preserving intentional breaks
            wrapped = textwrap.wrap(para.strip(), width=cols)
            lines.extend(wrapped if wrapped else [para.strip()])
    while lines and lines[-1] == "":
        lines.pop()
    return lines

def add_scrim(img):
    """Add dark gradient scrim at top of image for text readability."""
    w, h = img.size
    scrim_h = int(h * SCRIM_HEIGHT_PCT)
    
    overlay = Image.new('RGBA', img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    
    # Gradient from top (dark) to bottom (transparent)
    for y in range(scrim_h):
        # Opacity decreases as we go down (linear gradient)
        opacity = int(SCRIM_TOP_OPACITY * 255 * (1 - y / scrim_h))
        draw.line([(0, y), (w, y)], fill=(0, 0, 0, opacity))
    
    # Convert base image to RGBA for compositing
    if img.mode != 'RGBA':
        img = img.convert('RGBA')
    
    return Image.alpha_composite(img, overlay)

def add_text(img, text_lines, font):
    """Add white text with shadow to image."""
    w, h = img.size
    draw = ImageDraw.Draw(img)
    
    # Calculate text block position (upper-center area)
    line_h = int(FONT_SIZE * 1.3)
    total_text_h = len(text_lines) * line_h
    block_width = int(w * 0.85)
    
    # Position: horizontally centered, starting at ~15% from top (below scrim)
    start_x = int(w * 0.08)
    start_y = int(h * 0.10)
    
    # Draw each line
    for i, line in enumerate(text_lines):
        y = start_y + i * line_h
        # Shadow (offset by 2px)
        draw.text((start_x + 2, y + 2), line, font=font, fill=(0, 0, 0, 120))
        # Main text in white
        draw.text((start_x, y), line, font=font, fill=TEXT_COLOR)
    
    return img

def burn_slide(base_photo_path, text_lines, output_path, slide_num):
    """Burn text onto base photo."""
    img = Image.open(base_photo_path).convert('RGBA')
    
    # Resize to standard 9:16 if needed (1080x1920 target)
    target_w, target_h = 1080, 1920
    if img.size != (target_w, target_h):
        img = img.resize((target_w, target_h), Image.LANCZOS)
    
    # Add dark scrim at top
    img = add_scrim(img)
    
    # Add text
    font, font_path = get_font()
    img = add_text(img, text_lines, font)
    
    # Convert back to RGB for JPEG
    if img.mode in ('RGBA', 'P'):
        rgb_img = Image.new('RGB', img.size, (255, 255, 255))
        rgb_img.paste(img, mask=img.split()[-1] if img.mode == 'RGBA' else None)
        img = rgb_img
    
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    img.save(output_path, 'JPEG', quality=92)
    print(f"  Slide {slide_num}: {os.path.basename(output_path)}")
    return output_path

# ── PIN 1: WHY FOLDZ EXISTS (kitchen photo) ────────────────────────────────
PIN1_PHOTO = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/base_photos/img_331b86291f9a.png'

PIN1_SLIDES = [
    {"num": 1,  "text": "I didn't stop believing\nin budgeting.\nI became a mum."},
    {"num": 2,  "text": "Before TJ...\nI loved envelope budgeting.\nIt was simple.\nEvery dollar already had\nsomewhere to go."},
    {"num": 3,  "text": "Then my days started\nlooking different.\nPacking daycare bags.\nRemembering favourite cups.\nBuying one more thing\non the way home."},
    {"num": 4,  "text": "The envelopes never stopped\nmaking sense.\nMy life just stopped looking\nlike something they were\ndesigned for."},
    {"num": 5,  "text": "I tried budgeting apps\ninstead.\nMost of them asked me\nto sit down later.\nReview spending.\nCategorise transactions.\nCatch up."},
    {"num": 6,  "text": "But motherhood had already\ntaught me something.\nIf something needs \"later\"...\nlater usually belongs to\nsomeone else."},
    {"num": 7,  "text": "I didn't need another\nbudgeting app.\nI needed envelope budgeting...\nthat could come with me."},
    {"num": 8,  "text": "So I built Foldz.\nNot because the world needed\nanother finance app.\nBecause I did."},
    {"num": 9,  "text": "Foldz wasn't the idea.\nMotherhood was.\nFoldz was simply the answer."},
]

# ── PIN 2: WHY I'M BUILDING IN PUBLIC (living room photo) ──────────────────
PIN2_PHOTO = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/base_photos/img_daef5d310196.png'

PIN2_SLIDES = [
    {"num": 1,  "text": "Foldz is the first app\nI've built.\nI don't think it'll be\nthe last."},
    {"num": 2,  "text": "Motherhood made me\nnotice something.\nThe hardest parts of life\nusually aren't the biggest\nproblems.\nThey're the tiny ones."},
    {"num": 3,  "text": "The things that make you\nsigh... every single day."},
    {"num": 4,  "text": "Most people forget about them.\nI keep thinking about them."},
    {"num": 5,  "text": "Eventually...\nI stop wondering why nobody\nhas fixed them.\nI start wondering if I can."},
    {"num": 6,  "text": "Foldz is one of those moments.\nIt started as a tiny\nfrustration.\nNot a business plan."},
    {"num": 7,  "text": "I'm building in public because\nI think the interesting part\nisn't only the finished app.\nIt's watching an ordinary\nproblem slowly become\nsomething useful."},
    {"num": 8,  "text": "Some ideas will stay ideas.\nSome won't work.\nSome might become\nthe next app."},
    {"num": 9,  "text": "If you're curious about what\nhappens when a mum keeps\nturning everyday frustrations\ninto software...\nwelcome.\nYou're here from the beginning."},
]

def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output dir: {OUTPUT_DIR}")
    print("\n=== PIN 1: Why Foldz Exists ===")
    for slide in PIN1_SLIDES:
        out = f"{OUTPUT_DIR}/pin1_slide{slide['num']:02d}.jpg"
        burn_slide(PIN1_PHOTO, slide['text'].split('\n'), out, slide['num'])
    
    print("\n=== PIN 2: Why I'm Building in Public ===")
    for slide in PIN2_SLIDES:
        out = f"{OUTPUT_DIR}/pin2_slide{slide['num']:02d}.jpg"
        burn_slide(PIN2_PHOTO, slide['text'].split('\n'), out, slide['num'])
    
    print(f"\nDone. {len(PIN1_SLIDES) + len(PIN2_SLIDES)} slides burned.")

if __name__ == '__main__':
    run()
