#!/usr/bin/env python3
"""
Foldz PIN Post Text Burner v10 — Reference-Accurate Wild.rooted.mama Style
==========================================================================
Key differences from v9:
- TWO-FONT system: Brush Script (headline) + Helvetica Neue (body)
- NO dark scrim — white text on bright photo
- Soft drop shadow (offset 3px, dark with proper alpha)
- Headline: upper-left, large (80-90pt)
- Body: lower-left or lower-right, smaller (48-54pt), ragged-right
- Generous leading and tracking for that "handwritten editorial" feel
"""

from PIL import Image, ImageDraw, ImageFont
import textwrap
import os

# ── Font paths ──────────────────────────────────────────────────────────────────
BRUSH_SCRIPT  = '/System/Library/Fonts/Supplemental/Brush Script.ttf'
SANS_REGULAR  = '/System/Library/Fonts/HelveticaNeue.ttc'
HEADLINE_SIZE = 90   # pt — big script headline
BODY_SIZE     = 48   # pt — clean sans-serif body
PADDING_LEFT  = 80   # px from left edge
PADDING_TOP   = 120  # px from top for headline area
TEXT_COLOR    = (255, 255, 255)
SHADOW_COLOR  = (5, 3, 2)         # near-black warm
SHADOW_OFFSET = (4, 4)             # px offset for drop shadow
SHADOW_BLUR   = 10                 # px blur radius for soft shadow
OUTPUT_DIR    = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/v10_slides'

def load_font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception as e:
        print(f"  [!] Font load failed ({path}): {e}")
        return ImageFont.load_default()

def wrap_text_approx(text, font, max_width, avg_char_ratio=0.55):
    """Wrap text based on estimated character count for the font."""
    avg_char_w = int(max_width / (len(text) / avg_char_ratio + 1))
    cols = max(10, int(max_width / avg_char_ratio / HEADLINE_SIZE * 1.8))
    cols = min(cols, 45)
    return textwrap.wrap(text, width=cols)

def draw_drop_shadow(draw, pos, text, font, shadow_color, offset):
    """Draw text with a solid drop shadow behind it."""
    ox, oy = offset
    sx, sy = pos[0] + ox, pos[1] + oy
    # Draw multiple shadow passes for a soft glow effect
    for a in [80, 50, 25]:
        draw.text((sx, sy), text, font=font, fill=(*shadow_color[:3], a))
        sx += 0.5
        sy += 0.5
    # Main white text
    draw.text(pos, text, font=font, fill=TEXT_COLOR)

def add_text_block(img, lines, font, start_x, start_y, line_spacing=1.25, align='left'):
    """Add a block of text lines with proper leading."""
    w, h = img.size
    draw = ImageDraw.Draw(img)
    
    # Calculate line height
    if hasattr(font, 'getsize'):
        _, line_h_val = font.getsize("Ay")
    else:
        bbox = font.getbbox("Ay")
        line_h_val = bbox[3] - bbox[1]
    actual_lh = int(line_h_val * line_spacing)
    
    for i, line in enumerate(lines):
        y = start_y + i * actual_lh
        if align == 'right':
            # Measure text width for right alignment
            if hasattr(font, 'getsize'):
                tw, _ = font.getsize(line)
            else:
                bbox = font.getbbox(line)
                tw = bbox[2] - bbox[0]
            x = w - PADDING_LEFT - tw
        else:
            x = start_x
        draw_drop_shadow(draw, (x, y), line, font, SHADOW_COLOR, SHADOW_OFFSET)

def crop_to_fill(img, target_w, target_h):
    """Resize to cover target frame, center-cropping excess."""
    img_w, img_h = img.size
    target_ratio = target_w / target_h
    img_ratio = img_w / img_h

    if img_ratio > target_ratio:
        # Image is wider than target — scale by height, crop width
        scale_h = target_h
        scale_w = int(img_w * (target_h / img_h))
        img = img.resize((scale_w, scale_h), Image.LANCZOS)
        # Center crop
        left = (scale_w - target_w) // 2
        img = img.crop((left, 0, left + target_w, target_h))
    else:
        # Image is taller than target — scale by width, crop height
        scale_w = target_w
        scale_h = int(img_h * (target_w / img_w))
        img = img.resize((scale_w, scale_h), Image.LANCZOS)
        # Center crop
        top = (scale_h - target_h) // 2
        img = img.crop((0, top, target_w, top + target_h))

    return img


def burn_slide(base_photo_path, headline, body_lines, output_path, slide_num):
    """Burn headline (Brush Script, upper-left) + body (Helvetica Neue, lower-left)."""
    img = Image.open(base_photo_path).convert('RGBA')

    # Resize to fill 9:16 frame (crop to fill, don't stretch)
    target_w, target_h = 1080, 1920
    img = crop_to_fill(img, target_w, target_h)
    
    brush_font = load_font(BRUSH_SCRIPT, HEADLINE_SIZE)
    sans_font  = load_font(SANS_REGULAR, BODY_SIZE)
    
    # ── Headline block (upper-left) ──────────────────────────────────────────
    # Split headline by \n into lines
    headline_lines = [l for l in headline.split('\n') if l]
    # Use wrap for headline too if it's very long
    max_headline_w = int(target_w * 0.88)
    headline_wrapped = []
    for hl in headline_lines:
        if hasattr(brush_font, 'getsize'):
            line_w = brush_font.getsize(hl)[0]
        else:
            bbox = brush_font.getbbox(hl)
            line_w = bbox[2] - bbox[0]
        if line_w > max_headline_w:
            wrapped = textwrap.wrap(hl, width=int(len(hl) * 0.7))
            headline_wrapped.extend(wrapped)
        else:
            headline_wrapped.append(hl)
    
    add_text_block(img, headline_wrapped, brush_font,
                   PADDING_LEFT, PADDING_TOP, line_spacing=1.15, align='left')
    
    # ── Body block (lower area) ───────────────────────────────────────────────
    if body_lines and body_lines != ['']:
        # Position body starting at ~55% down the image
        body_start_y = int(target_h * 0.52)
        
        # Wrap body text
        max_body_w = int(target_w * 0.80)
        body_wrapped = []
        for para in body_lines:
            para = para.strip()
            if not para:
                continue
            wrapped = textwrap.wrap(para, width=36)
            body_wrapped.extend(wrapped)
            body_wrapped.append('')  # paragraph break
        
        # Remove trailing empty line
        while body_wrapped and body_wrapped[-1] == '':
            body_wrapped.pop()
        
        add_text_block(img, body_wrapped, sans_font,
                       PADDING_LEFT, body_start_y, line_spacing=1.35, align='left')
    
    # ── Convert RGBA → RGB for JPEG ───────────────────────────────────────────
    background = Image.new('RGB', img.size, (30, 25, 20))
    if img.mode == 'RGBA':
        background.paste(img, mask=img.split()[3])
    else:
        background = img.convert('RGB')
    
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    background.save(output_path, 'JPEG', quality=92)
    print(f"  Slide {slide_num:02d}: {os.path.basename(output_path)}")
    return output_path


# ── PIN 1: WHY FOLDZ EXISTS (kitchen photo) ──────────────────────────────────
# Structure: headline (top-left) + body (lower-left, wrapped)
# Based on approved copy from v9 — adjust per slide
PIN1_PHOTO = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/base_photos/img_331b86291f9a.png'

PIN1_SLIDES = [
    # Slide 1 — big headline only
    {"num": 1,  "headline": "Why Foldz\nExists",
     "body": ""},
    # Slide 2 — headline + body
    {"num": 2,  "headline": "Before TJ...",
     "body": "I loved envelope budgeting.\nIt was simple. Every dollar already had somewhere to go."},
    {"num": 3,  "headline": "Then my days\nstarted looking\ndifferent.",
     "body": "Packing daycare bags. Remembering favourite cups.\nBuying one more thing on the way home."},
    {"num": 4,  "headline": "The envelopes\nnever stopped\nmaking sense.",
     "body": "My life just stopped looking like something\nthey were designed for."},
    {"num": 5,  "headline": "I tried other\nbudgeting apps.",
     "body": "Most asked me to sit down later. Review spending.\nCategorise transactions. Catch up."},
    {"num": 6,  "headline": "But motherhood\nhad already taught\nme something.",
     "body": "If something needs \"later\"...\nlater usually belongs to someone else."},
    {"num": 7,  "headline": "I didn't need\nanother budgeting\napp.",
     "body": "I needed envelope budgeting...\nthat could come with me."},
    {"num": 8,  "headline": "So I built Foldz.",
     "body": "Not because the world needed another finance app.\nBecause I did."},
    {"num": 9,  "headline": "Foldz wasn't\nthe idea.",
     "body": "Motherhood was.\nFoldz was simply the answer."},
]

# ── PIN 2: WHY I'M BUILDING IN PUBLIC (living room photo) ─────────────────────
PIN2_PHOTO = '/Volumes/JC/projects/Apps/foldz/marketing/pinned_posts/base_photos/img_daef5d310196.png'

PIN2_SLIDES = [
    {"num": 1,  "headline": "Why I'm Building\nin Public",
     "body": ""},
    {"num": 2,  "headline": "Motherhood made\nme notice\nsomething.",
     "body": "The hardest parts of life usually aren't\nthe biggest problems. They're the tiny ones."},
    {"num": 3,  "headline": "The things that\nmake you sigh...\nevery single day.",
     "body": "Most people forget about them.\nI keep thinking about them."},
    {"num": 4,  "headline": "Eventually...",
     "body": "I stop wondering why nobody has fixed them.\nI start wondering if I can."},
    {"num": 5,  "headline": "Foldz is one of\nthose moments.",
     "body": "It started as a tiny frustration.\nNot a business plan."},
    {"num": 6,  "headline": "I'm building\nin public because...",
     "body": "The interesting part isn't only the finished app.\nIt's watching an ordinary problem slowly\nbecome something useful."},
    {"num": 7,  "headline": "Some ideas will\nstay ideas.",
     "body": "Some won't work.\nSome might become the next app."},
    {"num": 8,  "headline": "If you're curious\nabout what happens\nwhen a mum keeps\nturning everyday\nfrustrations into\nsoftware...",
     "body": ""},
    {"num": 9,  "headline": "Welcome.",
     "body": "You're here from the beginning."},
]


def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output dir: {OUTPUT_DIR}\n")

    print("=== PIN 1: Why Foldz Exists ===")
    for slide in PIN1_SLIDES:
        out = f"{OUTPUT_DIR}/pin1_slide{slide['num']:02d}.jpg"
        body = [slide.get('body', '')] if slide.get('body') else []
        if isinstance(body, str):
            body = [b.strip() for b in body.split('\n') if b.strip()]
        burn_slide(PIN1_PHOTO, slide['headline'], body, out, slide['num'])

    print("\n=== PIN 2: Why I'm Building in Public ===")
    for slide in PIN2_SLIDES:
        out = f"{OUTPUT_DIR}/pin2_slide{slide['num']:02d}.jpg"
        body = [slide.get('body', '')] if slide.get('body') else []
        if isinstance(body, str):
            body = [b.strip() for b in body.split('\n') if b.strip()]
        burn_slide(PIN2_PHOTO, slide['headline'], body, out, slide['num'])

    print(f"\nDone. {len(PIN1_SLIDES) + len(PIN2_SLIDES)} slides burned to {OUTPUT_DIR}")


if __name__ == '__main__':
    run()
