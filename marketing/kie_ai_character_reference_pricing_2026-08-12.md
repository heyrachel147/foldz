# KIE AI — Character-Reference Image Generation: Cost & Model Comparison

**Date:** 2026-08-12 · **Source:** https://kie.ai/pricing (live, verified) + J's billed rates
**Account balance:** 628.5 credits (J-verified pricing: gpt image 2 = $0.09/img billed, seedream 5 Pro = $0.035, seedream 5 Lite = $0.028)
**Reference image:** faceless mum persona — long dark brown hair low ponytail, white tee, blue jeans, kitchen scene (back of head only ✓ faceless-safe)

---

## 1. Is a character reference image useful?

**Yes — and for a faceless account it's actually the *easiest* kind of consistency to achieve.**

Because you never show the face, the model only needs to lock:
1. **Hair** — long dark brown, low ponytail, loose strands (the #1 identity signal)
2. **Body type + outfit** — white t-shirt, blue jeans
3. **Scene aesthetic** — warm, natural-light domestic settings

No face-lock needed = no InstantID/PuLID complexity. A single canonical reference image fed through **image-to-image** keeps hair/body/clothes consistent while the prompt changes the scene.

**Workflow:** canonical ref → every generation calls i2i with the ref + new scene prompt → same woman, new situation. Cost per reference input is tiny ($0.0025 or 0.5 credits on Seedream 5 Pro / Qwen 3.0).

---

## 2. Cost per image (USD) — image-to-image with character reference, 1K resolution

| Model | i2i price | + ref input | Total/1K img | Notes |
|---|---|---|---|---|
| **gpt image 2** | $0.09 | — | **$0.09** | OpenAI quality, strong text rendering (J-billed rate) |
| **seedream 5 Pro** | $0.035 | $0.0025 | **$0.0375** | Top-tier realism, best quality/price |
| **seedream 4.5** | $0.0325 | incl.? | **$0.0325** | Slightly cheaper, very realistic |
| **seedream 5.0 Lite** | $0.028 | incl.? | **$0.028** | Cheapest Seedream, still photoreal |
| **flux-2 pro** | $0.025 | — | **$0.025** | Cheapest strong option |
| **qwen image 3.0** | $0.024 | $0.0025 | **$0.0265** | New Alibaba, aggressive price |
| **ideogram character** (TURBO) | $0.06 | — | **$0.06** | *Dedicated* character-consistency mode |
| **nano-banana-2-lite** | $0.02 | — | $0.02 | Cheapest but weaker realism |

**Full price tiers (all verified live):**

### ByteDance Seedream (best realistic for casual iPhone-style photos)
| Model | Mode | Credits | USD |
|---|---|---|---|
| seedream 5 Pro | text-to-image 1K | 7 | $0.035 |
| seedream 5 Pro | text-to-image 2K | 14 | $0.07 |
| seedream 5 Pro | image-to-image 1K | 7 | $0.035 |
| seedream 5 Pro | image-to-image 2K | 14 | $0.07 |
| seedream 5 Pro | input image (ref) | 0.5 | $0.0025 (first image free) |
| seedream 4.5 | text-to-image / i2i | 6.5 | $0.0325 |
| seedream 5.0 Lite | text-to-image / i2i | 5.5 | $0.0275 |

### OpenAI
| Model | Mode | Credits | USD |
|---|---|---|---|
| gpt image 2 | t2i / i2i 1K | 6 | $0.03 |
| gpt image 2 | t2i / i2i 2K | 10 | $0.05 |
| gpt image 2 | t2i / i2i 4K | 16 | $0.08 |
| gpt image 1.5 | t2i / i2i medium | 4 | $0.02 |
| gpt image 1.5 | t2i / i2i high | 22 | $0.11 |

### Ideogram (dedicated character consistency)
| Model | Mode | Credits | USD |
|---|---|---|---|
| ideogram character | TURBO | 12 | $0.06 |
| ideogram character | BALANCED | 18 | $0.09 |
| ideogram character | QUALITY | 24 | $0.12 |
| ideogram character-edit / remix | same tiers | 12–24 | $0.06–0.12 |
| ideogram v3 | TURBO / BALANCED / QUALITY | 3.5 / 7 / 10 | $0.0175 / $0.035 / $0.05 |

### Others
| Model | Mode | Credits | USD |
|---|---|---|---|
| flux-2 pro | t2i / i2i 1K | 5 | $0.025 |
| flux-2 pro | t2i / i2i 2K | 7 | $0.035 |
| flux1-kontext pro / max | t2i | 5 / 10 | $0.025 / $0.05 |
| Qwen image 3.0 | t2i / i2i 1K–2K | 4.8 | $0.024 |
| Qwen image 3.0 Pro | t2i 1K / 2K | 6.4 / 12 | $0.032 / $0.06 |
| nano-banana-2-lite | 1K | 4 | $0.02 |
| google imagen4 | Fast / default / Ultra | 4 / 8 / 12 | $0.02 / $0.04 / $0.06 |

---

## 3. Recommendation for the faceless account

**Primary: seedream 5 Pro i2i** ($0.0375/img with ref) — best photoreal "random iPhone photo" quality, tiny ref-input cost, works for back-of-head + hair + outfit consistency.

**Character-lock specialist: ideogram character** ($0.06–0.12) — worth A/B testing against Seedream; it's purpose-built for keeping the same person across scenes (character-edit/remix modes).

**Budget fallback: seedream 5.0 Lite** ($0.0275) — 26% cheaper than 5 Pro, fine for variants/sketches.

### Batch cost examples (1K, with reference) — billed rates
- 1 hero image @ gpt image 2: **$0.09**
- 10-image carousel @ gpt image 2: **$0.90**
- 10-image carousel @ seedream 5 Pro: **$0.38**
- 30-image month @ seedream 5 Lite: **$0.84**

Balance 628.5 credits covers ~70 gpt-image-2 images or ~180 seedream images — no top-up needed for testing.

---

*No images generated — awaiting approval per spend rule.*
