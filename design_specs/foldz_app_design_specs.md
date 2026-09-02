# Foldz — Mascot Animation & Reuse Instructions for Hermes

## Objective

Do **not** construct mascot animations from separate PNG body parts, and do **not** use GIF as the primary animation format.

The production workflow is:

1. Use one approved, finished Foldz illustration as the **image-to-video starting frame**.
2. Generate a short, subtle video from that image.
3. Export the approved animation as a small app-ready video asset.
4. Play that video in the relevant SwiftUI screen.
5. Reuse the same animation wherever the same visual meaning appears.

This avoids the alignment and consistency problems caused by separately animating eyes, hands, envelopes, etc.

---

# 1. Required Animation Library

We only need **4 unique animations** for the current Foldz app.

The existing **Starting Point / peeking into envelope** animation should also be reused for the main-app empty state.

Therefore, **do not create a separate `empty_state` mascot animation.**

| Animation | Master Reference | Primary Use | Reuse |
|---|---|---|---|
| `mascot_peek` | Onboarding 1 — Your starting point | Onboarding 1 | Main app: No envelopes yet |
| `mascot_assign` | Onboarding 2 — Give it a home | Onboarding 2 | Future envelope-allocation education if needed |
| `mascot_rhythm` | Onboarding 3 — Your rhythm | Onboarding 3 | Rhythm/settings illustration if needed |
| `mascot_ready` | Onboarding 4 — All set | Onboarding 4 | Rare major setup/completion states |

**TOTAL UNIQUE IMAGE-TO-VIDEO GENERATIONS: 4**

---

# 2. Reuse Frame 1 for the Empty State

Do **not** create another illustration for:

> No envelopes yet

Reuse:

`mascot_peek`

This works because the mascot is already looking curiously into an open, apparently empty envelope.

The **SwiftUI copy changes**, not the mascot artwork.

## Onboarding 1

### Headline

**Know what's left before you spend.**

### Supporting copy

Start with the money you're budgeting.

---

## Main App Empty State

### Headline

**No envelopes yet**

### Supporting copy

Create your first envelope to start giving your money a place.

### CTA

**Create your first envelope**

Use exactly the same `mascot_peek` animation.

This creates a useful visual callback to onboarding rather than introducing another mascot scene.

---

# 3. Animation 1 — `mascot_peek`

## Reference

Onboarding 1:

**Your starting point**

Mascot is behind the open kraft envelope, looking inside.

## Target Duration

**2.0–2.5 seconds**

## Motion Sequence

1. Start extremely close to the approved reference composition.
2. Mascot makes a very slight lean/dip toward the envelope.
3. Natural single blink.
4. Eyes/gaze move downward into the envelope.
5. Tiny settling movement.
6. Hold final pose briefly.

## Emotion

Curious.

Calm.

Interested.

The mascot should look like it is checking what is available — not reacting emotionally to an empty envelope.

## Do NOT

- bounce
- jump
- look shocked
- look sad
- repeatedly blink
- dramatically open the envelope
- move the camera
- zoom
- introduce new objects
- change mascot proportions
- change envelope geometry

## Reuse

Use the exact same animation for:

1. Onboarding — Your starting point
2. Main app — No envelopes yet

---

# 4. Animation 2 — `mascot_assign`

## Reference

Onboarding 2:

**Give it a home**

Mascot places the money card into the Groceries envelope.

## Target Duration

**2.0–2.5 seconds**

## Motion Sequence

1. Mascot looks toward the money card.
2. Hand/card lifts slightly.
3. Card moves naturally toward the Groceries envelope.
4. Card lowers partially into the envelope.
5. Envelope has an extremely subtle physical response/settle.
6. Mascot settles into a quietly satisfied pose.
7. Hold.

## Emotion

Purposeful.

Helpful.

Calm.

The visual message is:

> Give the money somewhere to belong.

## Do NOT

Animate every envelope independently.

Do not add:

- money rain
- flying notes
- sparkles
- confetti
- coins
- exaggerated celebration
- bouncing envelopes

Foldz should not feel gamified.

## Reuse

Primary:

- Onboarding 2

Possible future reuse:

- contextual education explaining how envelope allocation works

Do **not** play it every time someone adds money to an envelope.

---

# 5. Animation 3 — `mascot_rhythm`

## Reference

Onboarding 3:

**Your rhythm**

Mascot stands beside the calendar and points toward it.

## Target Duration

**1.8–2.3 seconds**

## Motion Sequence

1. Mascot looks toward the calendar.
2. Pointer/arm moves gently toward the selected calendar square.
3. Eyes follow the pointer.
4. Check mark appears or settles into the selected square.
5. Very subtle accent-mark response.
6. Mascot settles.
7. Hold.

## Emotion

Helpful.

Calm.

Explanatory.

The mascot is showing that the user can choose a budgeting rhythm.

It is **not telling the user which rhythm is correct**.

## Reuse

Use for:

1. Onboarding 3
2. Budget-period/rhythm settings — **only if illustration improves the screen**

If the settings screen works better as a clean utility interface, don't force the mascot into it.

---

# 6. Animation 4 — `mascot_ready`

## Reference

Onboarding 4:

**All set**

Mascot hugs the closed envelope.

## Target Duration

**1.8–2.3 seconds**

## Motion Sequence

1. Mascot pulls the envelope fractionally closer.
2. Gentle squeeze/hug.
3. Eyes settle into the approved happy closed-eye expression.
4. Tiny body compression.
5. Soft rebound.
6. Small accent marks appear once.
7. Hold.

## Emotion

Relieved.

Secure.

Quietly satisfied.

This should feel like:

> Everything is where it needs to be.

Not:

> YOU WON!!!

## Reuse

Use for:

1. Onboarding completion
2. First major setup completion
3. Rare meaningful completion states where everything is genuinely set

## Do NOT use after

- recording every expense
- adding money
- editing an envelope
- deleting something
- routine navigation
- ordinary successful actions

Keeping this animation rare gives it meaning.

---

# 7. Use Video Instead of GIF

Preferred format:

**MP4 / H.264**

Alternative if appropriate for the deployment target:

**MOV / HEVC**

Do **not** default to GIF.

GIF is inefficient for Foldz's visual style because the illustrations contain:

- soft gradients
- subtle shadows
- cream backgrounds
- textured green surfaces
- gentle lighting transitions

GIF can produce:

- larger files
- color banding
- poor gradients
- inferior color reproduction
- less efficient playback

Use compressed video instead.

---

# 8. Image-to-Video Generation Rules

The approved reference image is the **visual source of truth**.

The video generator should animate the existing scene.

It should **not reinterpret the scene**.

Every image-to-video prompt should explicitly preserve:

- exact mascot design
- exact mascot proportions
- sage-green color
- matte felt/clay texture
- face design
- eye design
- envelope design
- prop positions
- warm cream environment
- lighting direction
- camera angle
- framing
- composition

## Camera

**LOCKED / STATIC CAMERA**

No:

- pan
- tilt
- zoom
- dolly
- orbit
- reframing

The desired feeling is:

> A Foldz illustration quietly coming alive.

Not:

> A cinematic animated sequence.

---

# 9. Playback Behaviour

## Onboarding

When each onboarding screen becomes active:

1. Immediately display the reference/first frame.
2. Start the animation.
3. Play once.
4. Stop on the final frame.

**Do not continuously loop.**

The user needs to read and interact with the onboarding screen.

The mascot should not constantly move in the background.

If the user swipes away and returns to that onboarding page, replaying once is acceptable.

---

# 10. Main Empty State Playback

For:

`mascot_peek`

When the user opens Foldz and has no envelopes:

1. Show the first frame immediately.
2. Play the animation once.
3. Stop.
4. Leave the final pose visible.

Do not repeatedly animate the mascot while the user is deciding whether to press:

**Create your first envelope**

---

# 11. Completion Playback

For:

`mascot_ready`

Play once when the meaningful completion state appears.

Then stop.

Never continuously loop the hug animation.

---

# 12. Reduce Motion

Respect:

`accessibilityReduceMotion`

When Reduce Motion is enabled:

**Do not play the video animation.**

Instead display the approved static reference image.

This is easy because every animation already starts from a high-quality reference illustration.

---

# 13. Asset Structure

Use:

Assets/
  Mascot/
    References/
      mascot_peek.png
      mascot_assign.png
      mascot_rhythm.png
      mascot_ready.png

    Video/
      mascot_peek.mp4
      mascot_assign.mp4
      mascot_rhythm.mp4
      mascot_ready.mp4

Do **not** create duplicate files such as:

onboarding_peek.mp4
empty_state_peek.mp4

Both screens should point to:

`mascot_peek.mp4`

Same principle for all reusable animations.

---

# 14. Reuse Map

mascot_peek
├── Onboarding 1 — Your starting point
└── Main app — No envelopes yet


mascot_assign
└── Onboarding 2 — Give it a home


mascot_rhythm
├── Onboarding 3 — Your rhythm
└── Rhythm/settings — optional


mascot_ready
├── Onboarding 4 — All set
└── Major setup completion — rare

---

# 15. Mascot Usage After Onboarding

The mascot should become a **quiet companion**, not persistent UI decoration.

## Show mascot for

- onboarding
- genuine empty states
- rare meaningful completion
- occasional contextual education/help

## Do NOT show mascot for

- normal dashboard containing envelopes
- normal envelope detail
- transaction lists
- routine spending entry
- every successful transaction
- navigation
- profile/avatar
- decorative filler

Normal budgeting should remain predominantly native SwiftUI.

---

# 16. Hermes Implementation

Create **one reusable SwiftUI video component** rather than separate playback implementations for every screen.

Conceptually:

`FoldzMascotAnimation(asset: .peek)`

`FoldzMascotAnimation(asset: .assign)`

`FoldzMascotAnimation(asset: .rhythm)`

`FoldzMascotAnimation(asset: .ready)`

The component should handle:

- video loading
- first-frame/static placeholder
- play once
- final-frame state
- Reduce Motion
- lifecycle/re-entry
- correct aspect ratio
- no playback controls
- no audio
- transparent/visually seamless presentation where possible

Individual screens should only decide **which semantic animation to request**.

---

# 17. Production Priority

## P0 — Create only these videos

1. `mascot_peek.mp4`
2. `mascot_assign.mp4`
3. `mascot_rhythm.mp4`
4. `mascot_ready.mp4`

## P0 — Hermes

Implement the reusable video playback component.

## P1 — Reuse

`mascot_peek`

→ No-envelopes empty state

`mascot_ready`

→ rare meaningful setup-completion state

`mascot_rhythm`

→ rhythm settings only if the screen genuinely benefits from illustration

---

# Final Rule

## 4 illustrations.
## 4 short videos.
## 1 reusable playback component.

Do not create another mascot illustration or animation simply because it appears on another screen.

Reuse an existing scene whenever it communicates the same idea.

Only create a fifth mascot scene when Foldz eventually has a **genuinely new semantic state** that none of these four animations can communicate.