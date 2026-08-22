#!/usr/bin/env python3
"""
Foldz Carousel Text Burner v7 — Reference-Matched Style
========================================================
Style: BLACK text on WHITE opaque box (matches atthechias reference)
- White fill box behind text (opaque, no transparency)
- Black text (#1A1A1A), Helvetica Neue
- Locked 18pt font across ALL slides (same size, same width text area)
- Box width: 60% of image width (matches reference ~60-65%)
- Box position: right-aligned to right edge, vertically centered
- Padding inside box: 14px all sides
"""

from PIL import Image, ImageDraw, ImageFont
import textwrap
import os

FONT_PATH = '/System/Library/Fonts/HelveticaNeue.ttc'
LOCKED_FONT_SIZE = 18
BOX_WIDTH_PCT = 0.60      # 60% of image width (matches reference)
BOX_PADDING = 14           # px padding inside box
TEXT_COLOR = (26, 26, 26)  # near-black (#1A1A1A)
BOX_COLOR  = (255, 255, 255)  # white

POST2_SLIDES = [
    {"num": 1, "text": "TJ has one blue cup he always asks for before bed.\nTiny chip on the rim.\nIf I hand him the red one, he gives it straight back."},
    {"num": 2, "text": "I never have to remember that.\nI just know."},
    {"num": 3, "text": "This afternoon I couldn't remember how much we'd set aside for groceries.\nI'd checked it that morning.\nBy lunchtime it had disappeared."},
    {"num": 4, "text": "That night he wanted the same book again.\nThe one about the bear.\nFourth time.\nI didn't even need to look at the pages."},
    {"num": 5, "text": "Halfway through reading...\nI suddenly remembered the grocery number."},
    {"num": 6, "text": "Not because I'd tried harder.\nBecause I'd finally stopped trying."},
    {"num": 7, "text": "It made me wonder...\nMaybe my brain isn't forgetting.\nMaybe it already decided what mattered more."},
    {"num": 8, "text": "The grocery number never disappeared.\nIt just didn't belong in my head anymore.\nFoldz could remember that one instead."},
    {"num": 9, "text": "I'd rather my head stay full of blue cups...\nthan grocery totals.\nI think that's exactly how it should be."},
]

POST3_SLIDES = [
    {"num": 1, "text": "Every night after TJ goes to bed, I tell myself the same thing.\n\"I'll just finish a few things first.\""},
    {"num": 2, "text": "Wash the bottles.\nPack tomorrow's daycare bag.\nFold the tiny pajamas.\nFind the missing sock.\nReply to the teacher.\nUpdate the budget."},
    {"num": 3, "text": "Five of those things happen.\nOne quietly waits until tomorrow."},
    {"num": 4, "text": "Tomorrow has its own bottles.\nIts own pajamas.\nIts own missing sock.\nIts own teacher message."},
    {"num": 5, "text": "I used to think I just needed to be more disciplined.\nBut I kept noticing something.\nThe budget was always competing with people.\nAnd people kept winning."},
    {"num": 6, "text": "I never postponed updating the budget because it was difficult.\nI postponed it because every night there was someone I loved more than the budget."},
    {"num": 7, "text": "That's when I realised \"I'll do it later\" wasn't a plan.\nIt was the exact moment tomorrow's homework began."},
    {"num": 8, "text": "So Foldz asks something different.\nTen seconds while I'm already spending.\nNot thirty minutes after everyone has finally gone to bed."},
    {"num": 9, "text": "The best budgeting habit I ever built...\nwas the one that stopped asking me to choose between my family...\nand keeping the budget alive."},
]

# ── HELPERS ───────────────────────────────────────────────────────────────────

def load_font(size):
    try:
        return ImageFont.truetype(FONT_PATH, size)
    except:
        return ImageFont.load_default()

def wrap_text(draw, text, font, max_width):
    """Split on \\n, wrap each paragraph, return flat list of non-trailing lines."""
    paragraphs = text.split('\n')
    lines = []
    for para in paragraphs:
        if not para.strip():
            lines.append("")
        else:
            bbox = draw.textbbox((0, 0), para.strip(), font=font)
            raw_w = bbox[2] - bbox[0]
            if raw_w <= max_width:
                lines.append(para.strip())
            else:
                char_w = raw_w / max(1, len(para.strip()))
                cols = max(3, int(max_width / char_w * 0.88))
                wrapped = textwrap.wrap(para.strip(), width=cols)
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

# ── MAIN ─────────────────────────────────────────────────────────────────────

def process_slide(base_path, out_path, text,
                  box_width_pct=BOX_WIDTH_PCT,
                  font_size=LOCKED_FONT_SIZE):
    img = Image.open(base_path).convert('RGBA')
    W, H = img.size

    draw = ImageDraw.Draw(img)
    font = load_font(font_size)

    # Max text width inside box (accounting for padding)
    inner_w = int(W * box_width_pct) - 2 * BOX_PADDING

    lines = wrap_text(draw, text, font, inner_w)
    block_w, block_h = measure_block(draw, lines, font)

    # Box dimensions
    box_w = block_w + 2 * BOX_PADDING
    box_h = block_h + 2 * BOX_PADDING

    # Box position: right side, vertically centered
    box_x = W - box_w
    box_y = int(H * 0.38) - box_h // 2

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
        bbox = text_draw.textbbox((0, 0), ln, font=font)
        lh = bbox[3] - bbox[1]
        text_draw.text(
            (box_x + BOX_PADDING, y),
            ln,
            font=font,
            fill=TEXT_COLOR
        )
        y += lh + 4  # line spacing

    # Convert to RGB for JPEG
    final = Image.new('RGB', img.size, (0, 0, 0))
    final.paste(img, mask=img.split()[3])
    final.save(out_path, 'JPEG', quality=92)
    return box_w, box_h, box_x, box_y


def burn_post(base_path, output_dir, slides, label):
    os.makedirs(output_dir, exist_ok=True)
    print(f"\n{'='*60}")
    print(f"{label} — {os.path.basename(base_path)}")

    for slide in slides:
        num  = slide["num"]
        text = slide["text"]
        out  = os.path.join(output_dir, f"{label}_slide{num:02d}.jpg")

        bw, bh, bx, by = process_slide(base_path, out, text)
        print(f"  Slide {num:2d}: box={bw}x{bh} at ({bx},{by}) → {os.path.basename(out)}")

    print(f"Done — {len(slides)} slides → {output_dir}")


BASE_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/assets/tests'
OUT_DIR  = '/Volumes/JC/projects/Apps/foldz/marketing/f3_carousel/burned_slides_v7'

post2 = os.path.join(BASE_DIR, 'post2', 'foldz_2026-08-20_post2_variantA.jpg')
post3 = os.path.join(BASE_DIR, 'post3', 'foldz_2026-08-20_post3_variantA.jpg')

for p in [post2, post3]:
    print(f"  {p}: {'OK' if os.path.exists(p) else 'MISSING'}")

burn_post(post2, OUT_DIR, POST2_SLIDES, 'post2')
burn_post(post3, OUT_DIR, POST3_SLIDES, 'post3')
