# Rating Request Template (copy-paste into ChatGPT Project chat)

Use this template to get ChatGPT to rate contact-sheet image comparisons against the 5-axis rubric. Attach the contact sheet image AND the per-slide images for full evaluation.

---

## TEMPLATE

```
RATING REQUEST — [POST IDENTIFIER] — [VERSION]

**Attach:** [upload the comparison contact sheet image, plus per-slide PNGs if available]
**Versions to compare:** [v6 (still-life) vs v7 (mom-toddler hero), or whatever the versions are]
**Caption beat for each slide:** [1-2 lines per slide so ChatGPT can check caption-image alignment]
**Target audience beat:** [which audience pain point the carousel is trying to land]
**Pre-existing concerns:** [what J already knows is weak — "S1 has font X issue", "S5 feels somber"]

Rate using the 5-axis rubric for EACH slide:
- Mom presence: /10
- Toddler presence: /10
- No-face-fails: /10
- Sign props present: /10
- Realism (iPhone-shot feel, no stock): /10

**Total: /50.** Verdict: SHIP (≥7.5 avg + no-face ≥8) / FALLBACK (borderline) / RESHOOT (<5 or no-face <6).

Deliverables:
- Per-slide scorecard
- Overall verdict
- Worst-scoring slide called out first
- Caption-image alignment notes (does the photo land the caption's specific beat?)
- What to keep vs change for next iteration
```

---

## FILLED EXAMPLE (F8 v7 OLD vs NEW)

```
RATING REQUEST — F8 v7 — OLD vs NEW

**Attach:** v7_S1_OLD_vs_NEW.jpg (the comparison contact sheet), plus individual slide PNGs from 04_assembled_slides_v7/
**Versions to compare:** LEFT = v6 still-life (no human) vs RIGHT = v7 mom-toddler hero (ComfyUI attempt)
**Caption beat S1:** "rent. groceries. savings. / every budget template has those. / here are the 4 envelopes that ACTUALLY run this house."
**Target audience beat:** the universal "the standard list isn't the whole list" beat for US/UK moms 28-42
**Pre-existing concerns:** J said the v7 reads as too AI (gibberish text on sweaters, frontal toddler faces fail the kid-cue rule)

Rate each slide on the 5-axis rubric, give per-slide verdict + overall verdict + worst-first + caption-image alignment.
```

This is the actual rating request — output should be a scorecard J can use to decide SHIP / RESHOOT without re-asking you.

---

## The 5-AXIS RUBRIC (ChatGPT must use this exact format)

For each slide, score 1-10 on each axis:

| Axis | What it measures | Threshold |
|---|---|---|
| **Mom presence** | Visible wrist + sweater cuff + hand (v7 rule) OR soft-3/4 mom face (v8 rule) | ≥7 SHIP, <5 RESHOOT |
| **Toddler presence** | Back-of-head + small hand + waist-down (v7 rule) OR soft-3/4 toddler face (v8 rule) | ≥6 SHIP, <4 RESHOOT |
| **No-face-fails** | Zero rendered frontal faces with uncanny valley | ≥8 SHIP (HARD REJECT if <6) |
| **Sign props present** | Slide-specific: envelope / mug / wrapping paper / receipt / etc. as briefed | ≥7 SHIP |
| **Realism** | Looks like iPhone shot at home, NOT stock | ≥7 SHIP |

**Per-slide total: /50.**
**Overall carousel SHIP threshold:** avg ≥7.5 AND ≥7 on mom presence AND ≥6 on toddler presence AND ≥8 on no-face-fails across all 5 slides.

**Per-slide verdict:**
- SHIP: ≥35/50 + all hard constraints met
- FALLBACK: 25-34/50 (works as B-roll / behind-the-scenes, not as primary carousel)
- RESHOOT: <25/50 OR no-face-fails <6

---

## What to do with ChatGPT's rating output

If SHIP: assemble slides + contact sheet, hand off to Rachel for caption overlay.
If FALLBACK: keep on disk, use as supporting content. Mark on the post tracking doc.
If RESHOOT: identify the worst-scoring axis, rewrite the prompt for that slide using the BACKUP prompts in `IMAGE_PROMPT_TEMPLATE_v8.md`. Regenerate, re-rate.

---

## Cross-slide analysis ChatGPT should also provide

- **Caption-image alignment:** does the photo land the caption's specific beat? E.g. if the caption says "the messy drawing COUNTS" and the photo doesn't show the drawing, that's a fail even if the photo itself is great.
- **Visual consistency across slides:** do the 5 slides feel like ONE carousel (same counter / same lighting / same mom-presence level) or 5 disconnected images?
- **The "scroll-stop" test:** does S1 (the hook slide) work hardest? If S1 is weaker than S3, the carousel will under-perform — S1 is what decides if anyone swipes at all.
- **The "swipe" test:** does S2-S4 each earn the next swipe? Or do they blur together?
- **The "save" test:** which slide is most save-worthy? Listicle-format carousels live or die by saves.

---

## When ChatGPT's rating seems off

Trust your own eye first. If ChatGPT rates S5 at 40/50 and you think S5 looks somber and undersells the brand, push back: "I think S5 is somber and doesn't match the warm mom-blogger arc. Why did you rate it 40?"

If the disagreement is about hard constraints (no-face fails <6 = hard reject), ChatGPT wins. Trust the rubric.

If the disagreement is about vibe / warmth / emotional weight, you win. Trust your instinct — Rachel's eye is the source of truth on Foldz aesthetic.

---

## Reference: the v7 S1 scorecard (real output from 2026-07-31)

| Variant | Mom | Toddler | No-face | Props | Realism | Total | Verdict |
|---|---|---|---|---|---|---|---|
| v01 | 10 | 9 | 10 | 7 | 8 | 44 | SHIP |
| v02 | 8 | 8 | 9 | 7 | 8 | 40 | SHIP |
| v03 | 4 | 0 | 5 | 6 | 8 | 23 | FALLBACK |
| v04 | 5 | 1 | 4 | 5 | 7 | 22 | RESHOOT |
| v05 | 6 | 1 | 7 | 6 | 9 | 29 | FALLBACK |
| v06 | 7 | 1 | 4 | 6 | 8 | 26 | RESHOOT |
| v07 | 4 | 1 | 7 | 3 | 6 | 21 | RESHOOT |
| v08 | 7 | 1 | 8 | 4 | 7 | 27 | RESHOOT |

This is the rubric in action. Note that v01 wins clearly because it nails BOTH mom and toddler AND has no-face-fails at the highest score. Ship threshold is correct.

---

## Per-version rubric adjustments

- **v7 (ComfyUI attempts):** kid-cue rule enforced (back-of-head only, hands-only mom). No-face-fails weighted heavily because SDXL face renders fail uncannily 80% of the time.
- **v8 (ChatGPT attempts):** faces OK in soft 3/4 views. No-face threshold relaxed to ≥6 if faces are present-but-natural. Realism threshold raised because ChatGPT can do better than SDXL.

Update the rubric when the visual generation strategy changes.
