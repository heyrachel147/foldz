# F3 Carousel — ChatGPT Image Prompts v6 (All 3 Options)

**Date:** 2026-07-30
**Author:** Rachel
**Goal:** Photorealistic base photos for F3 v6 (3 options, A/B/C). Each option reuses S1/S2/S3/S4/S5 and swaps S6/S7/S8 (or adds S9 for Option A).

---

## How to run

1. Open ChatGPT Plus in 6 browser tabs (or use the API if you have a key)
2. Paste each prompt below into a separate tab
3. Generate 4 variants per prompt
4. Save the best one per slide to `/Volumes/JC/projects/Apps/foldz/marketing/f3_carousel/01_base_photos/chatgpt_base/option_X/slide_0X.png` (1080×1920)
5. If the sign-prop (sippy cup, sock, code editor, hand-covering-screen, bank card, etc.) doesn't show up in the best variant, regenerate with the prop-name emphasized
6. If after 2 regenerations the prop still fails, see the **fallback** section per slide
7. Tell Rachel when done — she handles assembly + text overlays

## Which option to ship

J picks A, B, or C. Each has its own folder structure. Until then, run **all three** in parallel — J will pick the winner from the contact sheets.

```
01_base_photos/chatgpt_base/
├── option_a/   (9 slides)
├── option_b/   (8 slides)
└── option_c/   (8 slides)
```

## Universal negative constraints (append to any prompt)

```
NO text, NO letters, NO words, NO watermark, NO logos, NO people
facing the camera, NO readable currency, NO readable phone screens,
NO AI-generated looking faces, NO plastic-looking textures, NO
studio lighting. Photo should look like a real iPhone shot at
home, not like a stock photo.
```

## Universal constant (prepend to every slide)

```
photorealistic lifestyle photograph, 9pm kitchen counter at home,
warm tungsten lighting, evening, cream and sage green color palette,
shot on 35mm film, natural film grain, warm amber highlights, muted
earth tones, soft natural shadows, no people facing camera, no text,
no words, no letters
```

## Slides 1–5 — SHARED across all 3 options (re-use v5 prompts)

The v5 prompts for S1–S5 were good per vision QA. Keep them. The prompts are in `/Volumes/JC/projects/Apps/foldz/marketing/f3_carousel/01_base_photos/chatgpt_prompts_v5.md`.

Quick reference:

| Slide | v5 role | Sign props | Where to find prompt |
|---|---|---|---|
| S1 | HOOK | sippy cup at frame edge + sage mug + kraft envelope stack | v5 file, "S1 — HOOK" section |
| S2 | THE BREAK | toddler sock + kid's drawing on fridge + scattered envelopes | v5 file, "S2 — THE BREAK" section |
| S3 | THE TRACKING OVERLOAD ⭐ v6 NEW | breastfeeding tracking app on phone + scattered envelopes + baby bottle + burp cloth + faded onesie | See "S3 TRACKING OVERLOAD" below |
| S4 | THE TURN | single envelope + sage mug + spiral notebook | v5 file, "S4 — THE TURN" section |
| S5 | THE BUILD | MacBook + blurred code editor + sticky notes + coffee + envelope | v5 file, "S5 — THE BUILD" section |

### S3 — TRACKING OVERLOAD (v6 NEW — same across A/B/C)

**Sign props:** breastfeeding tracking app visible on phone (showing feed times, oz, hours since last diaper — pattern of "obsessive new-mom tracking"), scattered kraft envelopes (NOT stacked — scattered, like the v5 S3 clutter), baby bottle (half-full or empty), burp cloth (folded), faded-pattern onesie, sage mug at edge.

**Story beat:** "i was already tracking feeds. wet diapers. milk amounts. the envelopes had to share space with all of it."

**Why this matters:** the new S3 makes the cognitive-overload beat SPECIFIC. The phone is showing a real breastfeeding-tracking app screen — the kind of obsessive data a sleep-deprived new mom inputs. The kraft envelopes scattered around it are the visual punchline: the budget system is just one more thing competing for her attention. Both systems are failing because her brain is at capacity.

**AI risk:** breastfeeding-tracking app screen will render as gibberish text. Mitigation: prompt for "BLURRED feed-tracking screen, only the visual pattern of a tracking app is visible — times, oz, hours-since-last." The blur helps.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a CHAOTIC warm kitchen
counter at 9pm, evening. A modern iPhone lies flat on the counter
in the center, screen displaying a BREASTFEEDING / BABY TRACKING
APP — INTENTIONALLY BLURRED so no specific text is readable, only
the visual pattern of "this is a feed-tracking app" with numbers
and times arranged in a list. The phone is surrounded by FOUR
scattered kraft manila envelopes (NOT stacked — scattered). A baby
bottle (with a faded pattern) sits on the counter. A folded burp
cloth (cream-colored) is next to the bottle. A small faded-pattern
baby onesie lies near the envelopes. A sage-green ceramic mug sits
at the edge of the frame. The mood is "i was already tracking too
many things and the envelopes had to fight for space." Warm tungsten
lighting. No text, no letters, no words, no logos, no readable
phone screen content, no faces visible. 1080x1920 vertical.
```

**Fallback chain if breastfeeding tracking app fails:**
1. Swap "breastfeeding tracking app" → "baby tracking app showing feed times in a list view"
2. If app renders with fake text that's TOO readable: regenerate with "INTENTIONALLY BLURRED so no specific text is readable"
3. Last resort: skip the app screen, show the phone face-down with a baby bottle on top of it (gesture: the tracking is paused, she's done for the night)

---

## Option A — Kitchen-Counter Handoff (9 slides)

### A-S6 — THE FEATURE (re-do v5)

**Sign props:** iPhone lying flat on counter, screen TURNED DOWN (facing the counter, not the camera). Mama's wrist + part of sage sleeve visible. Envelope tucked under the phone.

**Story beat:** "no bank sync. no account. no cloud. just me, my phone, and my envelopes."

**Why this matters:** the phone faces AWAY — that's the visual privacy claim. The screen is dark and FACING DOWN. The viewer cannot see what's on the phone. The envelope tucked under the phone is a visual gesture: "this is the system, hidden under the device."

**AI risk:** AI may render the phone screen-up (default). Mitigation: explicit "screen FACING the counter, dark and BLACK, no UI visible." If it still fails, regenerate with "phone is FLIPPED OVER, back facing camera, rose-gold back visible."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a warm kitchen counter
at 9pm, evening. A modern iPhone is lying flat on the counter in
the CENTER of the frame. The phone is FLIPPED OVER — the SCREEN is
facing DOWN toward the counter surface, and the ROSE-GOLD BACK of
the phone is visible to the camera. NO screen content is visible
(no UI, no app icons, no logos, nothing readable). The phone is
surrounded by three or four kraft manila envelopes — some tucked
UNDER the phone as if the phone was set down on them. A sage-green
ceramic mug sits at the edge of the frame. A mama's wrist (in a
sage-green sweater cuff) is visible at the bottom-right corner of
the frame, as if she just set the phone down. The mood is "isolated
by design — nothing leaves this phone." Warm tungsten lighting. No
text, no letters, no words, no logos, no phone screen content, no
faces visible. 1080x1920 vertical.
```

**Fallback:** swap "flipped over" → "phone face-down on the counter, screen against the wood." If wrist fails: remove the wrist, show only the envelopes surrounding the phone.

---

### A-S7 — THE MOM ACTION ⭐ NEW

**Sign props:** over-the-shoulder from behind. Out-of-focus toddler (back of head, soft curls, 1-2yo silhouette) reaching toward the counter. Mom's hand on the phone, thumb over the screen — the gesture of "I'm hiding it from someone in the room."

**Story beat:** "when my toddler runs in, i close the app. one tap. the envelope doesn't say 'groceries' out loud. it just goes quiet."

**Why this matters:** the privacy promise shown AS ACTION — when a real-life interruption happens (the toddler), the app responds instantly. The envelope doesn't shout its name. This is the most mom-coded privacy gesture in the carousel.

**AI risk:** HIGH. Over-the-shoulder toddler compositions are a known AI failure. The face of the toddler may render wrong; the hand-on-phone gesture may merge. Mitigation: explicit kid-cue pattern from Kimi §A5 — back of head + small hand + waist-down silhouette. NEVER render faces.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic over-the-shoulder photograph taken
from BEHIND a woman sitting at a warm kitchen counter at 9pm,
evening. We see the back of her head (brown hair pulled up in a
messy bun or low ponytail, NO FACE VISIBLE). She is wearing a
cream-colored knit sweater. In the foreground, ONE HAND rests on
a modern iPhone lying flat on the counter — the THUMB covers part
of the phone screen, as if hiding it. In the SOFT FOCUS background,
a small toddler (1-2 years old, only the BACK of the head and
small hand visible, waist-down silhouette) is reaching toward the
counter as if to grab something. The toddler is recognizable as a
CHILD, NOT A BABY, but NO face is rendered. On the counter near
the phone: a kraft manila envelope, a sage-green ceramic mug, and
a folded burp cloth. The mood is "she hides the phone when the
toddler runs in." Warm tungsten lighting. No text, no letters, no
words, no logos, no phone screen content, no faces visible, no
people facing camera. 1080x1920 vertical.
```

**Fallback chain if toddler renders badly:**
1. Substitute "the dog ran in" — back of a golden retriever's head at counter height, mom's hand moving to cover the phone. Same gesture, simpler AI render.
2. Remove the toddler entirely — show only mom's hand covering the phone, with the gesture implied by the composition alone.
3. Last resort: split the S7 mom action across S6 (phone face-down with hand resting on it).

---

### A-S8 — THE WHY (kept from v5 with image refinement)

**Sign props:** iPhone held against chest, mom's palm visible across the screen, cream sweater cuff, intimate close-up.

**Story beat:** "because i don't want people to know my financials. and neither do you. foldz is the budgeting app nobody else can see."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic close-up photograph of a hand holding
an iPhone close to the body (chest level, the gesture of holding
something private). The phone is held VERTICAL, screen DARK and
BLACK. A palm is visible ACROSS the screen, fully covering any UI
(the PIN-pad privacy gesture). The hand is clean, nails natural,
no jewelry. A soft cream-colored sweater cuff is visible behind
the phone (the body). The background is intentionally soft and
out of focus. The mood is "this is the only place your money
lives." Warm tungsten lighting. No text, no letters, no words, no
logos, no phone screen content, no faces visible. 1080x1920
vertical.
```

**Fallback:** if hand-fails-to-cover-screen: phone held close to body but in soft focus, the gesture implied by composition.

---

### A-S9 — THE HANDOFF ⭐ NEW

**Sign props:** overhead counter, two hands — one sliding a sealed envelope across, another reaching in to take it. Toddler sippy cup at frame bottom. Two sleeves, two hands, one envelope between them.

**Story beat:** "💌 comment ENVELOPE. i'll dm you the link. first 200 moms."

**Why this matters:** the closer EARNED its CTA. We've watched a handoff happen — the DM IS the envelope passing. Two hands meeting across the kitchen counter is the visual proof of the social contract: I'm handing you the thing.

**AI risk:** AI often fails on two-hands-meeting compositions. The hands may merge, the fingers may be weird. Mitigation: explicit "two SEPARATE hands from OPPOSITE sides of the frame, ONE envelope between them, NO hands touching each other."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic overhead photograph of a warm wooden
counter at 9pm, evening. Two SEPARATE hands are visible from
OPPOSITE sides of the frame: ONE hand (left side, wearing a sage-
green sweater cuff) is SLIDING a sealed kraft manila envelope
across the wooden counter toward the OTHER hand (right side,
wearing a cream sweater cuff) which is REACHING IN to take it.
The envelope is BETWEEN the two hands, halfway across the counter,
NO hands are touching each other, NO fingers are interlocked. A
toddler's sippy cup with a straw is at the BOTTOM of the frame,
partially visible (half-cut). A sage-green ceramic mug sits at
the top-right edge of the frame. The mood is "here's the thing."
Warm tungsten lighting. No text, no letters, no words, no logos,
no faces visible, only hands from above, no readable currency.
1080x1920 vertical.
```

**Fallback:** if two-hands-meeting fails: one hand reaching toward a sealed envelope on the counter (one sleeve visible only). Less ceremonial but still readable.

---

## Option B — Closing Time (8 slides)

### B-S6 — WHAT I DROPPED ⭐ NEW

**Sign props:** top-down flat-lay. CLOSED kraft envelope sitting on top of a STACK of CLOSED kraft envelopes (3-4 envelopes, sealed, flaps tucked in). Sage mug at edge. Phone face-down beside the stack (rose-gold back). Small toddler sock tucked under one envelope.

**Story beat:** "i dropped the budget meetings. the partner login. the 'let's review this saturday.' i do my envelopes alone now."

**Why this matters:** privacy as ACTION — the closed envelopes + face-down phone = nothing is open to the room. The toddler sock is the kid-coded prop.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic top-down (overhead) flat-lay
photograph of a warm wooden counter at 9pm, evening. THREE OR FOUR
CLOSED kraft manila envelopes are stacked neatly in the center of
the frame, each with the flap tucked into itself like stationery
storage (NOT open, NOT scattered — CLOSED). A modern iPhone lies
face-down BESIDE the stack, rose-gold back visible, screen against
the wood (NO screen content visible). A small toddler sock (with
a faded colorful pattern) is tucked under one of the envelopes,
as if the laundry didn't make it upstairs. A sage-green ceramic
mug sits at the top-right edge of the frame. The mood is "nothing
is open to the room." Warm tungsten lighting. No text, no letters,
no words, no logos, no phone screen content, no faces visible, no
hands visible. 1080x1920 vertical.
```

**Fallback chain if toddler sock fails:**
1. Skip the sock, use a small wooden toy car partially visible.
2. Skip the sock, use a single alphabet magnet at frame edge (kid-coded but more abstract).

---

### B-S7 — THE WHY + SOLO 9PM MOMENT

**Sign props:** over-the-shoulder from behind. Mom sitting on a kitchen stool (only torso + lap visible, no face). Phone in one hand, other hand resting on a kraft envelope in her lap. Cream sweater. Toddler's sock visible at bottom-left.

**Story beat:** "because i don't want people to know my financials. and neither do you. foldz is the budgeting app nobody else can see."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic over-the-shoulder photograph taken
from BEHIND a woman sitting on a kitchen stool at 9pm, evening.
We see her from behind: only her TORSO and LAP are visible, NO
FACE. She is wearing a cream-colored knit sweater. In her LAP is
a kraft manila envelope, with one hand resting gently on it. In
her OTHER hand she holds a modern iPhone with a SUBTLE dark UI
glow visible on the screen (the phone is on, but the user is the
only one who can read it — the screen content is BLURRED). The
phone screen has a faint green-tinted glow (a Foldz UI composited
in post at ~30% opacity). A toddler's sock (with a faded pattern)
is visible at the bottom-left corner of the frame. A cat is
optional in the soft-focus background. The mood is "this is a
quiet hour I made mine." Warm tungsten lighting. No text, no
letters, no words, no logos, no faces visible, no people facing
camera. 1080x1920 vertical.
```

**Fallback:** if face-cropped-lap shot fails: tight crop showing only the lap, the envelope, the phone, and the hand holding the phone. NEVER render the face.

---

### B-S8 — THE CTA + THE OPEN

**Sign props:** close-up, two hands at counter level, holding a kraft envelope UP toward the camera as if offering it across the kitchen. Toddler sippy cup at counter level behind the envelope.

**Story beat:** "💌 comment ENVELOPE. i'll dm you the link. first 200 moms."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic close-up photograph at counter
height, 9pm, evening. TWO HANDS (one on each side of the frame,
both wearing sweater cuffs — one sage green, one cream) are
holding a sealed kraft manila envelope UP toward the camera as if
offering it across the kitchen. The envelope is in the CENTER of
the frame, between the two hands. A toddler's sippy cup with a
straw is at counter level in the SOFT FOCUS background, behind
the envelope. The mood is "here's the envelope." Warm tungsten
lighting. No text, no letters, no words, no logos, no faces
visible (only hands from below, arms cropped at elbows), no
readable currency. 1080x1920 vertical.
```

**Fallback:** if two-hands-offer fails: one hand holding the envelope toward camera (one sleeve visible). Less ceremonial, simpler AI.

---

## Option C — The Phone Stays in the Kitchen (8 slides)

### C-S6 — THE DIFFERENTIATION ⭐ NEW

**Sign props:** side-view at counter-height. Mom standing (only torso + hands visible, no face). Phone in one hand, OTHER hand holding a kraft envelope. A bank card lies FACE-DOWN on the counter next to the iPhone (back of card visible, NO numbers, NO readable text).

**Story beat:** "syncing to my bank felt like showing my receipts to a stranger. so i stopped."

**Why this matters:** the bank card face-down is the universal visual for "I'm not connecting this to anything." Card back is matte plastic surface, no readable details.

**AI risk:** AI may render readable card numbers (a privacy fail). Mitigation: explicit "BACK of card only, no numbers visible."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic side-view photograph at counter
height, 9pm, evening. A woman stands at a kitchen counter, only
her TORSO and HANDS are visible (NO FACE, NO HEAD). She wears a
cream-colored knit sweater. In one hand she holds a modern iPhone
(screen DARK and BLACK, no UI visible). In her OTHER hand she
holds a sealed kraft manila envelope. ON THE COUNTER next to the
iPhone, a bank card lies FACE-DOWN — only the BACK of the card is
visible, NO numbers, NO readable text, just a matte plastic
surface (rose-gold or grey). The card is clearly NOT in use. The
mood is "I stopped syncing to my bank." Warm tungsten lighting.
No text, no letters, no words, no logos, no card numbers, no
phone screen content, no faces visible. 1080x1920 vertical.
```

**Fallback chain if bank card fails:**
1. Regenerate with explicit "BACK of card only, matte plastic surface, NO numbers visible."
2. If card renders with numbers anyway, swap to "a stack of receipts on the counter, all face-down" (same gesture).
3. Last resort: remove the card, show only the phone + envelope in her hands.

---

### C-S7 — THE WHY + PRIVACY GESTURE ⭐ NEW

**Sign props:** close-up of mom's hand holding the iPhone, screen entirely covered by her OTHER palm (the PIN-pad gesture). Toddler sock at frame edge. Cream sweater cuff. Dark room with single warm lamp.

**Story beat:** "because i don't want people to know my financials. and neither do you. foldz is the budgeting app nobody else can see."

**Why this is the cleanest privacy gesture:** body language translates across languages. The palm-over-screen is universal.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic close-up photograph, 9pm, evening,
in a dimly-lit kitchen (single warm lamp light). ONE HAND holds a
modern iPhone VERTICAL close to the body. The phone screen is
DARK and BLACK. A SECOND PALM (the OTHER hand) is visible ACROSS
the screen, FULLY covering any UI (the PIN-pad privacy gesture).
The palm covers the ENTIRE screen — no UI bleed-through, no
numbers, no logos. The hand is clean, nails natural, no jewelry.
A cream-colored sweater cuff is visible at the wrist. A small
toddler sock (faded pattern) sits at the bottom-right edge of the
frame, partially visible. The mood is "this is private, this is
mine." Warm tungsten lamp light. No text, no letters, no words,
no logos, no phone screen content, no faces visible. 1080x1920
vertical.
```

**Fallback chain if hand-fails-to-cover-screen:**
1. Regenerate with explicit "palm FULLY covers screen, NO UI bleed-through."
2. If still fails: phone face-down with mom's palm resting on its back (still reads as privacy).
3. Last resort: phone face-down on counter alone, no hand.

---

### C-S8 — THE CTA + THE OFFER

**Sign props:** overhead. Single kraft envelope with HANDWRITTEN label ("groceries" or "delivery") on a clean counter. Phone face-down beside it (rose-gold back). Sippy cup at frame bottom, half-cut. Sage mug at the other edge.

**Story beat:** "💌 comment ENVELOPE. i'll dm you the link. first 200 moms."

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic overhead (top-down) photograph of a
warm wooden counter at 9pm, evening. In the CENTER of the frame,
a single kraft manila envelope lies flat with a HANDWRITTEN label
in lowercase cursive — the label reads EITHER "groceries" OR
"delivery" (only ONE WORD, handwritten in lowercase). The
handwriting is a real-person cursive, not a printed font. A modern
iPhone lies FACE-DOWN beside the envelope, rose-gold back visible,
screen against the wood (NO screen content visible). A toddler's
sippy cup with a straw is at the bottom of the frame, HALF-CUT
(only partially visible, as if a toddler is about to interrupt).
A sage-green ceramic mug sits at the top-right edge of the frame.
The mood is "here's the envelope, take it." Warm tungsten
lighting. No text, no letters, no words, no logos, no faces
visible, no hands visible, no phone screen content. 1080x1920
vertical.
```

**Fallback:** if handwritten label renders as gibberish: composite in Canva post using a real handwriting font. The envelope's presence is the signal; the label is optional.

---

## Per-slide fallback chain (consolidated)

| Slide | Primary prop | Fallback 1 | Fallback 2 |
|---|---|---|---|
| S3 (all options) | breastfeeding tracking app on phone | baby tracking app showing feed times | phone face-down with baby bottle on top |
| A-S6 | phone face-down with envelope tucked under | phone face-down, envelope beside | phone absent, just envelopes |
| A-S7 | over-the-shoulder toddler reaching | dog at counter (back of head) | no toddler, just mom's hand covering phone |
| A-S8 | hand covering phone screen | phone held close in soft focus | phone flat with hand resting on it |
| A-S9 | two-hands envelope handoff | one hand reaching to envelope | single envelope on counter |
| B-S6 | closed envelope stack + phone face-down | closed envelopes only (no phone) | single closed envelope only |
| B-S7 | over-the-shoulder lap shot | tight lap crop, no face | envelope in lap only |
| B-S8 | two-hands envelope offer | one hand holding envelope | envelope on counter with sage mug |
| C-S6 | bank card face-down + phone + envelope | receipts face-down (no card) | phone + envelope only |
| C-S7 | palm covering phone screen | phone face-down with palm on back | phone face-down alone |
| C-S8 | envelope with handwritten label | envelope only (no label) | envelope + sage mug |

**Hard rules (apply to all options):**
- S5 NEVER drops the code editor. If all three variants fail, Rachel composites a real blurred Xcode screenshot in Canva post.
- S6 and S7 (across all options) NEVER show a phone with AI-rendered UI. The screen stays dark or face-down. Rachel composites everything in post.
- A-S7 NEVER renders a face on the toddler. Use the kid-cue pattern (back of head + small hand + waist-down silhouette) only.

---

## Realism scoring rubric (for J to apply after generation)

Rate each generated image 1-10 on:
- Phone-photo aesthetic (does it look like an iPhone shot, not a stock photo?)
- Lighting consistency (warm, golden hour, natural — not studio)
- Object realism (no garbled currency, no melted objects, no weird anatomy)
- Composition match (matches the slide's described composition above)
- SIGN PROP PRESENT (the sippy cup, sock, code editor, bank card, hand-covering-screen, etc. is visible)
- Story arc alignment (matches the chaos-calm-build-privacy progression)
- Brand alignment (sage mug, kraft envelopes, warm tones)

Ship threshold: **average ≥ 7/10 across all 7 axes, AND ≥ 7/10 on sign-prop presence AND story-arc alignment.** Reject anything below 6 on object realism OR sign-prop presence.

If a slide fails twice on sign prop, apply the fallback chain. If it fails three times on sign prop, send it back to Rachel with notes — she'll either revise the prompt or use a Pexels stock photo with the right prop (always-available fallback).

---

## Important: the visual arc (composition consistency)

The composition matters as a SEQUENCE. If you view S1 → S9 (Option A) or S1 → S8 (Options B/C) in sequence, the counter should:

- Be slightly tidy at S1
- Get messier at S2 → S3 (peak chaos)
- Become clean at S4 (the breath)
- Anchor on the MacBook at S5 (the build)
- Anchor on the phone in S6/S7/S8 (the product/privacy/CTA)
- Frame the envelope + hands at the final slide (the CTA)

The KEY difference across options:
- **Option A** ends with a TWO-HAND handoff (ceremonial, "I'm handing you the thing")
- **Option B** ends with a ONE-HAND offer (deliberate, "here's the envelope")
- **Option C** ends with the envelope ALONE on the counter (contemplative, "take it if you want")

Pick the visual closer that matches the voice register you want.

---

## What to do with the output

When J drops the generated PNGs into `01_base_photos/chatgpt_base/option_a/`, `option_b/`, `option_c/`, Rachel will:

1. Run visual QA (vision_analyze each) and rank by realism per option
2. Cover-fit to 1080×1920 via the existing `build_f3_slides.py`
3. Overlay the milkhealth-format text pills per slide spec in each option's caption doc
4. Add chrome (counter + handle)
5. Composite Foldz UI on S7 phone screen (option C, if needed)
6. Composite blurred code editor on S5 laptop (if AI fails)
7. Build 3 contact sheets (one per option)
8. Ship to thread for J's final approval

J picks the winning option from the 3 contact sheets.
