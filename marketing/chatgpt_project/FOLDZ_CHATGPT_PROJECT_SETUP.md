# Foldz — ChatGPT Project Setup

**Date:** 2026-07-31
**Author:** Rachel
**Goal:** Stand up a persistent ChatGPT Project that holds the full Foldz brand + marketing context, so every fresh chat inside the project can do 3 jobs without re-explaining anything:
1. Generate mom-toddler hero images (4 variants per request)
2. Write or QA captions in the milkhealth rhythm with the v6 mom-research voice
3. Rate slideshows against the comparison contact sheet

**Time to set up:** ~10 minutes. One-time only.

---

## Step 1 — Create the Project

1. Open ChatGPT Plus
2. Sidebar → **New Project** (or use https://chatgpt.com/?model=gpt-4o/projects)
3. Name: **Foldz — Marketing Engine**
4. Default model: **gpt-4o** (or gpt-4.1 if available, for vision rating tasks)
5. Skip the project icon for now — can add later

**Important:** DO NOT use the regular chat. The Project is a separate workspace that holds persistent context across every conversation. If you use plain chats, you lose all the knowledge files between sessions.

---

## Step 2 — Paste the Custom Instructions

1. In the new project, click the **project name** at the top to open the settings panel
2. Click **Custom instructions**
3. Paste the content of `PROJECT_CUSTOM_INSTRUCTIONS.md` (in the same folder as this file) into the "How should the AI respond?" field
4. Leave the user-side prompt empty (we'll use request templates instead)
5. Save

**What this does:** every conversation you open inside this project starts with the full brand context, target audience, image rules, caption rules, and AI-tells to avoid. You don't need to re-explain "we're a privacy-first budgeting app for US/UK/AU moms" — ChatGPT already knows.

---

## Step 3 — Upload Knowledge Files

1. In the project settings, find **Knowledge** (also called "Project files")
2. Upload these 4 files (in this order — the system prompt references them by name):
   - `BRAND_BIBLE_EXTRACT.md` — the brand identity + voice rules
   - `IMAGE_PROMPT_TEMPLATE_v8.md` — the master mom-toddler hero image prompt with negative constraints
   - `CAPTION_STYLE_GUIDE_v6.md` — the milkhealth rhythm + v6 mom-research voice rules
   - `RATING_RUBRIC.md` — the 5-axis evaluation rubric for contact sheets
3. Wait for the file processing to finish (1-2 min each)

**What this does:** ChatGPT can pull from these files mid-conversation. Useful when you ask "rewrite this caption in the milkhealth style" — it references the style guide automatically.

---

## Step 4 — Test the Project

Start a new conversation in the project. Type:
> "Hello, confirm you have access to the Foldz brand bible, the v8 image prompt template, the caption style guide, and the rating rubric."

ChatGPT should respond confirming it has access to all 4. If it says it doesn't, the knowledge files didn't upload correctly — re-upload.

---

## Step 5 — Use the Request Templates

Three templates in this folder, each one a copy-paste starter for the common tasks:

1. **`REQUEST_IMAGE.md`** — paste into the chat, fill in the slide # and target audience beat, get 4 image variants
2. **`REQUEST_CAPTION.md`** — paste in, attach existing caption draft, get a rewrite or QA
3. **`REQUEST_RATING.md`** — paste in, attach comparison contact sheet, get a 5-axis scorecard

All 3 are designed so J never has to re-state the brand context. The Project already knows.

---

## Step 6 — Optional but Recommended

- **Star the Project** so it stays at the top of the sidebar
- **Pin a test conversation** that worked well, so future sessions have a reference conversation to start from
- **Add a project description** in one sentence: "Brand + image + caption + rating context for Foldz, the privacy-first cash-envelope budgeting app by @rachelbuilds."

---

## File bundle (all in this folder)

| File | Purpose |
|---|---|
| `FOLDZ_CHATGPT_PROJECT_SETUP.md` | This file — step-by-step setup |
| `PROJECT_CUSTOM_INSTRUCTIONS.md` | Paste into Project settings |
| `BRAND_BIBLE_EXTRACT.md` | Upload to Project knowledge |
| `IMAGE_PROMPT_TEMPLATE_v8.md` | Upload to Project knowledge |
| `CAPTION_STYLE_GUIDE_v6.md` | Upload to Project knowledge |
| `RATING_RUBRIC.md` | Upload to Project knowledge |
| `REQUEST_IMAGE.md` | Copy-paste template for image requests |
| `REQUEST_CAPTION.md` | Copy-paste template for caption requests |
| `REQUEST_RATING.md` | Copy-paste template for rating contact sheets |

Total setup time: ~10 min. Reusable for every future Foldz carousel (not just F8).

---

## Common pitfalls (learned the hard way)

1. **Don't use plain chats.** Plain chats don't carry Project knowledge between sessions. Always start a new chat INSIDE the project.
2. **Don't forget to attach the contact sheet image** when requesting a rating. ChatGPT vision needs to see the actual contact sheet, not a description. The REQUEST_RATING template explicitly walks you through this.
3. **Don't ask ChatGPT to "make it more real."** That's not actionable. Use REQUEST_IMAGE with the v8 template, which bakes in "documentary, no stock, no studio" rules. Specific instructions beat vague nudges.
4. **Don't paste long caption history into a chat.** The Project already has the v6 captions doc. Reference "the v6 captions for F8" and ChatGPT will find it. Saves tokens.
5. **When ChatGPT hallucinates a "Mom" persona that doesn't match Foldz** (gives corporate-marketing voice), point it at the BRAND_BIBLE_EXTRACT and ask for a re-do. It usually self-corrects.

---

## When to NOT use the Project

- General questions about budgeting, marketing theory, etc. — use plain ChatGPT
- Anything that requires current web access (the Project can browse but plain chats are usually faster)
- One-off questions unrelated to Foldz brand — Project will bias responses toward Foldz context even when not useful

---

## Maintenance

Once a quarter (or after a big campaign like the 10-post K3 pack), update:
- `IMAGE_PROMPT_TEMPLATE_v8.md` if the visual style evolves (currently 9pm kitchen / sage-mug / kraft-envelope world with mom-toddler hero)
- `CAPTION_STYLE_GUIDE_v6.md` if new AI-tells get caught (e.g. new em-dash rules, new rhythm patterns)
- `BRAND_BIBLE_EXTRACT.md` if target markets or pricing changes

Re-upload updated knowledge files. ChatGPT will pick up the new content on the next conversation.