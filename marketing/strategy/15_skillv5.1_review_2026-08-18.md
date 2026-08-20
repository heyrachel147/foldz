# Skill v5.1 Review — J's A/B/C verdicts + the three v5.1 rules (2026-08-18)

Source: J's review of the v5 three-post run (`f10_new3_posts_v5_2026-08-18.md`),
Discord thread 1537857571652903023.

## Verdicts (J's ratings)

| Post | Premise | Recognition | Writing | Foldz fit | Overall | Disposition |
|---|---|---|---|---|---|---|
| A — wrong-size answer / five-second question | 9.5 | 8.4 | 8.8 | 9.6 | 9.0 | **Keeper** → tightened to ~9.5 |
| B — budget as dependent | 8.7 | 8.0 | 7.8 | 8.8 | 8.2 | **Rebuild** around maintenance-backlog |
| C — debate with yourself | 7.2 | 6.8 | 8.4 | 9.0 | 7.5 | **Rejected** — not rescued |

## What v5 got right (J)

1. **Semantic diversity improved.** A = question/tool mismatch. B =
   budgeting-system maintenance burden. C = confidence in self-maintained
   information. Substantially more distinct than the 50-post clusters. The
   generalization work helped.
2. **Post A is the proof.** "My money question is tiny. My budgeting system
   gives me a big task in response." Deeply Foldz-shaped, not another
   working-memory story with different props. "Five-second question" is
   strong positioning language — bigger than the individual post.

## What v5 still got wrong (J) → encoded as v5.1

### 1. Thesis overproduction → v5.1 rule: DO NOT REQUIRE A THESIS SENTENCE

All three posts carried a polished abstract insight line:
- A: "The size of the question and the size of the answer never matched."
- B: "A budget that needs more from me than it gives back becomes one more dependent."
- C: "The exhausting part of a small purchase is not the money. It is negotiating with my own estimate."

You can see the model asking "what is my shareable insight sentence?" — that's
not what we want. Sometimes there is a beautiful line; sometimes the insight
should simply emerge from the story.

**Encoded:** a post needs an insight, not necessarily a sentence that
summarizes it. Before keeping a thesis line, ask whether it reveals something
the preceding slides haven't already made clear. If it merely summarizes them
elegantly, delete it. (SKILL.md §One insight + G13; tight brief V5.1 block.)

### 2. Plausible vs observed → v5.1 rule: LOGICAL NOVELTY IS NOT AUDIENCE TRUTH

C was generated logically (mental tracking → tracking uncertainty → distrust →
hesitation → Foldz), not discovered from audience life. Coherent,
product-relevant, different — and invented. "Do moms actually stand at
registers thinking 'did I count gas twice?'" No evidence.

**Encoded:** the more psychologically specific the proposed insight, the more
evidence it requires. P1 scores 2 only on observed evidence; score 1 means
find evidence or reject. Do not derive a human behaviour merely because it
creates an elegant path to Foldz. (SKILL.md §LOGICAL NOVELTY gate, before the
P rubric.)

### 3. Caption/shareable overproduction → v5.1 workflow: TWO-PASS + OPTIONAL SHAREABLE LINE

Generating short caption + long caption + shareable line + CTA at the same
time as concept forced the model to manufacture quotable language in every
field.

**Encoded:** Pass 1 = nine slides only. Evaluate premise + recognition +
progression. Pass 2 = only after the post passes, generate caption + CTA from
the approved post. Shareable line: no longer a required field — keep it only
if the post naturally contains one (quote it); else omit. (SKILL.md §PROCESS
3b + POST ARCHITECTURE item 9; `templates/caption_brief_post.txt`.)

## J's Post-A corrections applied

1. **Kill the over-clever thesis.** "The size of the question and the size
   of the answer never matched" sounds like a strategist explaining after
   the fact. The plain version is better: "I only had a five-second
   question." → S6 now reads: "I wasn't avoiding the budget. I was avoiding
   the homework."
2. **Fix S8 product truth.** She hasn't purchased yet when she's deciding.
   Old: "I enter the purchase myself. One envelope, one number, no report to
   study." (muddled mechanics for rhythm). New sequence: open Foldz → see
   what's left → decide → spend → enter amount. S8: "I check before I
   decide. After I pay, I type the amount in. That's it."
3. **Cut feature explanation from long caption.** "No bank connection, no
   account to manage, no report waiting for analysis" converts an elegant
   post into a feature explanation. The story already demonstrated the
   value — trust it.

## J's Post-B corrections applied

1. **Kill the dependent metaphor hammering** (7 uses across the draft).
   Rebuild around: "I don't mind having a budget. I mind having to maintain
   a budgeting system." / "The money wasn't the chore. Keeping the budget up
   to date was."
2. **Show the ritual:** receipt sorting, reconciliation, categories,
   spreadsheet backlog — without turning the budget into a Tamagotchi.
3. **Preserve:** "I dread the reconciliation. Not the money. The ritual."
4. **Fix the false claim.** "It works while I am not looking" is not true —
   Foldz requires manual entry. The real advantage: input happens in tiny
   moments instead of accumulated homework. New S8: "I still maintain the
   budget. I just don't save all the maintenance for later." — honest and
   more differentiated.

## Post C — the rejection is a feature

J: "I'd reject C rather than rewrite it. That's actually a sign of a
healthier system. We don't need to rescue every generated premise."

C's rejection is the first documented observed-vs-invented kill in the
pipeline. Rejection reason: no audience evidence for the register re-audit
behaviour; underlying truth too close to Post B's; mechanism not
mom-specific. Alternate premise directions recorded in the deliverable
(`f10_v5.1_posts_2026-08-18.md`) — both flagged for P1 evidence.

## J's meta-instruction

"I'd resist adding lots more rules. The next refinement should mainly stop
Hermes from over-explaining the good ideas it finds."

v5.1 therefore adds exactly two rules (no required thesis sentence; logical
novelty ≠ audience truth) + one workflow change (two-pass + optional
shareable line). Nothing else.

## Files

- Deliverable: `10_posts_queue/f10_story_series/f10_v5.1_posts_2026-08-18.md`
- Skill: `~/.hermes/skills/social-media/foldz-post-writing/SKILL.md` (v5.1)
- Briefs: `templates/tight_brief_post.txt` (Pass 1, slides only) +
  `templates/caption_brief_post.txt` (Pass 2, captions)
- Prior: `14_skillv5_review_2026-08-18.md` (v5 genesis)
