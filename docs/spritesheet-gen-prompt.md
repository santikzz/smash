# Spritesheet generation prompt (Gemini image creator)

Prompt for generating a new fighter's spritesheet with an AI image model
(Gemini / Nano Banana / Imagen). Tuned to how this game slices sheets:
a uniform grid, one animation per row, art facing **right**, transparent
everywhere else. See `creating-characters.md` for wiring the result into a
`SpriteFrames` resource.

## How to use

1. Attach your **reference image** of the character to the chat.
2. Paste the prompt block below **in the same message**.
3. If the model returns a non-uniform grid or clipped frames, reply with the
   "Fixes" note at the bottom and ask it to regenerate.

The reference is the single source of truth for the character's identity. The
prompt only tells the model which poses to invent and how to lay them out - it
must not restyle, recolor, or redesign the character.

---

## The prompt (copy everything in the block)

```
Create a single transparent-background PNG spritesheet for a 2D platform-fighter
game character, based EXACTLY on the attached reference image.

IDENTITY - non-negotiable, copy from the reference:
- Same character: same face, outfit, colors, silhouette, proportions, and art
  style as the attached image. Do not redesign, restyle, recolor, or "improve".
- Match the reference's line weight, shading, and palette across every single
  frame. The reference is the source of truth; you only invent the missing poses.
- If the reference faces left or forward, redraw it in a clean side/three-quarter
  profile FACING RIGHT. Every frame must face right (the engine mirrors for left).

LAYOUT - this is a game asset, precision matters:
- One uniform grid. Every cell is the exact same size. Pick a square cell (for
  example 128x128 px per cell) and keep it identical for all frames.
- One animation PER ROW, frames left-to-right in motion order. Label nothing on
  the image - no text, no titles, no borders, no frame numbers. Frames only.
- Same scale and same anchor in every cell: the character's feet rest on a
  common baseline near the bottom of the cell, horizontally centered. No zoom or
  size drift between frames. Reserve headroom for jump/hurt poses.
- Fully transparent background and transparent padding around each frame (real
  alpha, not white, not a checkerboard pattern baked in).
- Leave unused trailing cells in a row completely empty/transparent.

ROWS (in this exact order, top to bottom):
1. idle - 4 frames, subtle breathing/bob, standing, weapon or hands at rest.
2. run - 6 frames, full run cycle, leaning forward, clear leg contact + passing
   poses.
3. jump - 2 frames, crouch-and-launch then rising with arms/legs tucked up.
4. double_jump - 4 frames, a spin or flip in the air, distinct from a normal jump.
5. fall - 2 frames, descending, arms out for balance.
6. attack - 5 frames, a melee swing: windup, strike, follow-through. Reads clearly
   in silhouette.
7. special - 5 frames, a signature/magic/ranged move with more flair than attack.
8. duck - 2 frames, crouch low, head down.
9. hurt - 2 frames, recoiling backward from a hit, head snapped back.
10. dead - 3 frames, knocked out: stagger then collapse/faint.

ART DIRECTION - make it look hand-crafted, not AI slop:
- Cohesive limited palette taken from the reference; consistent single light
  source across all frames; crisp, readable edges.
- No blurry gradients, no muddy anti-aliasing, no drop shadows, no ground shadow,
  no glow bleeding outside the character, no motion-blur smears.
- Clean, confident silhouettes - each pose recognizable as a black shape.
- Consistent proportions and detail level frame to frame; no warping of the face,
  hands, or gear between frames.

OUTPUT: one PNG, transparent, the full grid described above, nothing else in the
image.
```

---

## What the game needs (for reference)

The states call these animation names exactly. `double_jump` and `special` are
extra art the roadmap will use; today double-jump reuses `jump` and specials
reuse `attack`, so having the frames ready is a bonus, not a blocker.

| Row          | Game name     | Loop | Notes                                  |
|--------------|---------------|------|----------------------------------------|
| idle         | `idle`        | on   | standing                               |
| run          | `run`         | on   | grounded movement                      |
| jump         | `jump`        | off  | rising (1 frame is enough for the game)|
| double_jump  | (`jump`)      | off  | extra; distinct flip/spin              |
| fall         | `fall`        | off  | descending                             |
| attack       | `attack`      | off  | all normals reuse this                 |
| special      | (`attack`)    | off  | extra; B-moves                         |
| duck         | `duck`        | off  | crouch                                 |
| hurt         | `hurt`        | off  | hitstun                                |
| dead         | `dead`        | off  | played on elimination                  |

## After you get the sheet

1. Drop the PNG in `assets/sprites/characters/<name>/`.
2. Select it in the FileSystem dock, set **Import > Filter = off**, Reimport
   (keeps edges crisp).
3. Build the `SpriteFrames` (`characters/frames/<name>.tres`) with **Add frames
   from Sprite Sheet** - set the horizontal/vertical split to the grid's column
   and row counts, then assign each row to its animation.
4. Loop **ON** for `idle` and `run` only; loop **OFF** for everything else
   (a one-shot with loop on hangs the state - it waits on `animation_finished`).

## Fixes (paste back if the first result is off)

```
Regenerate as one uniform grid: identical cell size for every frame, one
animation per row, all frames facing right, feet on a common baseline,
transparent background with no baked labels/text/borders. Keep the character
identical to the attached reference.
```
