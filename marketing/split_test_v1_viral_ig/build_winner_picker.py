#!/usr/bin/env python3
"""Build a winner-picker page for v3 ComfyUI output.

For each v3 slide, show all 8 variants in a 2x4 grid with file labels.
J's eyes pick the winner per slide (highest photo-photorealism + best caption-beat match).

Output: contact_sheets/winner_picker_v3.png
"""
import os
from PIL import Image, ImageDraw, ImageFont


def load_font(size, bold=False):
    for p in [
        "/System/Library/Fonts/Avenir.ttc",
        "/System/Library/Fonts/Supplemental/Avenir.ttc",
        "/Library/Fonts/Avenir.ttc",
        "/System/Library/Fonts/Helvetica.ttc",
    ]:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def main():
    out_dir = '/Users/rachel/ComfyUI/output/'
    slides = [
        ('A_s06', 'A6 sick-day fund', "$380 in 5 days envelope"),
        ('A_s07', 'A7 what was that', "$14 mystery envelope"),
        ('A_s08', 'A8 reveal all 7', "phone + 7 envelopes row"),
        ('B_s01', 'B1 hook template gap', "template X'd out, $380 in margin"),
        ('B_s07', 'B7 pivot phone in hand', "Foldz app on screen"),
        ('C_s01', 'C1 hook drawer vs phone', "split: envelope + iPhone"),
        ('C_s02', 'C2 cash friction $20', "$20 sharp / card blurred"),
    ]

    # 2 rows of 4 thumbs per slide
    # Each thumb: 380x475 (4:5 ratio)
    THUMB_W, THUMB_H = 380, 475
    COLS, ROWS_PER_SLIDE = 4, 2
    # 7 slides stacked vertically, with header between each
    HEADER_H = 110
    SLIDE_BLOCK_H = HEADER_H + ROWS_PER_SLIDE * (THUMB_H + 30) + 40

    W = 100 + COLS * (THUMB_W + 30)
    H = 200 + len(slides) * (SLIDE_BLOCK_H + 30)

    BG = (250, 247, 240)
    INK = (35, 30, 25)
    SAGE = (130, 155, 130)
    MUTED = (130, 115, 95)

    canvas = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(canvas)
    f_huge = load_font(72, bold=True)
    f_med = load_font(42, bold=True)
    f_sub = load_font(28)
    f_label = load_font(20, bold=True)

    # Top header
    draw.text((50, 60), "V3 COMFYUI WINNER PICKER", font=f_huge, fill=INK)
    draw.text((50, 145), "7 slides × 8 variants = 56 images. Pick 1 winner per slide.",
              font=f_sub, fill=MUTED)
    draw.text((50, 180), "Look for: photorealism, beat match, composition, no artifacts.",
              font=f_sub, fill=SAGE)

    y = 240
    for slide_key, slide_title, beat_desc in slides:
        # Slide header
        draw.rectangle([50, y, W-50, y+HEADER_H-20], outline=SAGE, width=2)
        draw.text((70, y+10), slide_title, font=f_med, fill=INK)
        draw.text((70, y+65), f"caption beat: {beat_desc}", font=f_label, fill=MUTED)
        # Variant count badge
        draw.text((W-200, y+30), "8 variants →", font=f_label, fill=SAGE)

        # 2x4 grid of thumbs
        for v in range(8):
            row = v // 4
            col = v % 4
            x = 50 + col * (THUMB_W + 30)
            ty = y + HEADER_H + row * (THUMB_H + 25)
            pat = f'foldz_{slide_key}_'
            files = sorted([f for f in os.listdir(out_dir) if f.startswith(pat) and '_v3_' in f])
            if v < len(files):
                img_path = os.path.join(out_dir, files[v])
                try:
                    img = Image.open(img_path).convert("RGB")
                    img.thumbnail((THUMB_W, THUMB_H), Image.LANCZOS)
                    ix = x + (THUMB_W - img.width) // 2
                    iy = ty + (THUMB_H - img.height) // 2
                    canvas.paste(img, (ix, iy))
                    # Border
                    draw.rectangle([x, ty, x+THUMB_W, ty+THUMB_H], outline=MUTED, width=1)
                    # Variant label
                    label = f'v{v+1:02d} {os.path.getsize(img_path)//1024}KB'
                    draw.text((x+8, ty+THUMB_H-30), label, font=f_label, fill=SAGE)
                except Exception as e:
                    draw.text((x+10, ty+50), f'ERR: {e}', font=f_label, fill=(200,50,50))
        y += SLIDE_BLOCK_H + 30

    out_path = '/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/contact_sheets/winner_picker_v3.png'
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    canvas.save(out_path, "PNG")
    print(f"Saved {out_path} ({os.path.getsize(out_path)//1024} KB)")
    print(f"Dimensions: {W}x{H}")


if __name__ == "__main__":
    main()
