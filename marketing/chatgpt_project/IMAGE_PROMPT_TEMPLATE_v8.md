# Foldz — Image Prompt Template v8 (ChatGPT knowledge file)

The reference template for generating Foldz hero images. Per-slide variants should follow the universal component + slide-specific composition rules.

---

## Universal prompt component (prepend to every image prompt)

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

## Universal negative constraints (append to every prompt)

```
NO text, NO letters, NO words, NO watermark, NO logos, NO readable currency,
NO readable phone screens, NO AI-generated looking faces, NO plastic-looking
textures, NO studio lighting. NO people facing camera. Photo should look
like a real iPhone shot at home, NOT a stock photo.
```

---

## Hard rules (the v8 shift)

1. **Mom + toddler is the hero of every frame.** Not the counter, not the envelope, not the props. The relationship between mom and toddler is the frame.
2. **Faces are OK.** Soft 3/4 views, looking at each other or at the activity. Documentary feel, not portrait.
3. **NO direct eye contact with camera.** Documentary, not staged portrait.
4. **NO matching outfits, NO coordinated styling.** Real-life lived-in chaos.
5. **The caption's specific beat is on screen.** If the caption says "the messy drawing counts," the messy drawing is in the frame. If the caption says "wrapping at 9pm because we forgot again," the wrapping-at-9pm-on-the-floor is what the camera sees.
6. **Soft lighting, warm.** Lamp light or golden hour. No studio. No ring-light. No flash.

---

## Composition types per slide (proven in v8)

### Type A — Lap / phone composition
Mother sits at counter at 9pm, toddler on her lap. Both looking at mom's phone (envelope app). Envelopes + kid-coded props on counter. This is the HOOK position.

### Type B — Floor wrapping composition
Mother sits cross-legged on living-room floor at 9pm, surrounded by torn wrapping paper. Toddler is in the wrapping paper, on her lap, reaching for the tape. Wrapped present in her lap. Target receipt visible.

### Type C — Counter + step stool composition
Mother stands at counter sorting bills into envelopes. Toddler on a step stool next to her, "helping" by putting bills in the wrong envelope. Counter has school paperwork + sage mug.

### Type D — Floor drawing composition
Mother and toddler on the floor drawing together with crayons. Mom on her stomach drawing. Toddler upright drawing stick-figure family. Living-room setting, library book on coffee table, fridge art visible.

### Type E — Couch sick composition
Mother on couch in dim warm lamp light. Sick toddler wrapped in cream blanket, head tucked under mom's chin. Mom's hand on toddler's back. Coffee table has thermometer + empty envelope + crumpled receipt.

---

## Per-slide backup prompts (when primary fails)

### S1 backup (if duo-in-frame fails)
```
Close-up of a mother's hand holding her phone, screen showing
a budget envelope app (abstract UI, no readable text). The
toddler's small hand rests on top of hers. Two pairs of hands,
one phone. Sage mug at frame edge. No faces visible.
```

### S2 backup (if wrapping-at-9pm reads as too chaotic)
```
Mother and toddler on the couch, toddler holding the wrapped
gift proudly, mom's hands steadying it. Clean and intentional,
not chaotic. The Target bag receipt visible.
```

### S3 backup (if step-stool composition fails)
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

### S5 backup (if sick-couch is too somber)
```
Less somber: mom and toddler on the couch, the toddler NOT
sick-looking (just tired from being home all week), mom's
hand resting on the toddler. The envelope is on the table,
empty. Slightly lighter mood, still warm.
```

---

## Generation workflow (J's pattern per memory)

1. Open N ChatGPT Plus tabs in parallel (one per slide)
2. Paste each per-slide prompt
3. Generate 4 variants per slide
4. Save the best variant per slide to `/Volumes/JC/projects/Apps/foldz/marketing/<post>_carousel/01_base_photos/chatgpt_v8/<slide>_v{NN}.png`
5. If a sign-prop doesn't show up in the best variant, regenerate with the prop-name emphasized
6. If faces still look uncanny, ask "regenerate with face turned away, looking at the activity"
7. Hand off to Rachel for assembly + text overlay

---

## Reasoning behind the v8 shift

**v7 ComfyUI failures (per J's "too AI" feedback):**
- Gibberish text on sweaters ("HAPPY BIRTHDAY" rendered as nonsensical scribbles)
- Full frontal toddler faces (uncanny valley)
- Uniform soft lighting (looked like stock photography)
- Counter-only compositions (mom missing from frames entirely)
- 6 of 8 S1 variants were FALLBACK or RESHOOT

**Why ChatGPT (DALL-E 3) is better for this brief:**
- Renders hands with high realism (notable SDXL weakness)
- Skin textures are photographic, not AI-painted
- Family scenes composed naturally without photographic asymmetry
- Handles toddler faces without uncanny valley
- Works with natural-language prompts without needing negative-token engineering

**Why we kept the kid-cue rule for SDXL but dropped it for ChatGPT:**
- SDXL face renders = uncanny valley ~80% of the time
- ChatGPT face renders = reliable 80%+ of the time
- Soft 3/4 views work in both cases (good safety rule)
- But ChatGPT can support frontal faces when the brief calls for it (e.g. S2 toddler looking up at camera)

---

## When to NOT use this template

- Stock photo sourcing (use Pexels / Unsplash / etc.)
- Vector / illustration (Foldz doesn't use it)
- Product UI screenshots (build in source)
- Twitter card images (different aspect, different style)

---

## Future evolution

If the visual direction shifts (e.g. to a different setting or palette), update this knowledge file with a new "v9" section. Don't overwrite v8 — keep both for comparison.