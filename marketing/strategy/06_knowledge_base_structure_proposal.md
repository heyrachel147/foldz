After everything we’ve built, I actually think the documentation should stay lean. The temptation is to create 30 Markdown files, but that makes maintenance difficult and increases the risk of contradictions.

I’d recommend this as the final knowledge base for Hermes.

⸻

Root

marketing/
│
├── README.md
├── AGENTS.md
├── DECISION_LOG.md
│
├── brand/
├── apps/
├── operations/
├── templates/
├── content/
└── research/

⸻

1. README.md ✅ (Required)

Purpose:

The entry point.

Explains:

* what this workspace is
* philosophy
* folder structure
* source hierarchy
* workflow
* long-term learning loop

Think of it as the owner’s manual.

⸻

2. AGENTS.md ✅ (Required)

Purpose:

Tells Hermes how to behave.

Not marketing strategy.

Instead:

* when to activate this workspace
* which documents to read
* document priority
* workflow
* QA
* what it is allowed to update
* what requires approval

Very short.

⸻

3. DECISION_LOG.md ✅ (Required)

Purpose:

Institutional memory.

Every important decision gets logged.

Example:

2026-08-11
Decision
Single creator account.
Reason
Audience follows creator,
not individual apps.
Evidence
...
Status
Active

This becomes incredibly valuable after six months.

⸻

brand/

⸻

4. MASTER_ACCOUNT_BIBLE.md ✅

The constitution.

Contains

* positioning
* audience
* philosophy
* voice
* language
* hooks
* visual identity
* QA
* content system
* international positioning

Changes rarely.

⸻

5. AUDIENCE_LANGUAGE_RESEARCH.md ✅

Contains

* Reddit research
* phrase bank
* emotional territory
* vocabulary
* sentence structures
* audience psychology

Pure research.

No strategy.

⸻

apps/

Each app owns its own folder.

Example:

apps/
foldz/
    FOLDZ_BOOK.md
    PRODUCT_TRUTH.md
    CURRENT_STATUS.md
    assets/

⸻

6. FOLDZ_BOOK.md ✅

Already exists.

Contains

* positioning
* messaging
* customer
* objections
* creative direction
* conversion
* examples

⸻

7. PRODUCT_TRUTH.md ⭐

I think this is missing.

Purpose:

Facts only.

No marketing.

Example

Platforms
iOS
Features
...
Limitations
...
Premium
...
Pricing
...
Claims allowed
...
Claims NOT allowed
...

This prevents hallucinations.

⸻

8. CURRENT_STATUS.md ⭐

Very short.

Only contains today’s reality.

Example

Current priority
Acquire US users
Latest version
...
Known bugs
...
Upcoming release
...
Things not live yet
...

This changes frequently.

⸻

operations/

⸻

9. CURRENT_PRIORITIES.md ⭐

Probably the most important operational file.

Contains

Current objectives
Current products
Current experiments
Content weighting
Publishing schedule
Target countries
KPIs
Current launch

Changes every month.

⸻

10. CONTENT_WORKFLOW.md ⭐

Step-by-step operating procedure.

Research
↓
Planning
↓
Brief
↓
Writing
↓
Image
↓
QA
↓
Publish
↓
Review
↓
Performance
↓
Learning

Hermes follows this every time.

⸻

11. PERFORMANCE_LEARNING.md ⭐

Contains accumulated learnings.

Example

Hooks beginning
"I just want..."
perform better.
Recognition
> Product
for cold audiences.
Concrete grocery situations
outperform generic budgeting.
etc

This grows forever.

⸻

12. CONTENT_CALENDAR.md

Only if you want Hermes managing publishing.

Otherwise optional.

⸻

templates/

⸻

13. POST_BRIEF.md

Standard input.

⸻

14. POST_OUTPUT.md

Defines exactly how Hermes should return posts.

For example

Hook
Slides
Caption
CTA
Visual Brief
Reasoning

⸻

15. CREATIVE_BRIEF.md

Image generation template.

⸻

16. PERFORMANCE_REVIEW.md

Template for analysing results.

⸻

content/

No documents.

Just folders.

ideas/
planned/
production/
published/
rejected/

⸻

research/

Again mostly folders.

audience/
competitors/
experiments/
monthly/

⸻

What I would NOT create

I wouldn’t split the Master Bible into separate documents like

VOICE.md
HOOKS.md
VISUALS.md
CONTENT_PILLARS.md
POSITIONING.md
CTA.md

Those all belong inside the Bible.

Otherwise you’ll constantly have conflicting information.

⸻

The complete document list

Root

* ✅ README.md
* ✅ AGENTS.md
* ✅ DECISION_LOG.md

⸻

brand

* ✅ MASTER_ACCOUNT_BIBLE.md
* ✅ AUDIENCE_LANGUAGE_RESEARCH.md

⸻

apps/foldz

* ✅ FOLDZ_BOOK.md
* ⭐ PRODUCT_TRUTH.md
* ⭐ CURRENT_STATUS.md

⸻

operations

* ⭐ CURRENT_PRIORITIES.md
* ⭐ CONTENT_WORKFLOW.md
* ⭐ PERFORMANCE_LEARNING.md
* optional CONTENT_CALENDAR.md

⸻

templates

* ⭐ POST_BRIEF.md
* ⭐ POST_OUTPUT.md
* ⭐ CREATIVE_BRIEF.md
* ⭐ PERFORMANCE_REVIEW.md

⸻

I would actually add one final document

This is the one I think will make Hermes significantly better over time:

LESSONS.md

Unlike PERFORMANCE_LEARNING.md, which is mostly quantitative (“this hook performed better”), LESSONS.md captures enduring strategic insights.

For example:

# Lessons
## 2026-08
Cold audiences need to understand that Foldz is an app.
Showing the App Store earlier improved profile visits.
---
## 2026-09
Recognition posts generated more downstream downloads than direct feature posts.
Do not optimise for immediate CTR alone.
---
## 2026-10
Singapore-specific settings increased authenticity without reducing US engagement, provided the emotional problem remained universal.

Think of it as the wisdom extracted from the raw data. Over time, it becomes one of the most valuable files in the workspace because it prevents the team—human or AI—from repeating experiments you’ve already run.

One suggestion I’d make before you invest time creating every file: don’t write all of the operational documents manually. The Master Account Bible and Audience Language Research are your long-lived strategic assets. The remaining files (AGENTS.md, README.md, CONTENT_WORKFLOW.md, CURRENT_PRIORITIES.md, templates, etc.) are much shorter and can be generated systematically from the architecture we’ve already defined. That will keep the entire workspace consistent and much easier to maintain.