# 14 — Skill v5 Review (2026-08-18)

**Source:** mushroomhead (J) message.txt — philosophical correction after the 50-post batch
**Skill updated:** `foldz-post-writing` → v5
**Template updated:** `templates/tight_brief_post.txt`

---

## The failure that triggered v5

The 50-post batch showed the underlying issue clearly: many posts had different
scenarios and nominal territories, but reduced to the same underlying idea once
the surface details were removed. The old approach — teaching the skill *which*
posts are brilliant (Post B as canonical exemplar, territory map as a taxonomy,
mom-texture examples like pediatrician magnets / school notices) — caused
convergence. Hermes was learning the answers rather than how to discover new
answers.

**v5 philosophy (J's directive):** the skill should be LESS knowledgeable about
existing posts, not more. Teach *why* writing becomes brilliant:

> recognition without cliché → specific tension → genuine observation →
> product relevance → progression → earned resolution

And across a corpus: **new post = new observation, not new scenery.**

---

## Changes made to SKILL.md

### 1. THE V5 CENTRAL RULE (new section, after the one heuristic)

> Every post must earn its existence by revealing something meaningfully
> different, not merely by depicting a different situation.

Before drafting: reduce the post to one sentence describing the underlying
human tension/realization, WITHOUT setting, props, demographic details,
product, or wording. Compare against recent posts. Same realization = not a
new post, regardless of hook/setting/examples/metaphor changes.

### 2. THE TWO-QUESTION FRAMEWORK (replaces hardcoded territory map)

The six-territory taxonomy (working memory / permission / future self /
cash envelopes / slowing down / habit identity) is GONE as a creative
structure. It was useful as internal reasoning but invited bucket-filling.

Replaced with two questions:

- **Q1. What is actually happening here?** — concrete money-related friction
  Foldz can truthfully affect (not generic "mental load").
- **Q2. What is interesting about it?** — the less-obvious human observation
  underneath (NOT "mom is busy" / "budgeting takes time").

The situation supplies recognition. The observation supplies novelty. Foldz
must naturally resolve the Q1 friction.

### 3. SEMANTIC NOVELTY TEST (new gate — in Premise QA, G12, Final Check, Process)

Before accepting a concept, strip away: setting, characters, purchases,
dollar amounts, props, metaphors, hook wording, Foldz/product references.
State what the post is actually saying about the reader's relationship with
money/budgeting/spending/the system she uses. Compare with recent approved
concepts.

**A new scenario is not a new idea. A new metaphor is not a new idea. A new
purchase category is not a new idea. A new motherhood interruption is not a
new idea. A new hook is not a new idea.** Reject interchangeable concepts
before drafting. Do not solve duplication by paraphrasing. Find another truth.

Replaces the old G12 "Freshness" gate (which compared surface territory, not
underlying truth).

### 4. "Do not force profundity" (new rule — G13 + One-insight section)

The discovery may be small. A concrete "yes, exactly" realization is more
valuable than an elegant line that makes the writer sound insightful. Do not
inflate ordinary useful observations into life lessons. Never invent a deeper
emotional meaning merely because the carousel needs a thesis slide.

Targets the manufactured-writerly-lines failure: "The balance is not a wallet.
It is a waiting room." / "The budget feeds itself." / repeated "numbers
living/waiting/surviving" constructions.

### 5. Mom-texture rule generalized (G5 + Specificity section)

OLD: hardcoded examples (school messages, snacks, birthday parties, missing
shoes) + "3+ mom details" requirement.

NEW: **Specificity must come from causal relevance, not demographic
decoration.** A lived detail belongs when it changes, interrupts, complicates,
or reveals the money moment. Prefer ONE highly diagnostic detail over several
generic lifestyle details. If removing a detail does not weaken the reader's
understanding, remove it. Prevents the "snack + school message + zipper +
birthday gift + lunchbox" stacking without banning any individual item.

### 6. Identity-reframe rule generalized (E2 + anti-sacred-line)

OLD: implicit rule to always produce an explicit "I thought X. Actually Y."
reframe structure.

NEW: **Do not confuse an insight with the sentence structure used to express
it.** The reader should leave with a changed interpretation, but that change
does not need to be announced. Prefer events, contrasts, images, consequences,
or observations to produce the realization. State the reframe explicitly only
when doing so is stronger than letting the reader infer it.

### 7. Process section updated

- Step 0 (new): Two-Question Framework + Semantic Novelty Test before anything
- Step 2: Premise QA now includes the Semantic Novelty Test
- Step 3: brief now includes "the Semantic Novelty Test + the two-question
  framework" instead of "the territory"

### 8. Post B canonical exemplar reframed

- "ONE instance of the **working memory / holding** territory" → "ONE instance
  of the working-memory friction (Job 1: the number in her head disappears
  under interruption)"
- "Territory note" → "Diversity note": posts may come from entirely different
  frictions *or observations we have not named yet*. The Semantic Novelty
  Test — not the territory map — is the diversity gate.

---

## What was PRESERVED from v4 (intentionally)

| Element | Why kept |
|---|---|
| The ONE CREATIVE HEURISTIC | Still the governing principle |
| Recognition hierarchy (behaviour → identity strongest) | Still the emotional engine |
| Mental-stack CATEGORIES (remembering/switching/interruption/...) | Still the way to generate fresh recognition details |
| Two canonical Foldz jobs | Still the product-truth constraint |
| Atthechias register + 9-slide architecture | Still the proven format |
| D5 composite voice | Still the narrator convention |
| Premise QA P1-P5 rubric + four gates | Still the causal-fit filter |
| Split-stage batch pipeline + deepseek-v4-pro routing | Still the production machinery |
| QA greps + pitfalls (you-voice, clinical compression, exemplar overfit) | Still needed for model output |

---

## Template change (`tight_brief_post.txt`)

Added a compact **V5 NOVELTY** block (kept brief to avoid the deepseek-v4-pro
reasoning-loop on ~4.5K-char prompts):

> V5 NOVELTY: before writing, reduce your post to one sentence about the
> underlying money-relationship truth (no setting, props, amounts, hooks).
> If it is substantially the same truth as any post already written, choose a
> different angle. New scenery is not a new post. Do not force profundity:
> the discovery may be small — "yes, exactly" beats a clever line.

Also generalized the reframe instruction in the GOLDEN RULE (from mandatory
"I thought X. Actually Y." structure to "ONE earned realization, which need
NOT be announced").

Template grew 1.7K → 2.2K chars — still well under the rule-flood threshold.

---

## What this enables

- Hundreds of Foldz posts without convergence into "increasingly polished
  variations of the first ten"
- The model discovers new territories we haven't named yet
- QA catches duplication at the IDEA level, not just the surface level
- Small, honest observations are allowed to be small — no forced profundity

## Known follow-ups (not done this pass)

- QA script `qa_foldz_post_batch.py` has no territory/novelty grep (semantic
  check can't be regex'd) — the Semantic Novelty Test is a judgment gate run
  by Rachel at review time, comparing against the rolling approved-posts log.
- The `references/batch-generation-pipeline.md` and
  `references/v4-new-territories-run-2026-08-17.md` are historical records of
  v4 runs — left as-is (they document what happened, not current doctrine).
