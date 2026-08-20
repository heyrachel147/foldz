# Foldz — "Motherhood" Carousel (F9): ChatGPT Image Prompts
**Source:** J's contact sheet (9 panels) — `01_split_previews/slide_01..09.png`
**Goal:** Regenerate each slide at full 9:16 resolution following the contact sheet closely.
**Workflow:** Open 9 ChatGPT Plus tabs in parallel → paste one prompt per tab → generate 4 variants per slide → save best to `02_base_photos/chatgpt_v8/` → Rachel assembles text overlay + final slides.

**IMPORTANT — what we generate vs what we composite:**
- ChatGPT generates the **base photo only** (NO text — AI text rendering is unreliable, and the v8 template forbids it).
- The cream/beige text boxes + captions from the contact sheet are **composited by Rachel in assembly** (PIL), exactly matching the sheet's wording.
- The "1/9" carousel indicator in the sheet's top-right is an Instagram artifact — **drop it on final slides**.
- Slide 8's Foldz app screen: base photo = hand holding phone in kitchen/fridge setting; the actual Foldz UI is composited from the real app screenshot in assembly (per v8: "Product UI screenshots (build in source)").

---

## Universal prompt component (prepend to every prompt)

```
Photorealistic lifestyle photograph, 9:16 vertical aspect ratio.
Warm natural lighting (window daylight or soft lamp glow, no flash).
Muted earth-tone palette: cream, kraft brown, soft tan, sage green accents.
Shot on iPhone 15 Pro, natural grain, no studio lighting, no stock-photo polish.
Natural documentary-style family moment. Real-life lived-in chaos: a toy on the
floor, a cup left out, slightly messy counter. NOT a styled interior shot.
Faces are allowed and encouraged — soft 3/4 views, looking at the activity,
NOT direct eye contact with camera. No matching outfits, no coordinated styling.
```

## Universal negative constraints (append to every prompt)

```
NO text, NO letters, NO words, NO watermark, NO logos, NO readable currency,
NO readable phone screens, NO AI-generated looking faces, NO plastic-looking
textures, NO studio lighting. NO people facing camera. Photo should look like
a real iPhone shot at home, NOT a stock photo.
```

---

## Slide 1 — Hook (toddler on quilt, playroom)

```
Scene: A toddler (about 18 months) sits on a soft white quilted muslin blanket
on a wooden floor, playing with small toys. Behind them: a tall warm-toned
wooden bookshelf packed with books, a trailing green houseplant, two framed
prints on the wall, two woven wicker baskets on the floor (one holding papers),
a small wooden ride-on push toy, a few children's picture books scattered on a
muted patterned rug. A bright window streams natural daylight from the right.
Toddler wears a plain white sleeveless top with a tiny fruit print, dark hair,
looking down at the toy in their hands. Warm, lived-in, bright morning feel.
```

Overlay text (composited in assembly):
> Motherhood did not make me bad at budgeting. It changed what "easy" had to look like.

Backup if the toddler's face reads uncanny: "regenerate with toddler facing away from camera, looking down at the toy, only the back of the head visible."

---

## Slide 2 — Before: the old ritual (coffee + notebook at the table)

```
Scene: Top-down or 45-degree close-up of a speckled grey terrazzo kitchen
counter. A white ceramic mug of light-brown coffee (Nespresso-style capsule
logo on the pod, not readable) sits next to an open spiral notebook with a
handwritten budget list — illegible scribbles with small numbers, a black pen
resting on the page, a folded receipt partially visible under the notebook.
Soft morning light from a window. Quiet, calm, pre-kid stillness.
```

Overlay text (composited in assembly):
> Before my son, budgeting meant making a coffee, sitting at the table and giving the numbers my full attention. I never thought an uninterrupted hour was something I would one day miss.

Note: the handwritten list must stay illegible (v8 rule). The sheet shows "Owes, Groceries, Skin + amounts" — we cannot reliably regenerate readable handwriting; scribbles are correct.

Backup: "tighter crop, just the notebook page and the mug, counter fills the frame."

---

## Slide 3 — Envelope budgeting (paper envelope "Groceries $120")

```
Scene: Close-up on a warm wooden table surface. A kraft-brown paper envelope
lies open with handwritten marker scribbles on it (illegible, but the envelope
is clearly labeled), next to several crumpled and flat receipts and a black
pen. One receipt partially visible. Warm lamp or window light, shallow depth
of field, the envelope is the hero of the frame.
```

Overlay text (composited in assembly):
> I loved envelope budgeting because the money felt settled before I spent it. Groceries had a limit. Fun had a limit. I could look inside an envelope and know exactly what was left.

Note: the sheet's envelope says "Groceries $120" in marker — since marker text is hard for AI, keep it illegible or ask: "regenerate with the envelope blank — text will be added later." Assembly can add the "Groceries $120" label.

---

## Slide 4 — The new reality (bottles in the drying rack)

```
Scene: Close-up at a kitchen sink. A woman's arm reaches in to place white and
green baby bottles into a black wire dish-drying rack; a white colander and
assorted kitchen items sit nearby. Evening kitchen light, slightly dim, warm.
Only the arm and hands visible — no face. The bottles are the hero.
```

Overlay text (composited in assembly):
> Then my son came along, and the quiet part of the evening was already spoken for. Bottles. Laundry. Tomorrow's bag. The missing cup he suddenly needed again. By the time the house was still, my brain was not.

---

## Slide 5 — The receipt that never made it (tote bag)

```
Scene: A beige/cream fabric tote bag on a kitchen counter or table. A long
supermarket receipt (Coles-style, illegible print) sticks out of the bag next
to a green-capped sports drink bottle and a few groceries. Slightly messy,
lived-in. Warm natural light. No faces.
```

Overlay text (composited in assembly):
> I kept telling myself I would update the envelopes later. After the groceries. After bedtime. After I cleared the kitchen. Sometimes I remembered. Most of the time, the receipt stayed in my bag.

---

## Slide 6 — The guilt spiral (laptop spreadsheet, teddy bear)

```
Scene: Dim warm evening light. A laptop open to a spreadsheet — columns of
numbers only, NO readable words, just data cells. Next to the laptop on the
desk: a small brown teddy bear plush toy and a mug. The scene reads "9pm,
exhausted, trying to make the numbers work." Slightly moody but warm.
```

Overlay text (composited in assembly):
> For a long time, I thought the problem was me. Maybe I needed more discipline. Maybe I was not organised enough. Maybe responsible people simply made the time.

---

## Slide 7 — Two free hands don't exist (dad + toddler at the supermarket)

```
Scene: A man in a grey t-shirt and black shorts holds a small toddler on his
hip in a bright supermarket aisle (Woolworths/Coles-style, colourful grocery
branding blurred in the background — no readable logos). The toddler faces
away from camera or looks at the shelves. Documentary, candid. Both are real
people, not models. Warm store lighting.
```

Overlay text (composited in assembly):
> But my system expected two free hands, a quiet table, and a version of my life that no longer existed. The method had not failed. The format had.

Backup: "over-the-shoulder from behind the dad — toddler on his hip, shelves in front, no faces visible."

---

## Slide 8 — The pivot (hand holding phone, fridge background)

```
Scene: A woman's hand holding a smartphone in a home kitchen, a refrigerator
and kitchen background softly blurred behind. The phone screen is BLANK or a
neutral gradient — the Foldz app UI will be composited over it in assembly.
Evening kitchen light. Hand has a hair tie on the wrist (authentic mom
detail). No face, no readable screen.
```

Overlay text (composited in assembly):
> Easy now meant one hand, a few seconds and one clear number. I still wanted to decide what our money was for. I still wanted to see what was left. I just needed the envelopes somewhere I could actually reach them.

Assembly note: composite the real Foldz screen showing "Groceries — $46.50 Remaining / Spent $72.50 of $120.00 / Coles −$42.95 · Woolworths −$18.45 · Aldi −$12.20 / + Add transaction" to match the contact sheet.

---

## Slide 9 — CTA (toddler at the glass door)

```
Scene: A toddler in a white shirt with small red patterns stands at a glass
sliding door with a diamond-patterned security screen, looking outside through
the mesh — seen from behind or a soft 3/4 side view. In the foreground: a
beige/cream tote bag with a hand reaching into it, black shoes on the floor.
Bright daylight from the glass door. Warm, hopeful ending feel.
```

Overlay text (composited in assembly):
> That became Foldz. I set an amount for each envelope, like Groceries, Fun or Kids. When I spend, I draw it down and see exactly what is left. Same envelope budgeting idea. Just on my phone. Foldz is available on the App Store. Search "Foldz" to try it.

---

## Generation checklist
1. One tab per slide, paste the prompt (universal + scene + negative).
2. Generate 4 variants per slide.
3. Save best to `02_base_photos/chatgpt_v8/<slide>_v{NN}.png` (full res, no text).
4. If a prop is missing (envelope, bottles, teddy bear, tote), regenerate with the prop emphasized.
5. If faces look uncanny: "regenerate with the face turned away, looking at the activity."
6. Hand off to Rachel for text overlay + assembly into final 9 slides matching the contact sheet.
