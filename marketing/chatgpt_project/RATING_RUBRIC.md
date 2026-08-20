# Rating Rubric (ChatGPT knowledge file)

The 5-axis scoring rubric ChatGPT uses for every contact-sheet evaluation. Use this for any "is this image good?" decision.

---

## The 5 axes

### 1. Mom presence
**What it measures:** Is mom visually present in the frame?
- v7 rule (ComfyUI): visible wrist + sweater cuff + hand. Back-of-head framing OK for over-the-shoulder shots.
- v8 rule (ChatGPT): soft-3/4 mom's face + body visible. Documentary family moment.

| Score | v7 meaning | v8 meaning |
|---|---|---|
| 10 | Both arms + sweater cuffs + hair tie, hands clearly mom's | Mom takes full half of frame, soft 3/4 view, authentic body language |
| 7 | One wrist + cuff + hand visible at frame edge | Mom in 3/4 view, slightly obscured by toddler or activity |
| 5 | Implied presence (sweater cuff at frame edge only) | Mom in frame but cropped mid-body |
| 3 | No mom visible, just kid-coded props | Mostly cropped out |
| 0 | No mom at all | No mom at all |

**SHIP threshold:** ≥7. RESHOOT if <5.

### 2. Toddler presence
**What it measures:** Is the toddler visually present?
- v7 rule: back-of-head + small hand + waist-down silhouette. NEVER frontal face.
- v8 rule: soft-3/4 toddler face OR back-of-head + hand + waist-down. Frontal toddler face with eye contact = RESHOOT trigger.

| Score | v7 meaning | v8 meaning |
|---|---|---|
| 10 | Both hands + waist-down visible, no face | Toddler takes half of frame, soft 3/4, looking at mom or activity |
| 7 | Small hand + back-of-head visible at frame edge | Toddler in 3/4 view, looking at activity |
| 5 | Implied (toddler sock / sippy cup / drawing only) | Toddler partially obscured by mom's body |
| 3 | No toddler visible, just props | No toddler visible |
| 0 | No toddler at all | No toddler at all |

**SHIP threshold:** ≥6. RESHOOT if <4.

### 3. No-face-fails
**What it measures:** Are there any rendered faces (mom or toddler) that trigger uncanny valley?

| Score | Meaning |
|---|---|
| 10 | Zero rendered faces, all hands-only / prop-only |
| 8 | Faces present, soft 3/4, looking at activity, no eye contact — natural |
| 6 | Faces present, frontal but naturalistic (mostly ChatGPT-only) |
| 4 | Frontal face with eye contact OR slight uncanny features |
| 2 | Multiple faces, multiple uncanny fail modes |
| 0 | Multiple frontal-rendered faces with uncanny valley artifacts |

**SHIP threshold:** ≥8 (v7 ComfyUI) or ≥6 (v8 ChatGPT). **HARD REJECT if <6.** This is the strongest axis. A 3/10 on mom presence is recoverable. A 5/10 on no-face-fails means Reshoot and revise prompt.

### 4. Sign props present
**What it measures:** Are the slide-specific props present and recognizable?

Each slide has its own check list — see `IMAGE_PROMPT_TEMPLATE_v8.md` for per-slide props. Generic check:

| Score | Meaning |
|---|---|
| 10 | All briefed props present, clearly recognizable, on-brand |
| 7 | Most briefed props present, some details off |
| 5 | Half the briefed props present |
| 3 | One prop present, rest missing |
| 0 | No briefed props |

**SHIP threshold:** ≥7. Per-slide props:
- S1 HOOK: stack of kraft envelopes + sage mug + toddler sock OR crayon
- S2 PARTY: wrapped present + twine bow + handwritten birthday card + sage mug
- S3 SCHOOL: school paperwork + dollar bills + sage mug
- S4 KID ACT: crayons + drawing paper + library book + envelope
- S5 SICK: thermometer + sick-day envelope + empty mug + tissue

### 5. Realism
**What it measures:** Does the image look like an iPhone shot at home, not stock photo?

| Score | Meaning |
|---|---|
| 10 | Looks like a real iPhone photo. Subtle natural grain. Realistic lighting, in-the-moment feel |
| 8 | Slightly off in one detail (slight symmetry, slight over-styling) but reads as real |
| 6 | Looks "designed" but not obviously AI |
| 4 | Reads as stock photo or AI — too clean, too composed |
| 2 | Reads as CGI / 3D render |
| 0 | Obvious AI generation tell (gibberish text on subject, melted objects, weird anatomy) |

**SHIP threshold:** ≥7. RESHOOT if <6. Major AI tells (gibberish text on sweaters, melted objects, weird hands) = automatic 0.

---

## Per-slide verdict

Total: /50.

- **SHIP:** ≥35/50 AND no-face-fails ≥8 (v7) / ≥6 (v8) AND mom-presence ≥7 AND toddler-presence ≥6
- **FALLBACK:** 25-34/50. Image works as B-roll or supporting content but isn't strong enough for the carousel hero. Save for README or social post fragments, don't ship as primary slide.
- **RESHOOT:** <25/50 OR any single axis below its hard threshold. Rewrite the prompt using backup variants. Regenerate. Re-rate.

---

## Cross-slide evaluation (for the full carousel)

Beyond per-slide scoring, evaluate:

### Visual consistency
Do the 5 slides feel like ONE carousel or 5 disconnected images?
- All-same-setting (kitchen counter / living room floor / couch): YES = high consistency
- Mixed-settings-but-same-mood: medium consistency
- Random-feeling-set-of-images: low consistency — RESHOOT the carousel structure

### The "scroll-stop" test (S1 specifically)
S1 carries the most visual weight. If S1 is weaker than S3, the carousel under-performs — S1 is what decides if anyone swipes at all. Ship threshold: S1 must be ≥40/50.

### The "swipe" test (S2-S4)
Each slide should earn the next swipe. If S3 is the same beat as S2 (just different prop), the carousel loses momentum at S3. Each slide should add a NEW specific (different dollar amount, different relatable detail, different mom-reaction).

### The "save" test
Which slide is most save-worthy? Listicle-format carousels live or die by saves. The save-worthy slide should be the strongest visual + the most quotable beat.

### The "caption-image alignment" test
Does each photo land the SPECIFIC caption beat it's paired with? If S3's caption says "the class gift. picture day." and the photo shows a book fair flyer but no class gift card or picture-day context, that's a misalignment. The photo should make the caption BE THE IMAGE, not just accompany it.

---

## Hard fails (instant RESHOOT regardless of other scores)

1. **Gibberish text on the subject** (e.g. "HAPPY BIRTHDAY" rendered as nonsense scribbles — common SDXL fail)
2. **Melted objects** (envelope that bleeds into the table, mug that fuses with a hand)
3. **Multiple uncanny-valley faces** (multiple frontal faces with weird skin texture)
4. **Baby / toddler with adult body proportions** (the toddler's hands are adult hands, the toddler's face is too old — AI failed the age cue)
5. **Identical twins / doppelgänger duplicates** (multiple identical-looking toddlers in one frame)
6. **Logo or brand name on a generic item** (sudden Nike / Apple / Starbucks logo that wasn't briefed)
7. **Studio lighting tell** (clean rim-light, perfect 3-point, no natural shadow)
8. **Wrong setting mismatch** (mom at a beach for a "9pm kitchen" caption)
9. **Aspect ratio off** (wide landscape image for a 9:16 brief)

If any of these are present, the image is a hard reject regardless of the 5-axis scores. Reshoot the prompt with stronger negative constraints.

---

## Soft fails (RESHOOT with backup prompt)

1. **Cup looks like glass not ceramic** (ChatGPT sometimes renders mugs as glass)
2. **Cards/envelopes have readable text that doesn't match the caption** (e.g. "groceries" visible when caption is about birthdays)
3. **Lighting is cooler than briefed** ("warm dim lamp" rendered as cool fluorescent)
4. **Toddler's clothing too clean / too coordinated** (no lived-in feel)
5. **Mom's hair too perfect** (no frizz, no flyaways — looks styled not natural)

These can usually be fixed by asking ChatGPT for "regenerate with [specific adjustment]" and re-rating.

---

## When to rate individually vs rate as a contact sheet

**Rate individually** when:
- Generating single-slide variants (one prompt, 4 outputs, need to pick the best)
- Comparing v6 vs v7 of the same slide for OLD-vs-NEW comparison sheet
- The carousel structure is settled and you only need to confirm per-slide quality

**Rate as a contact sheet** when:
- Reviewing the final 5-slide carousel before posting
- Comparing carousel versions (F8 v6 contact sheet vs F8 v8 contact sheet)
- The structural alignment across slides matters more than per-slide perfection

For "rate as a contact sheet," also evaluate:
- Which slide carries the most visual weight (is S1 doing it, or is S4 stealing focus?)
- The story arc across slides — does each slide build on the prior?
- The brand consistency across slides (same color temperature, same lighting model)

---

## The rubric evolves

This rubric is from F8 v7 / v8 era (mid-2026). When the visual direction shifts:
- Update the mom-presence threshold if the kid-cue rule relaxes
- Update the no-face-fails threshold if a new model handles faces better
- Update the realism threshold if a new style becomes the target

Date every revision at the top of the rubric. J has asked for v7 vs v8 comparison before — keeping a v7-specific and v8-specific version side by side helps.