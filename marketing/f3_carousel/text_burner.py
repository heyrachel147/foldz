#!/usr/bin/env python3
"""
Foldz Carousel Text Burner v8 — Per-Slide Position Control
============================================================
Style: BLACK text on WHITE opaque box (matches atthechias reference)
- White fill box behind text (opaque, no transparency)
- Black text (#1A1A1A), Helvetica Neue

CHANGED v8: Per-slide position control
- Post2 (bedroom): subject left-center → text right-aligned, y=38% (unchanged)
- Post3 (kitchen): subject upper-right → text LEFT-aligned, y=22%
- Locked 18pt font across ALL slides (same size)
- Box width: 60% of image width
- Box position: varies per slide to avoid subject overlap
"""

from PIL import Image, ImageDraw, ImageFont
import textwrap
import os

FONT_PATH = '/System/Library/Fonts/HelveticaNeue.ttc'
LOCKED_FONT_SIZE = 32          # was 18 — reference uses ~32pt
BOX_WIDTH_PCT = 0.45           # was 0.60 — reference ~43.5%
BOX_PADDING = 14
TEXT_COLOR = (26, 26, 26)
BOX_COLOR  = (255, 255, 255)

# ── Slide definitions with per-slide position ─────────────────────────────────
# Position keys: 'align' (left/right), 'x_pct' (0=left, 1=right edge),
#                'y_pct' (vertical center of box as % height)

POST2_SLIDES = [
    {"num": 1, "text": "TJ has one blue cup he always asks for before bed.\nTiny chip on the rim.\nIf I hand him the red one, he gives it straight back.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 2, "text": "I never have to remember that.\nI just know.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 3, "text": "This afternoon I couldn't remember how much we'd set aside for groceries.\nI'd checked it that morning.\nBy lunchtime it had disappeared.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 4, "text": "That night he wanted the same book again.\nThe one about the bear.\nFourth time.\nI didn't even need to look at the pages.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 5, "text": "Halfway through reading...\nI suddenly remembered the grocery number.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 6, "text": "Not because I'd tried harder.\nBecause I'd finally stopped trying.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 7, "text": "It made me wonder...\nMaybe my brain isn't forgetting.\nMaybe it already decided what mattered more.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 8, "text": "The grocery number never disappeared.\nIt just didn't belong in my head anymore.\nFoldz could remember that one instead.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
    {"num": 9, "text": "I'd rather my head stay full of blue cups...\nthan grocery totals.\nI think that's exactly how it should be.",
     "align": "right", "x_pct": 1.0, "y_pct": 0.38},
]

# Post3: kitchen scene, toddler in upper-right
# → text goes UPPER-LEFT (negative space = white cabinets)
POST3_SLIDES = [
    {"num": 1, "text": "Every night after TJ goes to bed, I tell myself the same thing.\n\"I'll just finish a few things first.\"",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 2, "text": "Wash the bottles.\nPack tomorrow's daycare bag.\nFold the tiny pajamas.\nFind the missing sock.\nReply to the teacher.\nUpdate the budget.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 3, "text": "Five of those things happen.\nOne quietly waits until tomorrow.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 4, "text": "Tomorrow has its own bottles.\nIts own pajamas.\nIts own missing sock.\nIts own teacher message.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 5, "text": "I used to think I just needed to be more disciplined.\nBut I kept noticing something.\nThe budget was always competing with people.\nAnd people kept winning.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 6, "text": "I never postponed updating the budget because it was difficult.\nI postponed it because every night there was someone I loved more than the budget.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 7, "text": "That's when I realised \"I'll do it later\" wasn't a plan.\nIt was the exact moment tomorrow's homework began.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 8, "text": "So Foldz asks something different.\nTen seconds while I'm already spending.\nNot thirty minutes after everyone has finally gone to bed.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
    {"num": 9, "text": "The best budgeting habit I ever built...\nwas the one that stopped asking me to choose between my family...\nand keeping the budget alive.",
     "align": "left", "x_pct": 0.0, "y_pct": 0.22},
]

# ── HELPERS ───────────────────────────────────────────────────────────────────

def load_font(size):
    try:
        return ImageFont.truetype(FONT_PATH, size)
    except:
        return ImageFont.load_default()

def wrap_text(draw, text, font, max_width):
    """Split on \\n, wrap each paragraph, return flat list of non-trailing lines.
    
    Uses fixed column width for 32pt: cols=30 (reference Instagram auto-wrap at 32pt).
    """
    COLS = 30  # fixed column count — matches Instagram auto-wrap at 32pt
    paragraphs = text.split('\n')
    lines = []
    for para in paragraphs:
        if not para.strip():
            lines.append("")
        else:
            wrapped = textwrap.wrap(para.strip(), width=COLS)
            lines.extend(wrapped if wrapped else [para.strip()])
    while lines and lines[-1] == "":
        lines.pop()
    return lines

def measure_block(draw, lines, font, line_spacing=4):
    """Return (block_width, block_height)."""
    widths, heights = [], []
    for ln in lines:
        bbox = draw.textbbox((0, 0), ln, font=font)
        widths.append(bbox[2] - bbox[0])
        heights.append(bbox[3] - bbox[1])
    return max(widths) if widths else 0, sum(heights) + (len(lines) - 1) * line_spacing

# ── MAIN PROCESSING ───────────────────────────────────────────────────────────

def process_slide(base_path, out_path, text,
                  align="right", x_pct=1.0, y_pct=0.38,
                  box_width_pct=BOX_WIDTH_PCT,
                  font_size=LOCKED_FONT_SIZE):
    img = Image.open(base_path).convert('RGBA')
    W, H = img.size

    draw = ImageDraw.Draw(img)
    font = load_font(font_size)

    inner_w = int(W * box_width_pct) - 2 * BOX_PADDING
    lines = wrap_text(draw, text, font, inner_w)
    block_w, block_h = measure_block(draw, lines, font)

    box_w = block_w + 2 * BOX_PADDING
    box_h = block_h + 2 * BOX_PADDING

    # Position: y always based on y_pct
    box_y = int(H * y_pct) - box_h // 2

    # x based on alignment
    if align == "right":
        box_x = W - box_w
    elif align == "left":
        box_x = 0
    else:  # center
        box_x = (W - box_w) // 2

    # Clamp to image bounds
    if box_y < 0:
        box_y = 0
    if box_x < 0:
        box_x = 0

    # Draw white box (opaque)
    ImageDraw.Draw(img).rectangle(
        [box_x, box_y, box_x + box_w, box_y + box_h],
        fill=BOX_COLOR
    )

    # Draw black text inside box
    text_draw = ImageDraw.Draw(img)
    y = box_y + BOX_PADDING
    for ln in lines:
        if ln == "":
            if y > box_y + BOX_PADDING:
                y += int(4 * 1.5)
            continue
        text_draw.text(
            (box_x + BOX_PADDING, y),
            ln,
            font=font,
            fill=TEXT_COLOR
        )
        bbox = text_draw.textbbox((0, 0), ln, font=font)
        lh = bbox[3] - bbox[1]
        y += lh + 4

    final = Image.new('RGB', img.size, (0, 0, 0))
    final.paste(img, mask=img.split()[3])
    final.save(out_path, 'JPEG', quality=92)
    return box_w, box_h, box_x, box_y


def burn_post(base_path, output_dir, slides, label):
    os.makedirs(output_dir, exist_ok=True)
    print(f"\n{'='*60}")
    print(f"{label}")
    print(f"{'='*60}")

    for slide in slides:
        num   = slide["num"]
        text  = slide["text"]
        align = slide.get("align", "right")
        x_pct = slide.get("x_pct", 1.0)
        y_pct = slide.get("y_pct", 0.38)
        out   = os.path.join(output_dir, f"{label}_slide{num:02d}.jpg")

        bw, bh, bx, by = process_slide(base_path, out, text,
                                       align=align, x_pct=x_pct, y_pct=y_pct)
        print(f"  Slide {num:2d}: align={align:5s} x_pct={x_pct:.2f} y_pct={y_pct:.2f} "
              f"→ box={bw}x{bh} at ({bx},{by})")

    print(f"Done — {len(slides)} slides → {output_dir}")


BASE_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/assets/tests'
OUT_DIR  = '/Volumes/JC/projects/Apps/foldz/marketing/f3_carousel/burned_slides_v8'

post2 = os.path.join(BASE_DIR, 'post2', 'foldz_2026-08-20_post2_variantA.jpg')
post3 = os.path.join(BASE_DIR, 'post3', 'foldz_2026-08-20_post3_variantA.jpg')

for p in [post2, post3]:
    print(f"  {p}: {'OK' if os.path.exists(p) else 'MISSING'}")

burn_post(post2, OUT_DIR, POST2_SLIDES, 'post2')
burn_post(post3, OUT_DIR, POST3_SLIDES, 'post3')
