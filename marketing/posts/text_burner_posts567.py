#!/usr/bin/env python3
"""
Foldz Posts 5-7 — ALL slides, same darkened background per post.
One background photo + different slide text per frame.
Style: Avenir font, 55% darkening, center-aligned — matching pinned posts.
"""

from PIL import Image, ImageDraw, ImageFont
import os
import numpy as np

BASE_DIR = '/Volumes/JC/projects/Apps/foldz/marketing/posts'
OUTPUT_DIR = f'{BASE_DIR}/slides_v2'

PHOTO_POST5 = f'{BASE_DIR}/post5_why_is_it_easier_to_spend_40_bg.jpg'
PHOTO_POST6 = f'{BASE_DIR}/post6_the_40_class_bg.jpg'
PHOTO_POST7 = f'{BASE_DIR}/post7_i_budgeted_for_this_bg.jpg'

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


def burn_slide(base_photo_path, headline_lines, body_lines, output_path, align='center'):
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
    return output_path


# ── POST 5: Why Is It Easier to Spend $40 on Him? ─────────────────────────────
# 10 slides on bedroom flat-lay (mum's tote + son's green t-shirt)
POST5_SLIDES = [
    # Slide 1 — hook
    {"headline": ["I can spend $40 on", "something for my son."], "body": ["But $40 on something", "for myself?", "Suddenly I need a really good reason."]},
    # Slide 2 — the asymmetry
    {"headline": ['Something for him:', '"He\'ll love this."'], "body": ['Something for me:', '"Do I really need this?"']},
    # Slide 3 — even with money saved
    {"headline": ["The strange thing is..."], "body": ["I can literally have money set aside for myself", "and I still do it."]},
    # Slide 4 — the internal negotiation
    {"headline": ["Maybe I should save it.", "Maybe he\'ll need something."], "body": ["Maybe there's something more practical", "we could use the money for."]},
    # Slide 5 — the pattern
    {"headline": ["I started noticing", "how differently I treated", "the two kinds of spending."], "body": ["Money I'd planned for my son:", "money I could spend.", "Money I'd planned for myself:", "money I should probably save."]},
    # Slide 6 — it doesn't make sense
    {"headline": ["Which doesn't really make sense."], "body": ["If I've already worked out what we need...", "why does spending money I've set aside", "feel like I'm taking from them?"]},
    # Slide 7 — envelopes as boundary
    {"headline": ["I think this is another reason", "I've come back to envelopes."], "body": ["They make the boundary visible.", "This is what's left for groceries.", "This is what's left for my son.", "This is what's left for myself."]},
    # Slide 8 — Foldz reference
    {"headline": ["That's something I've been", "using Foldz for too."], "body": ["Not to convince myself to spend more.", "Just to see the money is there without", "mentally offering it to everybody else first."]},
    # Slide 9 — the reframe
    {"headline": ["I'm still learning this one."], "body": ["But if I've budgeted $60 for myself...", "maybe spending $40 of it", "doesn't need a defence.", "It was part of the plan too."]},
    # Slide 10 — Foldz CTA
    {"headline": ["Foldz."], "body": ["The simple envelope budgeting app", "I built for my iPhone.", "No bank connection.", "No accounts to link.", "Foldz is on the App Store."]},
]


# ── POST 6: The $40 Class ────────────────────────────────────────────────────
# 10 slides on PLAYHOOD play café (child putting on sneaker)
POST6_SLIDES = [
    # Slide 1 — discovery
    {"headline": ["I found a $40 class", "my son would probably love."], "body": ['"$40? That\'s not too bad."', "And then my brain started doing the rest."]},
    # Slide 2 — the mental list
    {"headline": ["We already paid for swimming.", "There's a birthday party.", "New shoes coming soon."], "body": ["Suddenly I'm not thinking about", "a $40 class anymore."]},
    # Slide 3 — the exhausting part
    {"headline": ["I'm trying to remember", "everything we've spent", "on him this month..."], "body": ["just to figure out whether", "this one $40 thing is okay."]},
    # Slide 4 — the real question
    {"headline": ["That's the part that tires me out."], "body": ["It's not deciding whether", "the class is worth $40.", "I can decide that."]},
    # Slide 5 — what I actually need
    {"headline": ["It's figuring out how much", "we can comfortably spend"], "body": ["without accidentally taking money", "from something else we've planned for."]},
    # Slide 6 — one number
    {"headline": ["I don't need to think about", "the whole budget."], "body": ["I need one number:", "what's left for kids stuff?"]},
    # Slide 7 — making the decision
    {"headline": ["If there's $80 left..."], "body": ["I can decide:", "do I want to use $40 of it here?", "Maybe yes. Maybe no."]},
    # Slide 8 — the other answer
    {"headline": ["And if there's $12 left?"], "body": ["Probably not this time.", "I don't need to keep wondering.", "I know what we have left."]},
    # Slide 9 — Foldz moment
    {"headline": ["This is one of the moments", "I built Foldz for."], "body": ["I open the envelope on my phone,", "see what's left,", "and then I decide."]},
    # Slide 10 — Foldz CTA
    {"headline": ["Foldz."], "body": ["Set an amount, log what you spend,", "see what's left.", "No bank connection.", "No accounts to link.", "Foldz is on the App Store."]},
]


# ── POST 7: I Budgeted for This ───────────────────────────────────────────────
# 11 slides on Montessori boy (sorting wooden pegs, Japandi room)
POST7_SLIDES = [
    # Slide 1 — the guilt
    {"headline": ["Does anyone else budget for something...", "then still feel guilty", "when they actually buy it?"], "body": ["Because apparently I do."]},
    # Slide 2 — even with money set aside
    {"headline": ["I can literally have money", "set aside for something..."], "body": ["look at the thing I planned to spend it on...", "and my brain still goes:", '"Do we really need this?"']},
    # Slide 3 — especially for him
    {"headline": ["I notice it especially", "when it's something nice for my son."], "body": ["Not something he needs.", "Just something I'd really like him to have."]},
    # Slide 4 — the old view of budgets
    {"headline": ["I used to think a budget", "was mainly there to tell me:"], "body": ['"That\'s enough."', "You've spent enough.", "There's not enough left.", "Don't buy it."]},
    # Slide 5 — the better answer
    {"headline": ["But I'm starting to appreciate", "the other answer much more."], "body": ['"There\'s money for this."', "Not unlimited money.", "Not extra money.", "Money I planned to spend on this."]},
    # Slide 6 — what makes it feel different
    {"headline": ["And somehow that feels different."], "body": ["I'm not taking from groceries.", "I'm not forgetting a bill.", "I'm not pretending the purchase doesn't count."]},
    # Slide 7 — it was there for this
    {"headline": ["I budgeted for it."], "body": ["That's what the money was there for.", "And apparently I sometimes need", "the budget to remind me of that."]},
    # Slide 8 — the reframe
    {"headline": ["I'm still learning", "that I don't have to feel bad"], "body": ["about spending money I literally set aside to spend.", "A budget doesn't always have to tell me no."]},
    # Slide 9 — the relief
    {"headline": ['"${0} left."'], "body": ["That number isn't a warning.", "It's a relief.", "There's room for this."]},
    # Slide 10 — two uses of the number
    {"headline": ["That's one of my favourite things", "about envelope budgeting."], "body": ["Sometimes I look at what's left", "to know when to stop.", "Sometimes to know I don't have to."]},
    # Slide 11 — Foldz CTA
    {"headline": ["Foldz."], "body": ["The simple envelope budgeting app", "I built for my iPhone.", "No bank connection.", "No accounts to link.", "Foldz is on the App Store."]},
]


def run():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    print(f"Output: {OUTPUT_DIR}\n")

    count = 0

    print("=== Post 5: Why Is It Easier to Spend $40 on Him? (10 slides) ===")
    for i, slide in enumerate(POST5_SLIDES, 1):
        out = f"{OUTPUT_DIR}/post5_slide{i:02d}.png"
        burn_slide(PHOTO_POST5, slide["headline"], slide["body"], out)
        print(f"  [{i:02d}] {out}")
        count += 1

    print(f"\n=== Post 6: The $40 Class (10 slides) ===")
    for i, slide in enumerate(POST6_SLIDES, 1):
        out = f"{OUTPUT_DIR}/post6_slide{i:02d}.png"
        burn_slide(PHOTO_POST6, slide["headline"], slide["body"], out)
        print(f"  [{i:02d}] {out}")
        count += 1

    print(f"\n=== Post 7: I Budgeted for This (11 slides) ===")
    for i, slide in enumerate(POST7_SLIDES, 1):
        out = f"{OUTPUT_DIR}/post7_slide{i:02d}.png"
        burn_slide(PHOTO_POST7, slide["headline"], slide["body"], out)
        print(f"  [{i:02d}] {out}")
        count += 1

    print(f"\nDone. {count} slides → {OUTPUT_DIR}")


if __name__ == '__main__':
    run()
