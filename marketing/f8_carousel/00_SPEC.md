# F8 Carousel — Spec (reframed, US/UK-targeted)

**Status:** BUILD-READY (awaiting J's go-ahead before ComfyUI batch)
**Date:** 2026-07-29
**Author:** Rachel
**Hook source:** `marketing/strategy/50_hooks_envelope_failure_to_install.md` F8 reframe worklist

---

## Original hook (SG-specific, locked to SG-mom)
> "the SG-mom budget categories nobody talks about (groceries, helper-pay, grab-food, classes, sick-day fund)."

## Reframed hook (US/UK universal, mom-coded)
> **"the mom-budget categories nobody talks about (different from the standard finance-girl list)."**

Same hook structure as F3 but different framing angle:
- **F3 = personal angle** ("the envelopes i actually use as a mom")
- **F8 = contrarian angle** ("the categories nobody talks about")

These CAN coexist — they target different scroll-stop psychology:
- F3 stops on identity ("as a mom")
- F8 stops on curiosity-gap ("different from the standard list")

---

## Story arc (5 cards — different format from F3's 8)

**Format choice:** 5-card carousel (not 8). Justification: F8 is a "save-worthy categories" listicle. 5 cards = 1 category per slide, minimum to read as a list. 8 cards would dilute. The brief itself says "5-card static carousel — highest-shareable F-category hook."

| # | Slide | Title pill | Visual concept |
|---|---|---|---|
| 1 | HOOK | "the mom-budget categories nobody talks about (different from the standard finance-girl list)" | Kitchen counter with envelopes visible — same 9pm visual world as F3 but with this specific scrolled headline |
| 2 | GROCERIES | "groceries — the envelope that ends the 'did i already buy this?' loop" | Refrigerator with receipts/magnets OR grocery bags on counter |
| 3 | DAYCARE | "daycare — the one bill that changes your relationship with money" | Calculator, paper, or envelope with $ amount, kid-coded context |
| 4 | KID-ACTIVITIES | "kid-activities — the envelope that taught me quality time isn't expensive time" | Kid's drawing, library books, or class schedule |
| 5 | SICK-DAY | "the sick-day fund — the envelope that saved us in february" | Medicine cabinet, thermometer, kid's crayon scrawl |

(No CTA slide — listicle format, first comment serves as CTA link)

---

## Differentiation from F3 (so they don't feel like duplicates)

- **F3 (already shipped):** Personal angle, full 8-slide story arc with HOOK → setup → helper → kid-stuff → eating-out → emergency → PIVOT (Foldz reveal) → CTA. Includes brand reveal at S7.
- **F8 (this one):** Listicle angle, 5 cards, no brand reveal (Foldz only mentioned in caption or comment, not on slide). The "categories nobody talks about" framing is the contrarian hook.

**Why F8 is still worth shipping despite structural similarity to F3:**
- Different scroll-stop psychology (curiosity-gap vs identity)
- Shorter format (5 vs 8) suits mid-attention-span feeds
- No brand ask on the slide = lower-pressure save/share
- Caption-level Foldz mention captures the install intent without the hard pivot

---

## Visual world (Kimi A4 compliance)

- **Setting:** 9pm kitchen counter — same as F3 (recurring setting for brand consistency)
- **Props:** sage mug + kraft envelopes + warm tungsten + small mom-prop (crayon, sippy, sock)
- **Slide chrome:** 1/5 counter + @rachelbuilds watermark
- **Pills:** white rounded rectangles, Avenir bold, near-black text (per Kimi rule)
- **Target realism:** 7-8/10 per Kimi baseline

---

## Caption (US/UK-targeted, draft)

**Short (≤150 chars):**
> the mom-budget categories nobody talks about (different from the standard finance-girl list) 📌

**Long (≤2200 chars):**
> the standard finance-girl list: rent, groceries, transport, savings. fine.
>
> but the envelopes that actually changed my money this year — the ones nobody puts on the list?
>
> → **groceries** — the envelope that ends the "did i already buy this?" loop. predictable cash flow into the same envelope every sunday = no more mid-week scramble.
>
> → **daycare** — the one bill that changes your relationship with money. this isn't optional. this isn't negotiable. but having it as its own line means the conversation with my partner is one tap, not a fight.
>
> → **kid-activities** — classes, library days, the one expensive toy he ignored. this is the envelope that taught me *quality time isn't the same as expensive time*.
>
> → **the sick-day fund** — last-minute sitter, urgent care co-pay, the week everyone gets flu at the same time. this envelope saved us in february.
>
> nobody talks about these because they're not aspirational. they're *real*. and that's the point.
>
> the envelope method only works if the envelopes match your actual life.
>
> what category would YOU add to this list? 👇
>
> #envelopebudgeting #cashstuffing #momlife #toddlerlife #budgetingtips #personalfinance #momsofinstagram

---

## Kimi 2026-07-28 review alignment

- **A1 money-first test:** ✅ Categories are money categories with mom as wrapper
- **A4 visual changes:** ✅ Same 9pm kitchen counter world as F3 (recurring setting for brand consistency)
- **B2 format test:** F8 is a 5-card carousel (different from F3's 8) — could run A/B with F3 to see which length wins
- **D kill criteria:** F8 is a v1 → apply week-2 save rate + week-4 install rate from F3 baseline

---

## Build plan

1. **Generate 5 base photos via ComfyUI** (~15-30 min on Juggernaut XL v9, 8 variants each = 40 images)
2. **Vision-QA the 8 variants per slide** (~10 min)
3. **Pick best variant per slide** (~2 min)
4. **Assemble slides via PIL** (reuse F3 assembler structure, ~3 min)
5. **Build contact sheet** (~1 min)
6. **Post to new Discord thread `[F8 post for approval]`** with: contact sheet, slide 1, captions inline

Total time estimate: 30-45 min if ComfyUI is responsive, ~2 hours if it stalls.

---

## ⚠️ HONEST FLAG TO J

The strategy doc (`50_hooks_envelope_failure_to_install.md` line 258) actually recommends ship order:
> "ship F3 → D33 → F6 → F7 → F1 → F2 → F4 first. Reframe F8 → ship after one data cycle."

So the **strategically-correct next ship is D33 (or F6), not F8**. But you said "move on to the next" after F3 and the original brief had F3 → F8 → D33 → F6. Two options:

- **Option A:** Build F8 anyway as next ship (your directive + old ship order)
- **Option B:** Skip F8 for now, build D33 next (current strategy doc recommendation, since F8 is essentially a re-cut of F3's structure with the same envelope categories)

The "WAIT" at the bottom is intentional. **I want J's call before kicking off 30-90 min of ComfyUI generation.** If J says "yes build F8 anyway" → execute. If J says "actually let's do D33" → switch tracks.