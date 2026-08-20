# Foldz Content Operating System v1 — Rachel's Review (2026-08-13)

Vetting pass per `strategy-doc-review-checklist.md`. J asked "what do you think".
Verdict up top, then P0/P1/P2, then decisions needed.

---

## VERDICT

**Good bones, one blocking contradiction, three P1s.** The North Star funnel,
the "can I still spend this?" positioning, the trigger library and the 30-day
test calendar are genuinely strong. But the Primary Content Machine section
**re-introduces the exact "one template for every post" structure J spent two
rounds (v5→v6→v7) killing** — the doc literally says "Everything else stays
structurally identical" (line 71). That line contradicts J's own locked v6 rule
2 ("the reader should never learn the Foldz-post formula") and the v7 reset
("each post should feel like it came from a genuinely different thought on a
genuinely different day").

This is fixable in one paragraph. The OS becomes source-of-truth once P0-1 is
patched and J answers the decisions at the end.

---

## P0 (blocking — patch before this doc becomes source of truth)

### P0-1. "Everything else stays structurally identical" = the template trap, in writing

The Primary Content Machine formula (S1 hook → S2-4 story → S5 realisation →
S6-8 Foldz → S9 CTA) is the v5 recognition template. J's v6 feedback explicitly
banned it: *"The reader shouldn't learn the Foldz-post formula... vary not just
the story type, but the conversion architecture. Sometimes Foldz can appear on
S4. Sometimes Foldz is in S1. Sometimes don't have a hypothetical solution at
all. Sometimes show the old behaviour versus new behaviour. Sometimes the entire
post can be a list of recognisable moments with Foldz only as the punchline."*

And v7: *"I would actually remove half the rules... make each post feel like it
came from a genuinely different thought on a genuinely different day."*

**Fix:** keep the *job* of the machine (tension → story → realisation → Foldz →
CTA), but strike "only three things change / everything else stays structurally
identical." Replace with: **the arc is constant; the architecture varies.** Foldz
appears on S1, S4, S6, S7 or the final slide depending on the concept. At most
one post in five uses the hypothetical "what if..." turn. The trigger library
stays as the raw material; the skeleton is one worked example, NOT the template.

### P0-2. The "realisation" example is an A-line, not a B-line

The example S5: *"I wasn't asking how much money we had. I was asking how much
grocery money was left."* — that is a "that's a good way of putting it" line,
which is exactly what J flagged in v7. The bank balance line from v7 POST 1 is
the right register: *"The number is answering a question I did not ask."*

**Fix:** add a note to the formula: realisation lines must sound like the
customer's own thought, not a positioning statement. Prefer the raw-line bank
(`f10_raw_language_bank_v72.md`) for realisations.

### P0-3. Machine A calendar duplicates v5/v6/v7 posts already in the queue

Days 1-18 include "Bank balance confusion" (v7 POST 1), "Grocery money" (v7
POST 5 territory), "Ran out of milk", "Fun budget" (v4 POST 2). The calendar
doesn't dedupe against the existing queue (`10_posts_queue/f10_story_series/`).
Publishing a near-duplicate of an already-shipped post wastes a test slot.

**Fix:** before Day 1, diff the calendar against the existing queue and mark
each slot as NEW or REPLACED.

---

## P1 (within two weeks)

### P1-1. "Downloads (North Star)" needs a reality check on attribution
The doc acknowledges downloads can't be attributed precisely from organic
social — correct. But then it ranks Profile visits as the #2 KPI and says "a
post with fewer views but more profile visits is better." That's the right
proxy IF the account's profile → link-in-bio → App Store path is clean. Verify
the bio link is a single tracked destination (e.g. `foldz.app` short link +
App Analytics/App Store Connect referrer), otherwise profile-visit data will
be noisy. Also: the trigger library should map each post to which KPI it's
optimising (views vs saves vs profile visits) — a recognition post optimises
saves, a conversion post optimises profile visits, and they shouldn't be
ranked on the same scale.

### P1-2. "Comment ENVELOPE" CTA appears 4x in the doc but not in the formula
D4 is locked: comment-keyword → DM delivers the App Store link. The Primary
Content Machine example says "S9 App Store CTA" without specifying the
ENVELOPE keyword mechanic. The formula section should name it explicitly or
every generated post will drift to "link in bio."

### P1-3. No mention of the approval gate (D6)
Nothing in the doc says drafts go to J before publishing. D6 is locked:
no publish without J approval. The OS should state the workflow explicitly
(brief → J approve → image → J approve → publish) or it will read as a
green light to auto-publish.

### P1-4. "mum" house-style inconsistency
Line ~27 ("A mum who notices...") uses "mum" — house style is "mom" (D1).
Also "TJ wanted another snack" (Support Machine 2 example) — D5: book
first-person stories are illustrative, not claimed real memories. If "TJ" is
presented as Rachel's actual child, that's a founder-I grounding issue (rule
3 from v6: never invent specific autobiographical events). Either frame as
illustrative ("a kid wanted another snack") or confirm TJ is a real,
named child Rachel is OK publishing about.

### P1-5. The 80/10/10 split vs the pillar mix
The master bible pillar mix is recognition 30-35%, friction 20-25%, small
wins 15-20%, builder 10-15%, product 10-15%, experiments 5-10%. The OS's
80% Primary Content Machine is a good *conversion* engine, but if 80% of the
feed is machine-A carousels ending in a CTA, it will feel sales-led — the
exact failure J corrected in F10 v1→v2 ("story-led, not sales-led"). Fix:
keep the machine split as a *testing* split (which machine performs), but
publish in the pillar mix. Don't let the 80% machine become 80% of the feed.

### P1-6. Trigger library lacks the "fewer categories" and "no bank sync" territories
The strongest Foldz-specific triggers from v7.1 (fewer categories; don't make
me connect my bank; cash envelopes that don't travel) are missing. The
library has groceries/eating-out/kids/mental-load but not the product's most
ownable truths. Add them.

---

## P2 (nice to have)

### P2-1. Success criteria should be falsifiable
"After 30 posts, rank every post... the winning machine stays, losing
machines retired" — with 30 posts split across 3 machines (~24/3/3 per
machine), that's a small sample per machine. A machine shouldn't be retired
on 3 data points. Suggest: run the 30-day calendar, then rank, but treat
machine retirement as a hypothesis, not a verdict, until each machine has
≥10 posts.

### P2-2. No mention of the image pipeline
The OS is copy-only. @rachelbuilds carousels need image generation (ChatGPT
project / KIE / ComfyUI). The OS should reference the image template system
(`chatgpt_project/`) or the production layer will stall.

### P2-3. No post-brief template
D4/D6 require post briefs with approval_status + comment-keyword fields.
The OS should define the brief template (or point to it) so every machine
output carries the same metadata.

---

## What to KEEP (this is good)

- **North Star funnel + "fewer views but more profile visits is better"** —
  correct for a downloads objective, correct priority order.
- **"Can I still spend this?"** — the cleanest articulation of Foldz's
  pre-spend positioning yet. This is the product truth, not a tagline.
- **Founder positioning** — "a mum who notices tiny frustrations and builds
  simple apps" — matches the account premise and D5.
- **Trigger library** — genuinely strong raw-language material (groceries /
  eating out / kids / mental load). This is the complaint-mine v7 asked for.
- **30-day testing calendar** — the right instinct: test machines against
  each other, kill losers, double down on winners. Just fix P2-1 (sample size)
  and P0-3 (dedupe vs queue).
- **"Do not optimise for follower count"** — correct.

---

## Decisions needed from J

1. **P0-1:** Accept the patch — keep the arc, vary the architecture (my
   recommendation) — or do you actually want a strict formula for the 80%
   machine? (Your v6/v7 feedback says the former; the doc says the latter.
   These contradict.)
2. **P1-4:** Is "TJ" a real child Rachel publishes about, or should founder
   observations stay illustrative?
3. **P1-5:** Is the 80% machine a *testing* split (my read) or do you want 80%
   of the actual feed to be conversion posts?
4. **P1-2/P1-3:** Confirm the OS should encode comment-ENVELOPE + the J
   approval gate as hard steps.

## Files
- This review: `strategy/09_content_os_v1_review.md`
- The draft OS (copied from your upload): `strategy/08_content_os_v1_draft.md`
