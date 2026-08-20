# KIE AI 4-Model Comparison — Faceless Mum @ SG Supermarket

**Date:** 2026-08-12 · **Reference:** `character_ref_faceless_mum_v1.png` (faceless mum cooking, back of head)
**Prompt:** full CHARACTER REFERENCE + SCENE block from J's message.txt (SG supermarket, trolley, toddler, Foldz app partially visible, iPhone 16 Pro candid look)

---

## Results at a glance

| Model | Status | Credits | Realism /10 | Character consistency /10 | Notes |
|---|---|---|---|---|---|
| **gpt image 2** | ✅ success | 6.0 | **8.5** | **9.5** | Winner — most convincing candid iPhone look, hair/tee/jeans locked |
| **seedream 5 Pro** | ✅ success | 7.0 | 7.5 | 9.0 | Clean but slightly "stocky" — lighting too uniform |
| **seedream 5.0 Lite** | ✅ success | 5.5 | 6.0 | 9.0 | Best candid *feel* but gibberish phone text + off hands |
| **ideogram character** | ❌ fail ×5 | 0 (refunded) | — | — | KIE-side "internal error" on character + remix variants; schema verified correct, upstream outage |

**Total spend: 30.5 credits ≈ $0.31** (incl. 2 validation probes). Balance now 628.5 credits.

---

## Per-model detail

### 🥇 gpt image 2 — REALISM 8.5 · CONSISTENCY 9.5
- Faceless ✓, toddler in trolley ✓ (back of head, pink shirt)
- Phone shows a chat app — *real* readable-ish UI, best of the three
- Natural imperfections: slight noise, background blur, asymmetric folds
- Only minor AI-tell: hair strands *too* clean
- **Winner for "indistinguishable from iPhone photo"**

### 🥈 seedream 5 Pro — REALISM 7.5 · CONSISTENCY 9.0
- Faceless ✓, toddler ✓ (gray shirt, back of head)
- Very strong character match — ponytail/tee/jeans all correct
- But: aisle too clean, lighting overly uniform, background shopper has "painted" look

### 🥉 seedream 5.0 Lite — REALISM 6.0 · CONSISTENCY 9.0
- Faceless ✓, toddler ✓ (face partly turned — needs negative-prompt fix)
- Phone text "Folde" = gibberish; hands slightly off; shelf labels garbled
- Cheapest at 5.5 credits — fine for sketches/variants, not hero shots

### ❌ ideogram character — KIE upstream outage
- 5 attempts (character + character-remix, both schemas), all failed with "internal error, please try again later"
- Credits consumed then refunded (0 net cost)
- Worth re-testing in a few days — it's the one model *purpose-built* for this

---

## Key takeaways for the pipeline

1. **gpt image 2 via KIE = the ChatGPT-quality images J already likes, at $0.03/img instead of ChatGPT Plus** — same model family, API-priced, with reference-image support. This is the pipeline model.
2. **Character consistency works.** All 3 successful models held hair + white tee + blue jeans + body proportions from the single reference. The faceless constraint makes consistency *easier*, exactly as predicted.
3. **Next improvements to test:** add explicit negatives (no faces, no text, no gibberish labels), "Singapore FairPrice-style" details (SGD price tags, local product cues), and a second scene (e.g., HDB void deck, hawker centre) to prove cross-scene consistency.
4. **Re-test ideogram character** when KIE resolves its upstream error.

---

## Files
- `contact_sheet_4models.png` — 2×2 grid (ref + 3 models)
- `seedream_5pro_sg_supermarket.png`
- `seedream_5lite_sg_supermarket.jpg`
- `gpt_image_2_sg_supermarket.png`
- `character_ref_faceless_mum_v1.png` (canonical reference)
