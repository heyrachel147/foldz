#!/usr/bin/env python3
"""Build per-arm v3 FLOW contact sheets per J's D1 directive:
"the contact sheet for me is to see the images together with the photo caption.
this allows me to see how the entire flow would be like."

Layout per arm (4x2 or 4x3 grid depending on slide count):
- 4 cols x N rows
- Each cell: slide image (top) + sticker text (bottom)
- Header: arm name + format + slide count + tag
- Footer: short caption + CTA

For each slide, uses the first variant (v1_comfy_v01) for slides that have outputs.
For Arm C s03-s08, marks "FOLDZ UI CAPTURE NEEDED" with a placeholder.

Output:
- contact_sheets/arm_A_v3_flow.png
- contact_sheets/arm_B_v3_flow.png
- contact_sheets/arm_C_v3_flow.png
"""
import os
from PIL import Image, ImageDraw, ImageFont


def load_font(size, bold=True):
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


# v3 caption data per arm (from 09_caption_v3_synthesized.md)
ARM_A_SLIDES = [
    ("S1", "HOOK", "i set up seven envelopes in four minutes during one nap, and the seventh one is called WHAT was that.", "v3"),
    ("S2", "PROBLEM", "this is what budgeting looked like before i stopped pretending i was running a TINY accounting department out of a kitchen drawer, and honestly the drawer was winning.", "v1"),
    ("S3", "NOSTALGIA", "i loved the paper ritual, the sunday refill, the labels in my own handwriting, but the labels wore off, the cash went missing, and by wednesday miscellaneous had become a LIFESTYLE instead of a category.", "v1"),
    ("S4", "E1-E3 NON-NEGOTIABLES", "the first three envelopes were the obvious ones, groceries at $200 a week, the sitter at $50, gas at $25, because those numbers leave my account every single week whether i write them down or NOT.", "v1"),
    ("S5", "E4-E5 AMBUSHES", "then the ambushes, kid activities because the $40 tumbling class he quit after two weeks still had to be paid for, and school randoms because picture day is $12 and the class gift is $8 and they NEVER stop coming.", "v1"),
    ("S6", "E6 SICK-DAY FUND", "then the sick-day fund, which exists because last february cost us about $380 in five days, and i would rather refill it every single month than be SURPRISED like that again.", "v3"),
    ("S7", "E7 WHAT WAS THAT", "and the seventh envelope is called what was that, because i kept finding $14 charges three days later that i couldn't explain, and now they have somewhere to SIT while i remember.", "v3"),
    ("S8", "REVEAL", "four minutes, no bank sync, no account, nothing leaves the device, and the part that surprised me most is how little i think about money now that every dollar has a NAME.", "v3"),
    ("S9", "CTA", "comment ENVELOPE. i send the starter list.", "pil"),
]

ARM_B_SLIDES = [
    ("S1", "HOOK", "nobody's budget template has a line for the week everyone gets the flu, and that gap cost me $380 in five days last FEBRUARY.", "v3"),
    ("S2", "1. GROCERIES", "groceries gets refilled every sunday with the same $200, and when it runs out it runs out, because i don't borrow from next week and the DISCIPLINE is the budget.", "pil"),
    ("S3", "2. KID ACTIVITIES", "kid activities covers the library tuesdays that cost $0 and the $40 tumbling class he quit after two weeks, and keeping it taught me that quality time is not the same as EXPENSIVE time.", "pil"),
    ("S4", "3. SCHOOL RANDOMS", "school randoms is picture day, the book fair, field trip money, and the class gift, the never-more-than-$20 drip that used to come out of groceries until groceries got TIGHT.", "pil"),
    ("S5", "4. PARTY CIRCUIT", "the party circuit holds $25 a gift, twice a month, every month, which means i never panic-buy a present at target at 8am on a SATURDAY, because the gift is already there.", "pil"),
    ("S6", "5. SICK-DAY FUND", "the sick-day fund is urgent care co-pays, medicine, and a last-minute sitter, and i refill it the first week of every month even when NOTHING happened, because it has to exist before i need it.", "pil"),
    ("S7", "REVEAL", "no bank sync. no account. every dollar has a name. foldz keeps the envelopes on your phone.", "v3"),
    ("S8", "CTA", "comment ENVELOPE. i send the starter list.", "pil"),
]

ARM_C_SLIDES = [
    ("S1", "HOOK", "my budget runs on five steps my grandma would recognize, except hers lived in a kitchen drawer and mine lives on my phone without a BANK login.", "v3"),
    ("S2", "WHY FRICTION", "cash has friction and swiping doesn't, which is why handing over a $20 hurts a little and tapping a card feels like NOTHING happened, and that friction is the entire point.", "v3"),
    ("S3", "STEP 1 NAME", "step one, name an envelope, any name you actually spend on, groceries, sitter, gas, the fun one, and the free tier gives you two, which is enough to START.", "ui"),
    ("S4", "STEP 2 FUND", "step two, fund it with the number you actually spend, weekly or monthly, $200 for groceries and $50 for the sitter, because the number is not a GOAL, it is just what leaves.", "ui"),
    ("S5", "STEP 3 SPEND", "step three, one tap when money leaves, so the $46 at the supermarket comes out of groceries while the receipt is still in my hand and the $14 mystery charge stops being a MYSTERY.", "ui"),
    ("S6", "STEP 4 STOP", "step four, stop when the envelope is empty, no overdraft, no shame, no borrowing from next week, because next week is next WEEK.", "ui"),
    ("S7", "STEP 5 REFILL", "step five, refill and adjust, because the first month i had four envelopes and kept moving money between them, and by month three i had seven and barely opened the APP.", "ui"),
    ("S8", "PRIVACY REVEAL", "all five steps live on my phone with no bank sync, no account, and nothing leaves the device, because a budget should know my habits without knowing my NAME.", "ui"),
    ("S9", "CTA", "comment ENVELOPE. i send the starter list.", "pil"),
]


def find_slide_image(arm_letter, slide_num, source):
    """Find the right image path for a slide.
    source: 'v1' / 'v3' / 'pil' / 'ui'
    """
    out_dir = '/Users/rachel/ComfyUI/output/'
    pil_dir = '/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/pil_body_v3'
    if source == 'v1':
        # Look for v1 first variant
        if arm_letter == 'A':
            if slide_num == 1: pat = 'foldz_A_s01_hook_phone_v1_v01_s12345'
            elif slide_num == 2: pat = 'foldz_A_s02_problem_paper_labels_v1_v01_s12345'
            elif slide_num == 3: pat = 'foldz_A_s03_shift_paper_vs_phone_v1_v01_s12345'
            elif slide_num == 4: pat = 'foldz_A_s04_stuffing_envelope_v01'
            elif slide_num == 5: pat = 'foldz_A_s05_finished_binder_v01'
        elif arm_letter == 'B':
            if slide_num == 2: pat = 'foldz_B_s02_groceries_envelope_v1_v01_s12345'
            elif slide_num == 4: pat = 'foldz_B_s04_school_randoms_v1_v01_s12345'
        # Find the file
        for f in os.listdir(out_dir):
            if f.startswith(pat) and f.endswith('.png'):
                return os.path.join(out_dir, f)
    elif source == 'v3':
        if arm_letter == 'A':
            if slide_num == 1: pat = 'foldz_A_s01_hook_phone_v1_v01_s12345'  # reuse v1 for hook
            elif slide_num == 6: pat = 'foldz_A_s06_sick_day_fund_v3_v01_s12345'
            elif slide_num == 7: pat = 'foldz_A_s07_what_was_that_v3_v01_s12345'
            elif slide_num == 8: pat = 'foldz_A_s08_reveal_all_seven_v3_v01_s12345'
        elif arm_letter == 'B':
            if slide_num == 1: pat = 'foldz_B_s01_hook_template_gap_v3_v01_s12345'
            elif slide_num == 7: pat = 'foldz_B_s07_pivot_phone_in_hand_v3_v01_s12345'
        elif arm_letter == 'C':
            if slide_num == 1: pat = 'foldz_C_s01_hook_drawer_vs_phone_v3_v01_s12345'
            elif slide_num == 2: pat = 'foldz_C_s02_cash_friction_20_dollar_v3_v01_s12345'
        for f in os.listdir(out_dir):
            if f.startswith(pat) and f.endswith('.png'):
                return os.path.join(out_dir, f)
    elif source == 'pil':
        if arm_letter == 'A' and slide_num == 9:
            return os.path.join(pil_dir, 'foldz_A_s09_A9_cta_v3.png')
        if arm_letter == 'B' and slide_num == 1:
            return os.path.join(pil_dir, 'foldz_B_s01_B1_hook_v3.png')
        if arm_letter == 'B' and slide_num == 2:
            return os.path.join(pil_dir, 'foldz_B_s02_B2_groceries_v3.png')
        if arm_letter == 'B' and slide_num == 3:
            return os.path.join(pil_dir, 'foldz_B_s03_B3_kid_activities_v3.png')
        if arm_letter == 'B' and slide_num == 4:
            return os.path.join(pil_dir, 'foldz_B_s04_B4_school_randoms_v3.png')
        if arm_letter == 'B' and slide_num == 5:
            return os.path.join(pil_dir, 'foldz_B_s05_B5_party_circuit_v3.png')
        if arm_letter == 'B' and slide_num == 6:
            return os.path.join(pil_dir, 'foldz_B_s06_B6_sick-day_fund_v3.png')
        if arm_letter == 'B' and slide_num == 8:
            return os.path.join(pil_dir, 'foldz_B_s08_B8_cta_v3.png')
        if arm_letter == 'C' and slide_num == 9:
            return os.path.join(pil_dir, 'foldz_C_s09_C9_cta_v3.png')
    return None


def build_arm_contact_sheet(arm_letter, arm_name, arm_tag, slides, output_path):
    n = len(slides)
    # 4 cols, ceil(n/4) rows
    COLS = 4
    ROWS = (n + COLS - 1) // COLS
    IMG_W, IMG_H = 420, 525  # 4:5 ratio
    STICKER_H = 180
    LABEL_H = 30
    CELL_W = IMG_W + 20
    CELL_H = LABEL_H + IMG_H + STICKER_H + 30
    W = 100 + COLS * CELL_W + 30
    H = 400 + ROWS * CELL_H + 100

    BG = (250, 247, 240)
    INK = (35, 30, 25)
    SAGE = (130, 155, 130)
    MUTED = (130, 115, 95)
    CREAM = (245, 240, 230)
    WARN = (200, 100, 60)

    canvas = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(canvas)
    f_huge = load_font(56, bold=True)
    f_med = load_font(36, bold=True)
    f_sub = load_font(24)
    f_label = load_font(18, bold=True)
    f_sticker = load_font(20, bold=True)
    f_warn = load_font(16, bold=True)
    f_tiny = load_font(14)

    # Header
    draw.text((50, 50), arm_name, font=f_huge, fill=INK)
    draw.text((50, 120), arm_tag, font=f_sub, fill=MUTED)
    draw.text((50, 150), f"{n} slides  |  4:5 portrait  |  CTA: comment ENVELOPE", font=f_label, fill=SAGE)

    # 4xN grid
    for i, (slide_id, label, sticker, source) in enumerate(slides):
        col = i % COLS
        row = i // COLS
        x = 50 + col * CELL_W
        y = 220 + row * CELL_H

        # Slide label
        draw.text((x, y), f"{slide_id} · {label}", font=f_label, fill=SAGE)

        # Image
        iy = y + LABEL_H
        img_path = find_slide_image(arm_letter, int(slide_id[1:]), source)
        if img_path and os.path.exists(img_path):
            img = Image.open(img_path).convert("RGB")
            img.thumbnail((IMG_W, IMG_H), Image.LANCZOS)
            ix = x + (IMG_W - img.width) // 2
            canvas.paste(img, (ix, iy))
            draw.rectangle([ix - 1, iy - 1, ix + img.width + 1, iy + img.height + 1], outline=MUTED, width=1)
        else:
            # Placeholder for TBD
            draw.rectangle([x, iy, x + IMG_W, iy + IMG_H], outline=WARN, width=2)
            msg = "FOLDZ UI CAPTURE\nNEEDED" if source == 'ui' else "IMAGE TBD"
            for li, line in enumerate(msg.split('\n')):
                draw.text((x + 50, iy + 200 + li * 30), line, font=f_warn, fill=WARN)

        # Sticker text panel
        sy = iy + IMG_H + 12
        sticker_lines = word_wrap(draw, sticker, f_sticker, CELL_W - 20)
        panel_top = sy - 4
        panel_bot = sy + len(sticker_lines) * 26 + 4
        draw.rectangle([x + 4, panel_top, x + CELL_W - 4, panel_bot], fill=CREAM)
        for li, line in enumerate(sticker_lines[:6]):  # cap at 6 lines
            draw.text((x + 10, sy + li * 26), line, font=f_sticker, fill=INK)
        if len(sticker_lines) > 6:
            draw.text((x + 10, sy + 6 * 26 + 4), "...", font=f_sticker, fill=MUTED)

    # Footer
    fy = H - 90
    draw.line([(50, fy - 20), (W - 50, fy - 20)], fill=SAGE, width=2)
    draw.text((50, fy), "v3 captions  |  image variants: v1 first / v3 first / PIL v3 / Foldz UI (TBD)", font=f_label, fill=MUTED)
    draw.text((50, fy + 30), "Pick winners from winner_picker_v3.png, then I'll rebuild with the right variants.", font=f_tiny, fill=MUTED)

    canvas.save(output_path, "PNG")
    print(f"  saved {output_path} ({os.path.getsize(output_path)//1024} KB)  {W}x{H}")


def main():
    base = "/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/contact_sheets"
    os.makedirs(base, exist_ok=True)

    build_arm_contact_sheet(
        'A', 'ARM A — Process Reveal',
        '"i set up seven envelopes in four minutes during one nap" — 9 slides, founder mid-setup, 7 named envelopes revealed',
        ARM_A_SLIDES,
        f"{base}/arm_A_v3_flow.png"
    )
    build_arm_contact_sheet(
        'B', 'ARM B — 5-List Numbered',
        '"nobody\'s budget template has a line for the week everyone gets the flu" — 8 slides, oversized serif numerals + 5 envelope categories',
        ARM_B_SLIDES,
        f"{base}/arm_B_v3_flow.png"
    )
    build_arm_contact_sheet(
        'C', 'ARM C — The Explainer',
        '"my budget runs on five steps my grandma would recognize, no bank login" — 9 slides, Foldz UI in iPhone bezel',
        ARM_C_SLIDES,
        f"{base}/arm_C_v3_flow.png"
    )


if __name__ == "__main__":
    main()
