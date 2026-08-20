#!/usr/bin/env python3
"""Build v3 PIL typography cards for Arm B (s01-s08), Arm A s09 CTA, Arm C s09 CTA.

Per 10_chatgpt_prompts_v3.md:
- Arm B: oversized serif numerals (5/4/3/2/1) on left, category icon right
- Arm B s01: PIL with hook text (5 envelopes + hook beat)
- Arm B s08 / Arm A s09 / Arm C s09: CTA cards with "comment ENVELOPE"

Output: pil_body_v3/foldz_<arm>_s<NN>_<slug>.png
"""
import os
from PIL import Image, ImageDraw, ImageFont


def load_font(size, bold=True, italic=False):
    candidates = [
        "/System/Library/Fonts/Avenir.ttc",
        "/System/Library/Fonts/Supplemental/Avenir.ttc",
        "/Library/Fonts/Avenir.ttc",
        "/System/Library/Fonts/Supplemental/Optima.ttc",  # serif feel
        "/System/Library/Fonts/Supplemental/Georgia.ttf",
        "/System/Library/Fonts/Times.ttc",
    ]
    for p in candidates:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def word_wrap(draw, text, font, max_w):
    words = text.split()
    if not words:
        return [""]
    wrapped = []
    cur = ""
    for w in words:
        test = (cur + " " + w).strip()
        bbox = draw.textbbox((0, 0), test, font=font)
        if bbox[2] - bbox[0] <= max_w:
            cur = test
        else:
            if cur:
                wrapped.append(cur)
            cur = w
    if cur:
        wrapped.append(cur)
    return wrapped


# Brand palette (per brand bible)
BG_CREAM = (250, 247, 240)
INK = (35, 30, 25)
SAGE = (130, 155, 130)
MUTED = (130, 115, 95)
ACCENT_PEACH = (210, 140, 110)  # for numerals
WARM_CREAM = (245, 240, 230)

W, H = 1080, 1350  # 4:5 portrait


def make_card_a_cta(out_path, cta_text, page_num=None):
    """Arm A s09 CTA card — comment ENVELOPE."""
    canvas = Image.new("RGB", (W, H), BG_CREAM)
    draw = ImageDraw.Draw(canvas)
    f_huge = load_font(120, bold=True)
    f_med = load_font(60, bold=True)
    f_sub = load_font(36)
    f_tiny = load_font(28)

    # Big "comment" header
    draw.text((W/2 - draw.textbbox((0,0), "comment", font=f_huge)[2]//2, 350),
              "comment", font=f_huge, fill=INK)
    # ALL CAPS keyword
    kw = "ENVELOPE"
    kw_bbox = draw.textbbox((0,0), kw, font=f_huge)
    draw.text((W/2 - (kw_bbox[2]-kw_bbox[0])//2, 480), kw, font=f_huge, fill=ACCENT_PEACH)
    # subtitle
    sub1 = "i send my 7-envelope starter list."
    sub1_bbox = draw.textbbox((0,0), sub1, font=f_med)
    draw.text((W/2 - (sub1_bbox[2]-sub1_bbox[0])//2, 650), sub1, font=f_med, fill=INK)
    sub2 = "no bank sync. no subscription. just envelopes."
    sub2_bbox = draw.textbbox((0,0), sub2, font=f_sub)
    draw.text((W/2 - (sub2_bbox[2]-sub2_bbox[0])//2, 740), sub2, font=f_sub, fill=MUTED)
    # Footer hashtag
    draw.text((W/2 - 200, 1180), "#envelopebudgeting", font=f_tiny, fill=SAGE)

    canvas.save(out_path, "PNG")
    print(f"  saved {out_path} ({os.path.getsize(out_path)//1024} KB)")


def make_card_c_cta(out_path):
    """Arm C s09 CTA card."""
    canvas = Image.new("RGB", (W, H), BG_CREAM)
    draw = ImageDraw.Draw(canvas)
    f_huge = load_font(120, bold=True)
    f_med = load_font(60, bold=True)
    f_sub = load_font(36)
    f_tiny = load_font(28)

    draw.text((W/2 - draw.textbbox((0,0), "comment", font=f_huge)[2]//2, 350),
              "comment", font=f_huge, fill=INK)
    kw = "ENVELOPE"
    kw_bbox = draw.textbbox((0,0), kw, font=f_huge)
    draw.text((W/2 - (kw_bbox[2]-kw_bbox[0])//2, 480), kw, font=f_huge, fill=ACCENT_PEACH)
    sub1 = "i send the link + free starter template."
    sub1_bbox = draw.textbbox((0,0), sub1, font=f_med)
    draw.text((W/2 - (sub1_bbox[2]-sub1_bbox[0])//2, 650), sub1, font=f_med, fill=INK)
    sub2 = "no bank sync. no account. just five steps."
    sub2_bbox = draw.textbbox((0,0), sub2, font=f_sub)
    draw.text((W/2 - (sub2_bbox[2]-sub2_bbox[0])//2, 740), sub2, font=f_sub, fill=MUTED)
    draw.text((W/2 - 200, 1180), "#envelopebudgeting", font=f_tiny, fill=SAGE)

    canvas.save(out_path, "PNG")
    print(f"  saved {out_path} ({os.path.getsize(out_path)//1024} KB)")


def make_card_b(numeral, envelope_label, amount, beat_text, out_path):
    """Arm B PIL typography card with oversized serif numeral + envelope label + amount + beat."""
    canvas = Image.new("RGB", (W, H), BG_CREAM)
    draw = ImageDraw.Draw(canvas)
    f_numeral = load_font(620, bold=True)  # HUGE serif numeral
    f_label = load_font(56, bold=True)
    f_amount = load_font(48, bold=True)
    f_beat = load_font(28)

    # Center the numeral on the left third
    n_bbox = draw.textbbox((0,0), str(numeral), font=f_numeral)
    n_w = n_bbox[2]-n_bbox[0]
    n_h = n_bbox[3]-n_bbox[1]
    draw.text(((W//3) - n_w//2, (H//2) - n_h//2 - 50), str(numeral), font=f_numeral, fill=ACCENT_PEACH)

    # Right side: envelope label + amount + beat
    label_lines = word_wrap(draw, envelope_label, f_label, W//2)
    y = 280
    for l in label_lines:
        draw.text((W//2 + 50, y), l, font=f_label, fill=INK)
        y += 70

    # Amount
    draw.text((W//2 + 50, y + 30), amount, font=f_amount, fill=SAGE)
    y += 110

    # Beat
    beat_lines = word_wrap(draw, beat_text, f_beat, W//2 - 50)
    for l in beat_lines:
        draw.text((W//2 + 50, y), l, font=f_beat, fill=MUTED)
        y += 38

    # Small "ENVELOPE n/5" tag at top
    draw.text((60, 60), f"envelope {numeral}/5", font=f_beat, fill=SAGE)

    canvas.save(out_path, "PNG")
    print(f"  saved {out_path} ({os.path.getsize(out_path)//1024} KB)")


def make_card_b_hook(hook_text, out_path):
    """Arm B s01 hook PIL card — template-gap wound."""
    canvas = Image.new("RGB", (W, H), BG_CREAM)
    draw = ImageDraw.Draw(canvas)
    f_huge = load_font(86, bold=True)
    f_med = load_font(54, bold=True)

    # Header label
    draw.text((60, 100), "the template gap", font=f_med, fill=SAGE)
    # Hook (long)
    lines = word_wrap(draw, hook_text, f_huge, W - 120)
    y = 250
    for l in lines:
        draw.text((60, y), l, font=f_huge, fill=INK)
        y += 110
    # "5 envelopes" callout
    callout = "5 envelopes no template includes."
    draw.text((60, 950), callout, font=f_med, fill=ACCENT_PEACH)

    canvas.save(out_path, "PNG")
    print(f"  saved {out_path} ({os.path.getsize(out_path)//1024} KB)")


def make_card_b_cta(out_path):
    """Arm B s08 CTA card."""
    canvas = Image.new("RGB", (W, H), BG_CREAM)
    draw = ImageDraw.Draw(canvas)
    f_huge = load_font(120, bold=True)
    f_med = load_font(60, bold=True)
    f_sub = load_font(36)
    f_tiny = load_font(28)

    draw.text((W/2 - draw.textbbox((0,0), "comment", font=f_huge)[2]//2, 350),
              "comment", font=f_huge, fill=INK)
    kw = "ENVELOPE"
    kw_bbox = draw.textbbox((0,0), kw, font=f_huge)
    draw.text((W/2 - (kw_bbox[2]-kw_bbox[0])//2, 480), kw, font=f_huge, fill=ACCENT_PEACH)
    sub1 = "i send my 5-envelope starter list."
    sub1_bbox = draw.textbbox((0,0), sub1, font=f_med)
    draw.text((W/2 - (sub1_bbox[2]-sub1_bbox[0])//2, 650), sub1, font=f_med, fill=INK)
    sub2 = "the 5 that actually run this house."
    sub2_bbox = draw.textbbox((0,0), sub2, font=f_sub)
    draw.text((W/2 - (sub2_bbox[2]-sub2_bbox[0])//2, 740), sub2, font=f_sub, fill=MUTED)
    draw.text((W/2 - 200, 1180), "#envelopebudgeting", font=f_tiny, fill=SAGE)

    canvas.save(out_path, "PNG")
    print(f"  saved {out_path} ({os.path.getsize(out_path)//1024} KB)")


def main():
    out_dir = "/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/pil_body_v3"
    os.makedirs(out_dir, exist_ok=True)
    print(f"Building PIL v3 cards in {out_dir}\n")

    # Arm B s01 — hook
    make_card_b_hook(
        "nobody's budget template has a line for the week everyone gets the flu, and that gap cost me $380 in five days last FEBRUARY.",
        os.path.join(out_dir, "foldz_B_s01_B1_hook_v3.png")
    )

    # Arm B s02-s06 — 5 envelopes
    envelopes = [
        ("groceries", "$200 / sunday", "refilled every sunday. when it runs out it runs out — the discipline is the budget.", 1),
        ("kid activities", "$0 + $40", "library tuesdays cost $0. the $40 tumbling class he hated cost $40. both need a home.", 2),
        ("school randoms", "$20 drip", "picture day $12. class gift $8. the never-more-than-$20 drip that used to come out of groceries.", 3),
        ("party circuit", "$25 / gift", "twice a month. every month. never panic-buy a present at target at 8am on a saturday again.", 4),
        ("sick-day fund", "refilled monthly", "urgent care. medicine. last-minute sitter. it has to exist before i need it.", 5),
    ]
    for label, amount, beat, num in envelopes:
        make_card_b(num, label, amount, beat, os.path.join(out_dir, f"foldz_B_s0{num+1}_B{num+1}_{label.replace(' ','_').replace('/','_')}_v3.png"))

    # Arm B s08 CTA
    make_card_b_cta(os.path.join(out_dir, "foldz_B_s08_B8_cta_v3.png"))

    # Arm A s09 CTA
    make_card_a_cta(os.path.join(out_dir, "foldz_A_s09_A9_cta_v3.png"), "")

    # Arm C s09 CTA
    make_card_c_cta(os.path.join(out_dir, "foldz_C_s09_C9_cta_v3.png"))

    print("\nDone.")


if __name__ == "__main__":
    main()
