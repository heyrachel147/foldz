# F8 Carousel — ComfyUI Prompts v7 (Mom-Toddler Dynamic)

**Date:** 2026-07-31
**Author:** Rachel
**Goal:** Regenerate all 5 F8 base photos with MORE mom-toddler dynamic visible (per J's directive: "Create also new images for the contact sheet that shows more of the toddler and mom dynamic so as to appeal to our target audience")
**Model:** Juggernaut XL v9 (MPS, M4 Mac mini)
**Output dir:** `/Users/rachel/ComfyUI/output/f8_v7/{01_hook,02_party_circuit,03_school_randoms,04_kid_activities,05_sick_day}/`
**Variants per slide:** 8
**Total generations:** 40

---

## Why v7 exists

Vision-QA of v5 contact sheet (2026-07-30):
- S1 HOOK: 0/5 human presence — pure still-life
- S2 PARTY CIRCUIT: 1/5 — kid-coded props only
- S3 SCHOOL RANDOMS: 1/5 — kid drawing in background, no human in frame
- S4 KID ACTIVITIES: 3/5 — toddler visible alone
- S5 SICK-DAY FUND: 3/5 — toddler visible alone
- **Overall mom-toddler dynamic: 1.5/5. Mom is never visible in any frame.**

J's directive (verbatim, thread 1531866775493542119):
> "Create also new images for the contact sheet that shows more of the toddler and mom dynamic so as to appeal to our target audience."

The fix: bake the mom into every slide via the Kimi A4 hands-only identity pattern (wrist + sweater cuff + hand + hair tie on wrist, NEVER faces). Add the toddler via the kid-cue pattern (back of head + small hand + waist-down silhouette, NEVER faces). At least 2 of the 5 slides should show BOTH mom AND toddler in the same frame.

## Hands-only identity rule (Kimi A4)

**For mom:**
- Wrist with cream/sage sweater cuff
- Hand: short unpolished or chipped nails
- Hair tie (the elastic kind) on wrist
- NEVER show face, head, or torso above shoulders

**For toddler:**
- Back of head (curly hair, light brown, soft out-of-focus)
- Small hand reaching or holding something
- Waist-down silhouette if standing, OR seated with only the back of head + shoulder visible
- NEVER show face

**Why:** Per Kimi A4: "Face via SDXL is where realism breaks; hands + props is reproducible at 8.5/10 forever, and it keeps the 'real mom shot this in 30 minutes' illusion intact." SDXL face renders = uncanny valley 80% of the time. Hands + kid-cue = reliable.

## Universal constant (prepend to every prompt)

```
photorealistic lifestyle photograph, 9pm kitchen counter at home,
warm tungsten lighting, evening, cream and sage green color palette,
shot on iPhone 15 Pro, natural grain, warm amber highlights, muted
earth tones, soft natural shadows, NO text, NO letters, NO words, NO
watermark, NO logos, NO readable currency, NO readable phone screens,
NO faces visible (NO human faces anywhere in frame), NO people facing
camera
```

## Universal negative (append to every prompt)

```
NEVER render a human face. NEVER render a toddler face. NEVER render
a frontal view of any person. ONLY show: mom's hands/wrists with
sweater cuff + hair tie on wrist, toddler back-of-head + small hand +
waist-down silhouette. If you cannot avoid rendering a face, render
it heavily blurred, in soft background focus, and at the EDGE of the
frame only. Better to have NO face than a poorly rendered face.
```

---

## Slide-by-slide prompts

### S1 — HOOK (rent. groceries. savings. every budget template has those.)

**Story beat:** the standard list is fine, but the house runs on OTHER envelopes.

**Sign props for v7 (more mom presence):**
- Mom's hands (left + right) at the bottom of frame, resting on the counter next to a stack of kraft envelopes. Cream sweater cuffs visible, hair tie on one wrist.
- A toddler's small hand reaches INTO the frame from the side, touching the top envelope.
- Sage mug at one edge. Half-drunk coffee (per Kimi A4 — reheated twice).

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a warm kitchen counter
at 9pm, evening. In the LOWER HALF of the frame, a woman's HANDS are
visible (cream knit sweater cuffs, short unpolished nails, a hair
tie on one wrist, NO face visible, hands cropped at forearms). Her
hands are resting on the counter next to a STACK of FOUR kraft manila
envelopes (each handwritten-labeled, slightly crumpled). From the
RIGHT EDGE of the frame, a small toddler's hand reaches in
(wrinkled knuckles, small fist, holding a single crayon) and
touches the TOP envelope of the stack. A sage-green ceramic mug
sits at the upper-left edge of the frame, coffee visibly
half-drunk (one sip left). A toddler's sock (faded colorful pattern)
lies at the LOWER-LEFT corner, partially under the envelopes. Warm
tungsten pendant lamp light from above-left. The mood is "the
envelopes are not abstract — they're right here, and a toddler
keeps trying to grab them."

[Universal negative]
```

**Fallback if toddler hand fails:**
1. Remove the toddler hand, keep only mom's hands + the sock at frame edge (suggests toddler presence without rendering the hand)
2. Just mom's hands alone on the envelopes (mom-presence only, no toddler in this slide)

**Why this works for v7:** Both mom AND toddler are now in the frame on the very first slide — establishes the dynamic immediately rather than waiting until S4-S5.

---

### S2 — PARTY CIRCUIT (other people's kids' birthdays)

**Story beat:** $25 a gift, twice a month, every month. Nobody warns you.

**Sign props for v7:**
- Mom's hands wrap a small birthday present in kraft paper on the counter. Twine bow being tied.
- A toddler sits on a step stool at frame edge (waist-down silhouette, only the legs + back of head visible, small hand reaching up toward the gift).
- Wrapped gift with a kid-scrawled "HAPPY BIRTHDAY" card on top (the v6 prompt detail).
- Crumpled Target receipt beside.
- Sage mug at frame edge.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a warm kitchen counter
at 9pm, evening. In the CENTER of the frame, a woman's HANDS are
visible wrapping a small birthday gift in kraft brown paper
(sweater cuffs: cream knit, short nails, hair tie on one wrist).
The hands are TYING A TWINE BOW on top of the gift. A HANDWRITTEN
kid-scrawled birthday card ("HAPPY BIRTHDAY" in crayon, imperfect
lettering) sits on top of the wrapped gift. From the LEFT EDGE of
the frame, a toddler sits on a wooden step stool — visible only
as a WAIST-DOWN silhouette (small legs in pajama pants with a faded
pattern, ONE small hand reaching UP toward the gift as if wanting
to grab it, the BACK of the toddler's head with light curly hair
visible above the frame edge but NOT the face). A CRUMPLED Target
receipt is on the counter beside the gift. A kraft envelope labeled
"party circuit" (lowercase cursive) is partially visible behind
the gift. A sage-green ceramic mug at the lower-right edge. Warm
tungsten pendant lamp light. The mood is "wrapping the gift while
a toddler wants to unwrap it."

[Universal negative]
```

**Fallback chain if toddler fails:**
1. Remove the toddler, show only mom's hands tying the bow (mom-only this slide, kid-coded props do the work)
2. Substitute toddler with a small dog sitting at frame edge (back of head, similar gesture, easier AI render)

---

### S3 — SCHOOL RANDOMS (book fair, field trip money, class gift, picture day)

**Story beat:** never more than $20, never only once.

**Sign props for v7:**
- Side-by-side: mom's hand on the left holds a permission slip with a parent's signature visible. On the right, the toddler's small hand holds a crayon, drawing on a piece of paper (a child's drawing of a stick figure).
- Stack of school paperwork between them: book fair flyer, permission slip, class gift card (per v6 fix).
- Loose bills ($1, $5) scattered on the counter being sorted.
- Sage mug at edge.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a warm kitchen counter
at 9pm, evening. TWO HANDS are visible from OPPOSITE SIDES of the
frame at counter level:
- LEFT HAND (woman's hand, cream sweater cuff, short unpolished
  nails, hair tie on wrist) holds a small stack of school paperwork
  — a permission slip with a parent's signature visible at the
  bottom (body text blurred), a book fair flyer with kid drawings on
  it, a class gift card.
- RIGHT HAND (small toddler hand, soft skin, slightly pudgy
  fingers, holding a single crayon, NO face) is reaching toward a
  piece of white paper on the counter where a CHILD'S DRAWING is
  visible (a stick figure + wobbly house + scribbled sky in crayon).

Between the two hands on the counter: loose dollar bills (five $1
bills, two $5 bills) scattered like they're being sorted into an
envelope. A kraft manila envelope labeled "school" is partially
visible at the upper-right corner. A sage-green ceramic mug at the
upper-left edge. Warm tungsten pendant lamp light from above. The
mood is "she's sorting the school paperwork while he draws on the
counter — same 9pm, same counter."

[Universal negative]
```

**Fallback chain if toddler hand fails:**
1. Show only mom's hand holding the paperwork (mom-only this slide)
2. Substitute the toddler hand with a small wooden toy car being held instead (kid-coded object, not a hand)

---

### S4 — KID ACTIVITIES (the $40 tumbling class lost to library tuesday)

**Story beat:** when the envelope runs out, we don't add more. The messy drawing COUNTS.

**Sign props for v7:**
- Center: a child's crayon drawing on white paper (stick figure, wobbly house, scribbled sky) — the drawing is the hero.
- BELOW the drawing on the counter: the toddler's small hand + crayon, mid-stroke (waist-down only, drawing into the frame).
- TO THE LEFT: mom's hand rests on a kraft envelope labeled "kid activities" with $0 visible — the gesture of "this envelope is empty and that's okay."
- The tumble-class receipt is IN THE TRASH at frame edge — visible but discarded.
- Sage mug, library book return slip visible.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a warm kitchen counter
at 9pm, evening, candle-lit (single warm candle glow). In the
CENTER of the frame, a piece of white paper on the counter shows a
CHILD'S CRAYON DRAWING in progress (a wobbly stick figure, a
scribbled sky, a wobbly house — the kind a 3-year-old makes). Below
the paper, a toddler's SMALL HAND holds a single crayon, mid-stroke,
adding color to the drawing (soft out-of-focus, NOT the face, only
the hand and wrist visible). To the LEFT of the drawing, a woman's
HAND rests on a kraft manila envelope labeled "kid activities"
(lowercase cursive, $0 visible at the top corner — the envelope is
empty) — the gesture of "this envelope is empty and that's the
point." A receipt is CRUMPLED IN A SMALL TRASH BIN at the lower-
right frame edge (the $40 tumbling class, discarded). A library
book return slip (small white slip with a stamped date) sits at
the upper-right edge. A sage-green ceramic mug at the upper-left.
The mood is "the messy drawing counts more than the $40 class."

[Universal negative]
```

**Fallback chain if toddler hand + drawing fails:**
1. Show only the child's drawing + mom's hand on the envelope (no toddler hand in frame, but the drawing IS the toddler)
2. If drawing renders weird: substitute with a stack of library books + the envelope labeled "kid activities" (no drawing, still reads)

---

### S5 — SICK-DAY FUND (the week we all got flu)

**Story beat:** the week my toddler got flu and i got it next and my partner got it next. $380 in five days. Not an emergency. A line item.

**Sign props for v7:**
- Center: mom's hand rests on the toddler's back (waist-up silhouette, child wrapped in a blanket, sitting on mom's lap or held close) — the comfort gesture. Mom's forearm and sweater cuff visible. Toddler back of head (curly hair) tucked against mom's chest, NOT the face.
- To the side on the counter: thermometer (kid kind), children's ibuprofen bottle, the EMPTY kraft envelope labeled "sick-day" ($0, just the sad empty envelope).
- Crumpled receipt showing $380.
- Single sage mug, half-drunk.

**Prompt:**
```
[Universal constant]

Vertical 9:16 photorealistic photograph of a warm kitchen counter
at 9pm, evening, DIM warm light (single lamp only). In the
CENTER-LEFT of the frame, a woman's FOREARM and HAND are visible
(wearing a cream sweater cuff, short nails, hair tie on wrist, NO
face visible) — her hand rests gently on the BACK of a small
toddler (the toddler is wrapped in a cream blanket, only the BACK
OF THE HEAD visible with light curly hair tucked against the
woman's chest, the toddler's small hand visible clutching the
blanket edge, NO face). The comfort gesture: she's holding the
sick kid. To the RIGHT of them on the counter: a children's
thermometer (no readable brand) with a 38.7° reading visible, a
bottle of children's ibuprofen (no readable brand), a kraft manila
envelope labeled "sick-day" lying OPEN and EMPTY (no bills inside,
just an empty sad envelope, $0 written at the corner), and a
CRUMPLED receipt showing $380 of expenses (the numbers illegible,
just the pattern of a long receipt). A single tissue. A half-drunk
sage-green ceramic mug at the upper-right edge. The mood is "she
held him through the week the envelope emptied."

[Universal negative]
```

**Fallback chain if mom-holding-toddler fails:**
1. Show only mom's hand resting on the counter next to the empty envelope + thermometer (no toddler in frame, mom-alone)
2. Substitute the toddler with a small stuffed animal held against mom's chest (the comfort gesture without the AI face risk)

---

## Per-slide fallback matrix (consolidated)

| Slide | Primary composition | Fallback 1 | Fallback 2 |
|---|---|---|---|
| S1 HOOK | mom's hands + toddler hand + envelopes | mom's hands + sock (no toddler hand) | mom's hands alone on envelopes |
| S2 PARTY | mom's hands tying bow + toddler waist-down | mom's hands tying bow only (no toddler) | mom's hands + small dog at edge |
| S3 SCHOOL | mom's hand (paperwork) + toddler hand (drawing) | mom's hand holding paperwork only | mom's hand + toy car instead of toddler hand |
| S4 KID ACT | toddler hand drawing + mom's hand on envelope | drawing + mom's hand on envelope | library books + envelope (no hands) |
| S5 SICK | mom's hand on toddler's back + envelope | mom's hand on counter + envelope | stuffed animal against mom's chest |

## Generation workflow

For each slide:
1. POST workflow to ComfyUI API (`http://127.0.0.1:8188/prompt`) with the prompt + Juggernaut XL v9
2. Generate 8 variants per slide (different seed each time, same prompt)
3. Save outputs to `/Users/rachel/ComfyUI/output/f8_v7/{NN_slide}/v{NN}_00001_.png`
4. Wait for completion (~30s/variant on M4 = 4 min/slide = 20 min for 5 slides)

## Vision QA rubric (per slide, after generation)

Rate 1-10 on each axis:
- **Mom presence visible** (wrist/cuff/hand) — must be ≥7
- **Toddler presence visible** (back of head/hand/waist-down) — must be ≥6
- **Sign prop present** (the slide-specific prop) — must be ≥7
- **No face fails** (no rendered faces, no uncanny valley) — must be ≥8 (HARD REJECT if <6)
- **Realism** (looks like iPhone shot, not stock photo) — must be ≥7
- **Lighting consistency** (warm tungsten, no studio look) — must be ≥7

Ship threshold: average ≥7.5/10 AND ≥7 on mom presence AND ≥6 on toddler presence AND ≥8 on no-face-fails. Reject anything with face fails <6.

If 8 variants fail, regenerate with the fallback prompt for that slide.

## Post-generation: assembly

After picking the best variant per slide:
1. Cover-fit to 1080×1920 via PIL (re-use `build_f8_v5_slides.py` logic)
2. Overlay the v6 milkhealth-format text pills per slide spec
3. Add chrome (counter + handle)
4. Build new contact sheet with v7 picks (5x1 row)
5. Build OLD-vs-NEW comparison contact sheet (v6 still-life on top, v7 mom-toddler on bottom)

## Deliverable

- `06_contact_sheet/contact_sheet_v7_mom_toddler.jpg` — new contact sheet
- `06_contact_sheet/contact_sheet_v7_OLDvsNEW.jpg` — comparison (v6 vs v7)
- `04_assembled_slides/slide_0{1-5}.png` — overwritten with v7 picks
- `01_base_photos/comfyui_prompts_v7_mom_toddler_dynamic.md` — this file
- Posted to F8 thread (1531866775493542119) with all assets attached