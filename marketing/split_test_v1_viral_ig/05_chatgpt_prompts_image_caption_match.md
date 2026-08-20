# Foldz ChatGPT Image Prompts — Image-Caption Match (v1, Arm A + B + C)

**Goal:** every slide's image must visually match the caption beat for that slide (J directive 2026-08-04: "images should also match captions").

**Format per prompt:** 4 variants per slide. ChatGPT Plus returns 4 images per request. Pick the winner via vision-QA in the contact sheet.

**Image system locked (per brand bible):**
- 4:5 portrait, 1080×1350, iPhone-documentary feel
- No studio, no ring light, no plastic, no AI-looking
- Mom-coded props (kraft envelopes, sage mug, toddler sock) but ONLY when the caption references the prop
- NO faces (per F8 v7 "no-face" rule), hands allowed when caption references hands
- Earthy palette: kraft brown, sage green, cream, soft tan, warm tungsten

**Per-arm caption summary (so the prompts match):**

- **Arm A — Process Reveal** ("how I set up my 7 envelopes in 4 minutes"): the visual story is **phone-in-hand mid-setup**, NOT paper-craft. S1 hook = phone. S2-3 = paper contrast (the old way). S4-7 = Foldz UI. S8 = CTA card.
- **Arm B — Numbered Promise** ("5 envelopes that actually run this house"): oversized serif "5/4/3/2/1" + **specific category icon per envelope** (groceries = receipt, kid-activities = crayon, school randoms = permission slip, party circuit = gift bag, sick-day fund = thermometer). NOT generic envelope icons.
- **Arm C — The Explainer** ("the envelope system, but it fits in your phone"): real Foldz UI screenshots in iPhone bezel on the right column of each explainer slide. NO need for ChatGPT generation on S3-S7 — use the simctl captures. Only S1 hook + S2 what-is-it need ChatGPT.

---

## Arm A — Process Reveal (8 slides, 8 ChatGPT prompts)

### A1 — HOOK: "how I set up my 7 envelopes in 4 minutes (the foldz way)"
**Caption beat:** founder mid-setup, phone in hand, kitchen counter, the moment of starting the system.
```
Photorealistic iPhone documentary photo, 4:5 portrait, 9pm warm tungsten kitchen counter.
A woman's hand (NO face visible, just hand + wrist with hair tie) holding an iPhone
in portrait orientation, the phone screen glowing warm. On the counter beside the phone:
a sage green ceramic mug, a kraft paper envelope with a pen, a toddler sock on the
counter edge. The phone is the hero, slightly off-center. Shallow depth of field.
Earthy palette: kraft brown, sage green, cream, soft tan. Natural iPhone grain.
Authentic lived-in kitchen, NO studio, NO ring light, NO plastic, NO people,
NO faces (hand only), NOT paper-craft aesthetic.
```

### A2 — PROBLEM: "I used to do this with paper. labels wore off. cash disappeared."
**Caption beat:** paper envelope, handwritten label, the contrast before Foldz.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
A close-up of a kraft paper envelope with mom's handwritten label in black marker
(reading "groceries"), the label slightly smudged and worn. A second envelope
sits behind it, label half-peeled-off. A few loose $20 bills tucked inside.
The envelopes are the hero. Slight overhead angle, shallow depth of field.
Earthy palette: kraft brown, black marker, cream, faded ink. Natural iPhone grain.
Authentic lived-in kitchen counter, NO studio, NO ring light, NO plastic, NO people.
```

### A3 — SHIFT: "then I tried foldz. no bank sync. no account. just envelopes."
**Caption beat:** the moment of switching, paper envelope replaced by phone.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
A kraft paper envelope (the old way) on the left, an iPhone showing the Foldz
app envelope grid on the right. The phone screen is the new way. Mom's hand
resting beside the phone (NO face). Sage green ceramic mug, a pen, a toddler
sock. The contrast is paper-on-left, phone-on-right. Shallow depth of field.
Earthy palette: kraft brown, sage green, warm screen glow, cream. Natural iPhone grain.
NO studio, NO ring light, NO plastic, NO people, NO faces (hand only).
```

### A4 — STEP 1: "name an envelope. groceries, sitter, gas, whatever you actually spend on."
**Caption beat:** the act of naming — pen on paper / pen hovering over a list.
**Use Foldz UI screenshot instead (simctl capture). Skip ChatGPT.**

### A5 — STEP 2: "set the amount. I do weekly. $200 groceries. $50 sitter. whatever."
**Caption beat:** the act of funding — numbers entered.
**Use Foldz UI screenshot instead (simctl capture). Skip ChatGPT.**

### A6 — STEP 3: "track spends. one tap. I never have to think 'wait, what was that $14 for.'"
**Caption beat:** the act of tapping — moment of logging a spend.
**Use Foldz UI screenshot instead (simctl capture). Skip ChatGPT.**

### A7 — REVEAL: "every dollar has a name. nothing leaks. nothing is misc."
**Caption beat:** the completed system — all envelopes visible, balance showing.
**Use Foldz UI screenshot instead (simctl capture). Skip ChatGPT.**

### A8 — CTA: "comment ENVELOPE. I send you my 7-envelope starter list."
**Caption beat:** call to action.
**PIL typography card. Skip ChatGPT.**

---

## Arm B — Numbered Promise (8 slides, 5 ChatGPT prompts — one per category)

### B1 — HOOK: "5 envelopes that actually run this house"
**Caption beat:** the promise of 5 specific envelopes.
**PIL typography (oversized serif "5" on cream). Skip ChatGPT.**

### B2 — ENVELOPE 1: groceries
**Caption beat:** the groceries envelope, refilled weekly, same amount, runs out then runs out.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten kitchen counter.
A kraft paper envelope labeled "GROCERIES" in mom's black marker handwriting,
sitting on a wooden counter. A grocery receipt sticking out the top of the
envelope, a few $20 bills, a half-eaten apple, a canvas tote bag folded behind.
The envelope is the hero. Slight overhead angle, shallow depth of field.
Earthy palette: kraft brown, black marker, cream, soft red (apple), warm tan. Natural grain.
Authentic lived-in kitchen, NO studio, NO ring light, NO plastic, NO people.
```

### B3 — ENVELOPE 2: kid-activities
**Caption beat:** classes, library days, the $40 tumbling class he hated.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
A kraft paper envelope labeled "KID ACTIVITIES" in mom's black marker handwriting.
A crumpled receipt for a kids' tumbling class ($40) next to a library card
and a kids' paperback book. The envelope is the hero. Slight overhead angle.
Earthy palette: kraft brown, black marker, cream, soft red (book cover), warm tan.
Authentic lived-in kitchen counter, NO studio, NO ring light, NO plastic, NO people.
```

### B4 — ENVELOPE 3: school randoms
**Caption beat:** book fair, picture day, the class gift drip drip.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
A kraft paper envelope labeled "SCHOOL" in mom's black marker handwriting.
A school book fair flyer (folded), a permission slip for a field trip,
a couple of $5 and $10 bills loose. The envelope is the hero.
Slight overhead angle, shallow depth of field.
Earthy palette: kraft brown, black marker, cream, school-paper white, warm tan.
Authentic lived-in kitchen counter, NO studio, NO ring light, NO plastic, NO people.
```

### B5 — ENVELOPE 4: party circuit
**Caption beat:** $25 a gift, twice a month, every month, never panic-buy at target at 8am.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
A kraft paper envelope labeled "BIRTHDAYS" in mom's black marker handwriting.
A small wrapped gift with twine and a kid-scrawled birthday card tucked in front.
The envelope is the hero. Slight overhead angle, shallow depth of field.
Earthy palette: kraft brown, black marker, cream, soft gift-wrap kraft, warm tan.
Authentic lived-in kitchen counter, NO studio, NO ring light, NO plastic, NO people.
```

### B6 — ENVELOPE 5: sick-day fund
**Caption beat:** urgent care, sitter, the week everyone gets flu, $380 in five days.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
A kraft paper envelope labeled "SICK DAY" in mom's black marker handwriting.
A digital thermometer resting on top of the envelope, a small pale blue toddler sock,
a few loose $20 bills. The envelope is the hero. Slight overhead angle.
Earthy palette: kraft brown, black marker, cream, soft medical-blue, warm tan.
Authentic lived-in kitchen counter, NO studio, NO ring light, NO plastic, NO people.
```

### B7 — PIVOT: "foldz — no bank sync. no subscription. every dollar has a name."
**PIL brand mark. Skip ChatGPT.**

### B8 — CTA: "comment ENVELOPE for my full 5-envelope starter"
**PIL typography. Skip ChatGPT.**

---

## Arm C — The Explainer (8 slides, 2 ChatGPT prompts — hook + what-is-it only)

### C1 — HOOK: "the envelope system. but it fits in your phone."
**Caption beat:** the system on a phone — paper concept meets digital tool.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten kitchen counter.
A single kraft paper envelope on the left, an iPhone on the right showing the
Foldz envelope grid. Mom's hand resting between them (NO face). The contrast is
envelope-on-left, phone-on-right. Sage green ceramic mug, a pen.
Earthy palette: kraft brown, sage green, warm screen glow, cream. Natural iPhone grain.
NO studio, NO ring light, NO plastic, NO people, NO faces (hand only).
```

### C2 — WHAT: "cash has friction. swiping doesn't. the envelope system puts the friction back."
**Caption beat:** the physicality of cash, a single bill folded between fingers.
```
Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.
Extreme close-up of a hand holding a single folded $20 bill between thumb and
forefinger (NO face, just the hand and bill). The bill is the hero. Soft warm light
falling on the bill. Shallow depth of field, dark warm background.
Earthy palette: green bill, warm skin tones, dark warm background. Natural iPhone grain.
NO studio, NO ring light, NO plastic, NO people, NO faces (hand only).
```

### C3 — STEP 1: "name an envelope. any name."
**Use Foldz UI screenshot. Skip ChatGPT.**

### C4 — STEP 2: "fund it. weekly. monthly."
**Use Foldz UI screenshot. Skip ChatGPT.**

### C5 — STEP 3: "spend from it. one tap when money leaves."
**Use Foldz UI screenshot. Skip ChatGPT.**

### C6 — STEP 4: "stop when it's empty. no overdraft. no shame."
**Use Foldz UI screenshot. Skip ChatGPT.**

### C7 — STEP 5: "refill. adjust. the system learns your real life."
**Use Foldz UI screenshot. Skip ChatGPT.**

### C8 — CTA: "foldz, no bank sync. try it."
**PIL typography. Skip ChatGPT.**

---

## Summary — total ChatGPT prompts needed: 15

| Arm | Prompts | Total |
|---|---|---|
| A | A1, A2, A3 (S4-S7 use Foldz UI, S8 is PIL) | 3 |
| B | B2, B3, B4, B5, B6 (B1, B7, B8 are PIL) | 5 |
| C | C1, C2 (C3-C7 use Foldz UI, C8 is PIL) | 2 |
| | | **15 total** |

Each prompt asks for 4 variants. 15 × 4 = 60 images total.
All within ChatGPT Plus's standard image quota. $0 spend.

## Workflow when you paste into ChatGPT Plus

1. Open chatgpt.com (use your Plus account)
2. For each prompt above, paste into a fresh chat
3. Ask: "Generate 4 image variants from this prompt"
4. Save the 4 images to your downloads
5. Upload the 4 variants back to this Discord thread
6. Repeat for all 15 prompts
7. I vision-QA the 4 variants per prompt, pick the winner per slide, build the contact sheet

## Why this beats the v1 image plan

The OLD image plan reused the F3 v7 visual world (kraft envelope flat-lay, sage mug, warm counter) on every slide regardless of caption. That's why Arm A's hero was a paper-craft flat-lay even though the caption was a phone-in-hand moment. **Mismatched.**

The NEW image plan ties every slide to its specific caption beat. The kraft envelope is on the slide where the caption talks about paper envelopes. The Foldz UI is on the slide where the caption talks about the Foldz step. The thermometer is on the sick-day fund slide. **Matched.**

This is exactly your directive: "the images should also match captions."

---

**Files saved:**
- This prompt bundle: `/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/05_chatgpt_prompts_image_caption_match.md`
- Captions v1 (for reference): `/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/04_captions_v1.md`
