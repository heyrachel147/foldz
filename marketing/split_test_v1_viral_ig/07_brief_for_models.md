# Caption Rewrite Brief — v2 (Luna + Kimi K3)

**Date:** 2026-08-05
**Round:** v2 — addressing J's feedback on 06_caption_comparison_v1_vs_luna.md
**Source files:**
- v1 captions: `/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/04_captions_v1.md`
- Luna v1 pass (alternative-angle rewrite): `/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/06_caption_comparison_v1_vs_luna.md`
- Brand bible: `/Volumes/JC/projects/Apps/foldz/marketing/chatgpt_project/BRAND_BIBLE_EXTRACT.md`
- Caption style v6: `/Volumes/JC/projects/Apps/foldz/marketing/chatgpt_project/CAPTION_STYLE_GUIDE_v6.md`

---

## J's 4 directives (must all be addressed)

### D1. Contact sheet purpose
The contact sheet is for J to **see the images together with the photo caption** so he can read the entire flow. Therefore: **do not build contact sheets until all slide images are ready.** The next contact sheet pass will happen after ComfyUI finishes.

### D2. Long version as slide text (Arm A, also applies to B and C)
J prefers the long-form confessional text as the per-slide sticker text, not the punchy 1-liner. The current Arm A sticker is "name an envelope. groceries, sitter, gas, whatever you actually spend on." → the long version would be the full sentence from the caption, e.g. "this is what budgeting looked like before i stopped pretending i was running a tiny accounting department."

**Constraint:** if a long sentence can't fit on a 1080×1350 slide, **add a slide** (don't compress). 8 → 9 slides is fine. 9 → 10 if needed.

### D3. Hook (first slide) too weak — must be **strongly curious**
All 3 arms have weak hooks per J:
- Arm A: "how I set up my 7 envelopes in 4 minutes (the foldz way)" — too instructional
- Arm B: "5 envelopes that actually run this house" — generic listicle
- Arm C: "the envelope system. but it fits in your phone." — tagline-y

**What "strongly curious" means:** the reader must NEED to swipe to resolve the tension. A swipe-bait hook does ONE of these:
- Poses a question with a surprising specific answer ("the $4 pharmacy run I kept forgetting to budget for")
- Opens a tension the reader is IN ("I gave every dollar a name. then I found a $4 mystery.")
- Names an unexpected specific ("the seven envelopes I built during one Sunday nap. one of them is called 'what was that.'")
- Acknowledges a thing the reader is hiding from ("I called it miscellaneous. it was not miscellaneous.")
- Promises a forbidden detail ("here's the $9 line item in my groceries envelope I refuse to defend")

The hook should be the **most surprising line in the whole post.** Not a summary. Not a promise of value. A tension or specific that creates a gap the reader wants to close.

### D4. Test 2 models
- Model A: **Luna** (`gpt-5.6-luna` on `opencode-go` provider)
- Model B: **Kimi K3** (`kimi-k3` on `opencode-go` provider)

Each model writes the full 3-arm rewrite. Then I (Rachel) synthesize v3 in Pass 4.

---

## Per-arm context (carry over from v1)

### ARM A — Process Reveal
- **Format source:** @TGBudgeting, 18-save A6 binder process reveal
- **Visual story:** phone-in-hand mid-setup, NOT paper-craft. S1=phone, S2-3=paper contrast, S4-7=Foldz UI, S8=CTA
- **Caption tone:** confessional, founder mid-setup, 4 minutes
- **Risk:** the slides show generic process steps but the hook promises specific 7 envelopes — premise failure caught by K2.7 in v1 review. v2 must show the 7 named envelopes on the slides, not generic "name / set / track"
- **Slide budget:** 8 → 9 if needed for long-form text

### ARM B — Numbered Promise
- **Format source:** @thebudgetbabeph, 5-list kawaii (kawaii stripped for US/UK/AU)
- **Visual story:** oversized serif "5/4/3/2/1" + specific category icon per envelope
- **Caption tone:** real-receipt specificity
- **Risk:** the hook "5 envelopes that actually run this house" is too generic. v2 needs curiosity-driven hook
- **Slide budget:** 7 (hook + 5 + CTA) — can go 8 if long text needs room
- **Brand-bible fix from v1:** cut "no $14.98/mo chore chart" line (chore-chart ban). v2 must not reintroduce it

### ARM C — The Explainer
- **Format source:** @moneysystemsco, 4,111 saves "EXPLAINED" infographic
- **Visual story:** Foldz UI screenshots in iPhone bezel on right column; left column = numbered steps
- **Caption tone:** time-anchor (Luna v1 suggestion) or category-explainer
- **Risk:** hook is a tagline. v2 needs a number-anchored curiosity hook
- **Slide budget:** 7 (hook + 5 steps + CTA) — can go 8 if needed
- **v1 K2.7 suggestion:** "the envelope system in 5 steps. and it fits in your phone." — v2 should improve on this

---

## Hard bans (from brand bible + style v6 + J's repeated calls)

- Em-dashes `--` (J: "dead giveaway" — use line breaks)
- Arrow bullets `→` in long captions
- Numbered list items `1. 2. 3.` in long captions
- "Game-changer", "revolutionary", "disruptive", "level up", "hack"
- "In today's fast-paced world", "Let's dive in", "Here's the thing"
- "$14.98/mo chore chart" framing (F3 v7.1 ban)
- ALL-CAPS more than ONE punch word per slide (lowercase everything else)
- Direct quotes from CEO / corporate-speak
- SG framing (no "mum", no SGD, no helper-pay) — target US/UK/CA/AU/NZ/IE

## Voice (from F3 v7.1)

- i-voice confessional
- Real-receipt specificity ($46 at supermarket, $50 sitter, $14 mystery purchase)
- Lowercase everything except the ONE punch word per slide
- Line-broken sentences, hand-broken for rhythm — reads as someone thinking out loud
- No aspirational language, no finance-bro nostalgia
- "after the feed, before the next one" specificity is gold for postpartum-mom Founder Story arcs

## Required deliverable from each model (per arm)

```
### ARM [X] — [Name]

**SLIDE 1 (HOOK):** [strong curiosity line, ≤25 words, ONE ALL-CAPS punch word]
**SLIDE 2:** [long-form sticker text from caption, ~25-45 words]
**SLIDE 3:** [...]
**SLIDE 4:** [...]
**SLIDE 5:** [...]
**SLIDE 6:** [...] (omit if 7-slide format)
**SLIDE 7:** [...]
**SLIDE 8 (CTA):** comment ENVELOPE. i send the starter list.

**SHORT CAPTION (≤150 chars):** [punch line, ends with hook for comment]

**LONG CAPTION (≥600 chars, line-broken, i-voice):**
[full 6-10 paragraph confessional, with the slide text appearing as
  transitions/anchors — not a list of "1. 2. 3."]

**HOOK RATIONALE (3-5 sentences):** why this hook creates a gap the reader
  must swipe to close. Reference at least one swipe-bait principle from D3.
```

---

## CTA mechanic (locked across all 3 arms)
- Comment keyword: **ENVELOPE**
- DM response: 7-envelope starter list + free template + app link
- This is NOT a per-arm variable. Same keyword. Brand consistency > per-arm optimization.

## Target audience
US / UK / CA / AU / NZ / IE moms of toddlers. Money-first content with mom as wrapper. Not mom-first with money as decoration.

## Privacy claims (verify against code — for this task, all v1 claims stand)
- "no bank sync" ✓
- "no account" ✓
- "nothing leaves the device" ✓
- "$79.99 lifetime tier" ✓
- "free with 2-envelope trial" ✓
- "6 envelope categories" (groceries, sitter, gas, kid-activities, school randoms, sick-day fund + "just in case") ✓

## Save path
Write to:
- `/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/08_caption_v2_luna.md` (Luna)
- `/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/08_caption_v2_k3.md` (K3)

Then Rachel synthesizes v3 → `09_caption_v3_synthesized.md`.
