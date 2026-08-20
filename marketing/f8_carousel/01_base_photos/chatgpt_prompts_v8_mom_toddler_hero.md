# F8 Carousel — ChatGPT Image Prompts v8 (Mom-Toddler Hero)

**Date:** 2026-07-31
**Author:** Rachel
**Why v8 exists:** v7 ComfyUI run produced images that read as AI — gibberish text on sweaters, full-face renders violating the kid-cue rule, uniform soft lighting. SDXL/Juggernaut XL v9 is unreliable for hero-style mom-toddler compositions. **Pivoting to ChatGPT image gen** (DALL-E 3), which renders human faces + hands + skin + soft family scenes much better than SDXL for this brief.

**Goal:** Every slide's image MUST have a mom + toddler (or mom + baby) duo as the visual hero. Not counter props + optional hand. The duo IS the picture. The caption matches what the camera is capturing.

**Aspect:** 9:16 vertical (1080×1920) for IG carousel compatibility. Generate in ChatGPT Plus, then crop/resize to 1080×1920 in PIL post.

**Caption source:** v6 captions (`f8_captions_v6_mom_research.md`). v8 prompts deliberately visualise each caption beat so the image and text reinforce each other instead of competing.

---

## How to run (per J's standing rule — ChatGPT in parallel browser tabs)

1. Open 5 ChatGPT Plus tabs in your browser
2. Paste each prompt into its own tab
3. Generate 4 variants per slide (5 slides × 4 = 20 total — fewer than v7's 8 because ChatGPT costs are higher per image)
4. Save the best variant per slide to `/Volumes/JC/projects/Apps/foldz/marketing/f8_carousel/01_base_photos/chatgpt_base/v8/<slide>_v{NN}.png`
5. If a sign-prop (the envelope, the gift, the thermometer) doesn't show up in the best variant, regenerate with the prop-name emphasized
6. If ChatGPT adds a face you'd rather soften, ask "regenerate with face turned away" or "make them look at each other, not camera"
7. Tell Rachel when done — she handles assembly + text overlays

---

## Universal prompt components (prepend to every slide)

```
Photorealistic lifestyle photograph, 9:16 vertical aspect ratio.
[time of day: 9pm kitchen counter OR morning living room — varies per slide]
Warm lighting (soft lamp glow or golden hour window light).
Muted earth-tone palette: sage green, cream, kraft brown, soft tan.
Shot on iPhone 15 Pro, natural grain, no studio lighting, no stock-photo
polish. Natural documentary-style family moment.
AUTHENTIC mom energy: chipped nail polish, hair tie on wrist, oversized
sweater cuff on one arm. Mom looks REAL not styled. Frizzy hair ends OK.
Toddler in soft pajamas or play clothes.
Faces are allowed and encouraged — mother and child looking at each other,
or looking down at the activity. NO direct eye contact with camera. NO
matching outfits. NO coordinated colour scheme. Real-life lived-in chaos.
```

## Universal negative (append to every slide)

```
NO text, NO letters, NO words, NO watermark, NO logos, NO readable currency,
NO readable phone screens, NO AI-generated looking faces, NO plastic-looking
textures, NO studio lighting. NO people facing camera. Photo should look
like a real iPhone shot at home, NOT a stock photo.
```

---

## Slide 1 — HOOK ("rent. groceries. savings. / every budget template has those. / here are the 4 envelopes that ACTUALLY run this house.")

**Caption beat:** Mom and toddler sitting at the kitchen counter together, looking at the mom's open phone showing one of the budget envelopes. Establishing the duo + the envelope system in one frame.

**Why this works:** the camera is watching a quiet family moment, NOT a product demo. The envelope is in the mom's hand, the toddler is leaning into her.

```
[Universal prompt component]

A young mother in her early 30s sits at a warm wooden kitchen counter
at 9pm. She's wearing a cream knit sweater with the sleeves pushed
up, and her hair is in a messy low bun with a few loose strands.
She's holding her phone in one hand, screen softly glowing, while
her 18-month-old toddler sits on her lap, head resting against
her chest, also looking down at the phone. The toddler has soft
curly brown hair and is wearing a faded-pattern sleeper. On the
counter in front of them: a small stack of kraft manila envelopes,
each with a handwritten label, slightly crumpled. A sage-green
ceramic mug at the edge with one sip of tea left. Warm pendant
lamp light from above. Mother's face is in soft 3/4 view, eyes
focused on the toddler rather than the camera. Toddler's face is
in profile, half-tucked into mom.

[Universal negative]
```

**Why mom + toddler look at each other (not camera):** invites the viewer IN, doesn't break the documentary feel. This is the moment BEFORE the captions scroll past — it earns the hook.

---

## Slide 2 — PARTY CIRCUIT ("nobody warns you / about other people's kids' birthdays. / i was buying $25 gifts / twice a month / and calling it 'just this once.' / until i added it up.")

**Caption beat:** Mom is on the floor with the toddler, wrapping a birthday present together. The toddler is "helping" (sitting in the wrapping paper, getting in the way). The Target bag / crumpled receipt visible — the panic-buy evidence.

**Why this works:** the chaos of wrapping-with-toddler IS the caption. They're sitting on the living-room floor, not at a counter.

```
[Universal prompt component]

A young mom sits cross-legged on the floor of her living room at
9pm, surrounded by torn wrapping paper. She's wearing leggings
and a sage-green t-shirt. Her 2-year-old toddler is sitting IN
the torn wrapping paper, half-on her lap, reaching for the roll
of tape. She has a wrapped birthday present in her lap (kraft
paper, twine bow half-tied) and a crumpled Target receipt beside
her. Her face is half-turned toward the toddler with a soft
exasperated-but-loving expression. The toddler has a strawberry
birthday card clenched in one small fist, the other hand trying
to grab the tape. A child's drawing taped to the wall behind
them. Warm lamp light. Living room, not kitchen. The mood is
"wrapping at 9pm because we forgot again."

[Universal negative]
```

**Key changes from v7:** v7 had mom's hands on a counter with the toddler waist-down on a stool. v8 puts the duo ON THE FLOOR together — a much more relatable real-mom scene, and the toddler "helping" is the caption's whole point ("nobody warns you").

---

## Slide 3 — SCHOOL RANDOMS ("school randoms. / book fair. field trip money. / the class gift. picture day. / i never budgeted / for any of these. / i just paid.")

**Caption beat:** Mom and toddler at the kitchen counter, sorting cash into labeled envelopes. The school paperwork (book fair flyer, permission slip) is visible. Toddler is "helping" by putting bills into the wrong envelopes.

**Why this works:** the visual gag IS the caption — the toddler is the chaos agent that makes the budget not work. Mom is patient but tired.

```
[Universal prompt component]

A young mom stands at a kitchen counter at 9pm in a soft sweater,
sorting dollar bills into several kraft envelopes. Her 3-year-old
toddler is on a step stool next to her, "helping" by placing a
$1 bill into the wrong envelope with great concentration. The
toddler's tongue sticks out slightly with focus. The mom is
looking down at what the toddler is doing with an amused,
exhausted smile. On the counter: a stack of school paperwork
(book fair flyer with kid drawings visible, a permission slip
with a parent's signature at the bottom, a class gift card).
Loose dollar bills scattered — five $1 bills, two $5 bills. A
sage-green ceramic mug at the edge, half-drunk. Warm pendant
lamp light from above.

[Universal negative]
```

**Note on faces:** both faces are okay here — the toddler with the tongue-sticking-out concentration is the visual charm. Mom's amused-and-exhausted is the relatable beat. ChatGPT handles this composition MUCH better than SDXL.

---

## Slide 4 — KID ACTIVITIES ("kid activities has a limit. / when the envelope runs out, / we don't add more. / the $40 tumbling class / lost to library tuesday. / the messy drawing COUNTS.")

**Caption beat:** Mom and toddler side-by-side on the floor of the living room, drawing together. The toddler's drawing is pinned to the fridge behind them. The "kid activities" envelope is visibly empty.

**Why this works:** the visual is the whole point — they ARE doing the activity (drawing), and the messy drawing IS what the caption celebrates.

```
[Universal prompt component]

A young mom and her 3-year-old toddler sit on the living-room
floor at 9pm, drawing together on white paper with crayons.
The mom is on her stomach, propped on her elbows, drawing
something clumsy herself. The toddler is sitting up, focused
intensely on a stick-figure family drawing. The mom looks up at
the toddler's drawing with a soft proud smile. The toddler's
drawing is in soft focus on the paper — a wobbly house, stick
figures, scribbled sky, classic 3-year-old art. Behind them,
on the fridge in the kitchen, the toddler's earlier crayon
drawings are pinned up with alphabet magnets. A small kraft
envelope labeled "kid activities" sits empty on the floor
beside them, a few crayons around it. Warm lamp light. A
library book return slip on the coffee table. The mood is "this
is the activity."

[Universal negative]
```

**Key composition change:** v7 had just the toddler drawing + mom's hand on the envelope. v8 has mom drawing WITH the toddler, on the floor, with the envelope visibly empty and the fridge art visible. The caption ("the messy drawing counts") is literally what the camera shows.

---

## Slide 5 — SICK-DAY FUND ("the sick-day fund SAVED us in february. / the week my toddler got flu / and i got it next / and my partner got it next. / sitter. co-pay. missed shifts. / $380 in five days. / not an emergency. / a line item.")

**Caption beat:** Mom and sick toddler on the couch in dim warm light. The toddler is wrapped in a blanket, head on mom's chest. Mom has one hand on the toddler's back. The empty sick-day envelope and thermometer visible on the coffee table.

**Why this works:** the visual vulnerability IS the caption. They're NOT at a counter — they're on the couch, in dim light, in the tired intimacy of a sick week.

```
[Universal prompt component]

A young mom sits on her couch at 9pm in dim warm lamp light,
holding her sick 2-year-old toddler against her chest. The
toddler is wrapped in a cream blanket, head tucked under the
mom's chin, eyes half-closed. The mom has one hand on the
toddler's back, the other hand holds a half-drunk mug of tea.
Her face is in soft profile, tired but tender, eyes down at
the toddler. She's wearing an oversized cream sweater, hair
in a messy bun. On the coffee table in front of them: a
children's thermometer (38.7° readable), a bottle of children's
ibuprofen, a kraft envelope labeled "sick-day" sitting OPEN
and visibly empty, and a crumpled receipt. A box of tissues
within reach. No kitchen visible. Pure living-room sick-day
stillness. Warm dim lamp light only, no overhead lights.

[Universal negative]
```

**Critical composition shift:** v7 tried to put mom-toddler-trio at a counter (still-life). v8 puts them on the COUCH with the toddler tucked against her chest — the comfort moment the caption is about. The dim warm light (not 9pm kitchen tungsten) signals "sick week at home" not "regular evening." No product brand logos on the thermometer or ibuprofen.

---

## Per-slide backup prompts (if the primary fails)

### S1 backup (if ChatGPT refuses or fails on the duo-in-frame)
```
Close-up of a mother's hand holding her phone, screen showing
a budget envelope app (abstract UI, no readable text). The
toddler's small hand rests on top of hers. Two pairs of hands,
one phone. Sage mug at frame edge. No faces visible.
```

### S2 backup (if "wrapping at 9pm" reads as chaotic mess instead of relatable)
```
Mother and toddler on the couch, toddler holding the wrapped
gift proudly, mom's hands steadying it. Clean and intentional,
not chaotic. The Target bag receipt visible.
```

### S3 backup (if the toddler-on-step-stool composition fails)
```
Over-the-shoulder: mom's POV looking down at the counter. Mom's
hands are sorting bills into envelopes. The toddler's small
hand is reaching into frame from below, putting a bill in the
wrong envelope. No toddler face visible, only the hand. Focus
on mom's hands.
```

### S4 backup (if drawing-on-floor is too abstract)
```
Tighter shot: just the toddler's hands and mom's hands both
holding crayons, drawing on paper. The two pairs of hands
meeting on the paper. No faces, just hands + crayons + paper.
The "messy drawing counts" beat.
```

### S5 backup (if the sick-week-on-couch is too somber)
```
Less somber: mom and toddler on the couch, the toddler NOT
sick-looking (just tired from being home all week), mom's
hand resting on the toddler. The envelope is on the table,
empty. Slightly lighter mood, still warm. Less specifically
"sick" and more "the week we all got run down."
```

---

## Hard rules (apply to ALL slides)

1. **Mom + toddler is the hero of every slide.** Not the counter, not the envelope, not the props. The relationship between mom and toddler is the frame.
2. **Faces are okay in v8.** ChatGPT handles faces well. The kid-cue rule from v7 Kimi A4 (back-of-head only) was an SDXL workaround — we don't need it with ChatGPT.
3. **NO direct eye contact with camera.** Soft 3/4 views, looking at each other or at the activity. Documentary feel, not portrait.
4. **NO matching outfits, NO coordinated styling.** Mom looks real, not styled. Frizzy hair ends, chipped nail polish, oversized sweater — the lived-in chaos.
5. **The caption's specific beat is on screen.** If the caption says "the messy drawing counts," the messy drawing is in the frame. If the caption says "wrapping at 9pm because we forgot again," the wrapping-at-9pm-on-the-floor is what the camera sees.
6. **Soft lighting, warm.** Lamp light or golden hour. No studio. No ring-light. No flash.
7. **NO text, NO letters in frame.** No book titles, no receipts with readable totals, no envelopes with readable labels. If a label shows, it should be gibberish or stylised (not a real category — the privacy-by-default rule).
8. **Aspect 9:16 vertical** for IG carousel compatibility. Generate in ChatGPT Plus, save the full-resolution output, then crop to 1080×1920 in PIL post.

---

## What to do with the output

When J drops the generated PNGs into `chatgpt_base/v8/<slide>_v{NN}.png`, Rachel will:

1. Run visual QA on each variant (vision_analyze)
2. Cover-fit / crop to 1080×1920 via PIL
3. Overlay the v6 milkhealth-format text pills per slide spec
4. Assemble 5 slides, build contact sheet
5. Post to F8 thread for J's approval

Use 4 variants per slide (20 images total). Less than v7's 8 because ChatGPT costs more per image.

---

## Cost estimate

ChatGPT Plus image gen: ~$0.04-0.08 per image depending on resolution/size. 20 images = ~$1.60 max. Below the spend-escalation threshold but flagging it for awareness. J has ChatGPT Plus active.

If J doesn't have ChatGPT Plus OR wants to avoid the cost, alternative paths:
- Use the existing v7 picks (44/50 S1, 22-34/50 S2-S4, with kid-cue rule retrofitted in Canva) — lower quality, no spend
- Use Pexels stock photos of mom + toddler + counter scene, sourced by Rachel — free, but no caption-specific composition
- Run additional ComfyUI with a much stronger prompt + face-focus, accepting lower ship rate (probably 1-2/8 variants SHIP) — no spend, slow

I'll proceed with ChatGPT as primary path since J explicitly asked for ChatGPT prompts.

---

## Caption-image match table (for J's review)

| Slide | Caption beat | Visual element that lands it |
|---|---|---|
| S1 HOOK | "every budget template has those / here are the 4 envelopes" | Mom + toddler on her lap, looking at the phone with envelopes on the counter |
| S2 PARTY | "nobody warns you / about other people's kids' birthdays" | Mom + toddler on the floor wrapping a gift at 9pm, toddler in the wrapping paper |
| S3 SCHOOL | "i never budgeted / for any of these / i just paid" | Mom + toddler on a step stool at the counter, toddler putting bills in wrong envelope |
| S4 KID ACT | "the messy drawing COUNTS" | Mom + toddler drawing on the floor, toddler's wobbly drawing visible on paper + fridge |
| S5 SICK | "the week my toddler got flu / and i got it next / and my partner got it next" | Mom + sick toddler on the couch, dim lamp, toddler tucked under chin |

Every caption has an exact visual match — none are abstract mood shots.