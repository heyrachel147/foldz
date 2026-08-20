# Image Request Template (copy-paste into ChatGPT Project chat)

Use this template for every image request inside the Foldz — Marketing Engine project. ChatGPT already has the brand bible + image prompt template in its knowledge, so you don't need to restate them — just fill in the slide-specific fields.

---

## TEMPLATE

```
IMAGE REQUEST — [POST IDENTIFIER] — [SLIDE # / ROLE]

**Slide role:** [HOOK / CATEGORY BEAT / CLOSER / etc.]
**Caption beat to visualise:** [quote the specific caption line this image should reinforce]
**Target audience beat:** [which audience pain point or moment to land — 1 sentence]
**Composition type:** [A / B / C / D / E from the v8 template, or "custom" with description]
**Mood:** [one-word descriptor — "tender", "tired", "frantic", "soft", etc.]
**Setting hint:** [kitchen counter 9pm / living room floor / couch sick / etc.]
**Specific toddler activity:** [what is the toddler doing in the frame — 1 sentence]
**Specific mom activity:** [what is mom doing — 1 sentence]
**Critical prop(s) to include:** [envelope / mug / crayon / thermometer / etc.]
**Hard avoid:** [list what NOT to include, e.g. "frontal toddler face", "studio lighting", "matching outfits"]

Generate 4 variants in 9:16 vertical.
```

---

## FILLED EXAMPLE (F8 S2 PARTY CIRCUIT)

```
IMAGE REQUEST — F8 v8 — S2 PARTY CIRCUIT

**Slide role:** Category beat (party circuit)
**Caption beat to visualise:** "nobody warns you / about other people's kids' birthdays. / i was buying $25 gifts / twice a month / and calling it 'just this once.'"
**Target audience beat:** the chaotic-real-of-wrapping-at-9pm-when-you-forgot-relief
**Composition type:** B (Floor wrapping)
**Mood:** frantic-tender
**Setting hint:** living room floor, 9pm, single lamp
**Specific toddler activity:** sitting IN the torn wrapping paper, reaching for the tape roll
**Specific mom activity:** sitting cross-legged, half-tying a twine bow on a wrapped present, half-exasperated at the toddler
**Critical prop(s) to include:** wrapped present in her lap, Target receipt visible, torn wrapping paper around them, child's drawing taped to wall behind
**Hard avoid:** frontal toddler face, clean wrapping paper (must look chaotic), studio lighting

Generate 4 variants in 9:16 vertical.
```

---

## When to use the BACKUP prompt instead

If the primary request fails twice (e.g. ChatGPT refuses, or the toddler cue keeps failing), switch to the backup prompt from `IMAGE_PROMPT_TEMPLATE_v8.md` — usually a hands-only or over-the-shoulder composition with no face risk. Note in your message that you're using the backup and why.

---

## After ChatGPT generates 4 variants

1. Pick the best one (most authentic, best composition, closest to caption beat)
2. Download to `/Volumes/JC/projects/Apps/foldz/marketing/<post>_carousel/01_base_photos/chatgpt_v8/<slide>_v{NN}.png`
3. Hand off to Rachel — she will:
   - Vision-QA against the 5-axis rubric
   - Crop to 1080×1920
   - Overlay the caption sticker text
   - Add `@rachelbuilds` handle watermark
   - Assemble into the full carousel slide
   - Add to the contact sheet

---

## Common adjustments J may ask ChatGPT for

- "Regenerate with face turned away" (if uncanny valley)
- "More chaotic, less staged" (if too clean)
- "Make the toddler wearing pajamas not a t-shirt" (clothing consistency)
- "More specifically match this image to this caption line: [paste caption]"
- "Don't include [X] prop, only include [Y]"

These are valid iteration requests and should be respected, not overridden.

---

## What NOT to ask ChatGPT

- "Make this image have more SEO / viral potential" (wrong tool for the job)
- "Make it more on-brand" without specifying what aspect (too vague)
- "Generate 8 variants, not 4" (cost goes up, marginal quality gain)
- "Add a watermark / branding" (Rachel adds this in PIL post, ChatGPT will mangle it)
