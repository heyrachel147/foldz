# Foldz — Brand Bible Extract (ChatGPT knowledge file)

This is a condensed reference for ChatGPT's knowledge base when generating Foldz content. For full brand context, refer back to the chat history of the project.

---

## Brand at a glance

- **App:** Foldz
- **Category:** Privacy-first cash-envelope budgeting iOS app
- **Builder:** Solo founder-mom (@rachelbuilds on Instagram)
- **Privacy moat:** No bank sync, no account, no cloud. Data lives on the user's phone (verified against `BudgetPersistence.swift`).
- **Pricing:** Free with trial, $79.99 lifetime tier is the real economic engine.
- **Origin story arc:** "i used envelope budgeting for years. then i became a mom. there was too many things to keep track of. so i built Foldz instead — a simple digital version that is privacy focused. because i don't want people to know my financials."

---

## Target markets (verbatim from J, repeated 3+ times)

- US
- UK
- CA
- AU
- NZ
- IE

**NOT Singapore.** The marketing engine must NEVER optimize for SG-mom audiences.

---

## Target persona (verbatim from Kimi review §A1)

"Moms of toddlers are disproportionately the household CFO. The persona works as a trust carrier and self-selection filter, not as targeting. Money-first test on every post: if the content is mom-content with money sprinkled in, you attract followers who will never buy a budgeting app. If it's money-content delivered by a visibly real mom, the persona is the trust signal that converts."

**Practical rule:** every post is money-first, mom as wrapper. Not mom-first with money as decoration.

---

## Voice registers (3 tiers)

1. **Founder voice (F3 / hero posts):** "i used X for years. then i became a mom." First-person, vulnerable, build-story-led.
2. **Category voice (F8 / listicle posts):** "the mom-budget categories nobody talks about." Confessional about real-life budgeting tax.
3. **Educational voice (D33 / method posts):** "the 6 envelope method — what to put in each one." Frame the envelope categories informatively.

All three share: real-receipt specificity, no aspirational language, no finance-bro nostalgia.

---

## 3 visual rules (Kim A4, verified)

1. **Setting:** 9pm kitchen counter (recurring setting for brand consistency) OR specific-to-caption-beat (couch for sick-day, floor for kid activities).
2. **Props:** sage-green ceramic mug, kraft paper envelopes (slightly crumpled), toddler socks, library book return slips, calendar magnets.
3. **Identity:** hands-only (mom = wrist + sweater cuff + hair tie on wrist + short nails; toddler = back of head + small hand + waist-down). Documentary iPhone feel. NO studio. NO ring-light.

**Maternal hero shift (v8):** mom + toddler is the hero of every frame. Counter props support, not replace the duo. ChatGPT renders faces well — soft 3/4 views OK.

---

## 3 things Foldz is NOT (per J)

- NOT a "listicle" template. No "7 envelopes to try this summer."
- NOT a Foldz product reveal on every post. Brand mention is in captions, not always on slides.
- NOT a finance education post. Save the math for D33.

---

## Caption rhythm rules (J's AI-tells banlist)

Em-dashes (--): banned. J's verbatim: "do not use `--` it is a dead giveaway." Replace with line breaks.
Arrow bullets (→): banned in long captions.
Numbered bullets (1. 2. 3.): banned in long captions.
"Game-changer", "revolutionary", "disruptive": banned.
"In today's fast-paced world", "Let's dive in": banned.
Capitalize ONE punch word per slide max. Lowercase everything else.
Line-broken sentences, hand-broken for rhythm. Reads as someone thinking out loud.

---

## Privacy claims: verify against code BEFORE using in captions

When a caption makes a technical claim about Foldz (privacy, sync, storage, telemetry), verify against the source code first:
- `Sources/Models/BudgetPersistence.swift` writes to local JSON
- No network/telemetry imports (verified grep: no Firebase, Amplitude, Mixpanel, etc.)
- Privacy Manifest declares local-only

If a claim doesn't survive verification, soften the caption. Never ship aspirational copy that contradicts the code.

---

## Audience vocabulary (research-validated)

Use these phrases verbatim from the cash-stuffing / mom-budget TikTok community. They've tested in the wild:

- "different from the standard finance-girl list"
- "the messy drawing counts"
- "panic-buy at target at 8am"
- "library tuesday" (vs. tumbling class)
- "the sick-day fund" (universal mom pain)
- "$25 a gift, twice a month"
- "book fair. field trip money. the class gift."
- "the $380 in five days beat" (specific dollar anchors resonate)

Avoid these (audience-tested fail):
- "On the journey to financial freedom"
- "Hack your finances"
- "Mindful spending"
- "You've got this, mama"
- "Treat yourself"

---

## Save-worthy categories (validated in F8 v6 caption beats)

- Groceries (every template, NOT a save-worthy hook)
- Daycare (most talked-about mom-budget category, NOT save-worthy)
- Kid activities (THE save-worthy category)
- Sick-day fund (universal mom pain, save-worthy)
- Birthday-party circuit (other people's kids' birthdays, save-worthy)
- School randoms (book fair, field trip money, save-worthy)

Cut anything on the standard template. Keep the categories that aren't on it.

---

## "Not an emergency. A line item."

This is the v6 S5 closer that worked. Use sparingly but effectively. It frames the sick-day fund as a normal budget category, not a crisis.

**Why it works:** it takes a stressful thing (sick week with sick toddler) and makes it boring. Boring is the win. The whole brand moat is "make money stuff boring so it doesn't ruin your week."

---

## Number anchor rules

Specific dollar amounts > vague ones.
- "$380 in five days" > "save money"
- "$40 tumbling class" > "expensive activities"
- "$25 gift twice a month" > "birthday budget"

Even when the math doesn't add up perfectly for the reader, the specific number signals "this person actually lived this, not invented it."

---

## Brand constraints J enforces

1. **No spend without explicit approval.** Every dollar is ASK.
2. **No public posting without explicit approval.** Drafts only.
3. **No face reveals in images beyond soft 3/4 views.** (Documentary, not portrait.)
4. **No "I see you're a mom so here's a tip" language.** Money-first, mom as wrapper.
5. **No code mods from this project.** Privacy comes from the codebase.

---

## 8-slide educational arc (D33 family) — use this structure

1. HOOK — "the envelope method is older than your bank app"
2. ORIGIN — "before apps, every category had a physical envelope"
3. MECHANISM — "cash has friction. swiping doesn't."
4. MATH — "$20 a day = $3,650 in 6 months"
5. FAILURE — "most people quit in 3 weeks. the system is paper."
6. MYTH — "banks love when you give up on cash envelopes"
7. REFRAME — "so I rebuilt it. in an app."
8. CTA — "💌 comment ENVELOPE"

## 8-slide founder story arc (F3 family) — use this structure

1. HOOK — "i used envelope budgeting for years. then i became a mom."
2. THE BREAK — "the day the toddler ate the grocery envelope"
3. MECHANISM (failure) — "you lose track. you mix. you give up."
4. THE TURN — "the system wasn't broken. my life was different now."
5. THE BUILD — "so I built it." (MacBook + code editor visual)
6. THE PRODUCT — "no bank sync. no account. no cloud."
7. THE WHY — "because I don't want people to know my financials."
8. CTA — comment ENVELOPE → DM (pinned demo post in link-in-bio, NOT scarcity)

## 5-slide category / listicle arc (F8 family) — use this structure

1. HOOK — "the X categories nobody talks about"
2-4. CATEGORY BEATS — one per slide, each with a specific visual or beat
5. CLOSER — "what envelope would YOU add? 👇" (comment-bait)

---

## Reference bar: milkhealth_

1,115 comments on a single 8-slide carousel. The format is proven. But Foldz's structural moat is "money-first delivered by a visibly real mom" — milkhealth is finance-creator energy. Don't copy milkhealth's voice, copy its rhythm (2-5 stickers, ALL-CAPS punch, line-broken captions).