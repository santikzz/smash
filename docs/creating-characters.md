# Creating a character

How to add a new fighter with its own spritesheet, stats, moveset, and special
moves. No `player.gd` copying — the chassis is shared; a character is data plus
(optionally) one small script for its specials.

## Mental model

A fighter is one scene (`player.tscn`) driven by three layers:

| Layer | What it is | Per character? |
|-------|------------|----------------|
| Chassis | `player.gd`, `player.tscn`, the state machine | Shared. Never duplicated. |
| Stats | a `FighterStats` `.tres` (frames, tint, speed, moveset) | One `.tres` each. Data only. |
| Specials | a `CharacterSpecial` subclass | Optional. ~30 lines. The only per-character code. |

Change shared behavior once in `player.gd` and every character inherits it. A new
character is a `.tres` file and, if it has specials, one script.

## 1. Import the spritesheet

Drop the sheet in `assets/sprites/characters/<name>/`. Godot imports it on focus.
For pixel art, select the texture in the FileSystem dock and set
Import > Filter to off, then Reimport, so it stays crisp.

## 2. Build the SpriteFrames

The character's animations live in an external `SpriteFrames` resource so the
chassis can swap them in at runtime (`player.apply_stats()`).

1. FileSystem dock > right-click > New Resource > `SpriteFrames`.
2. Save it as `characters/frames/<name>.tres`.
3. Open it (double-click) to get the SpriteFrames panel at the bottom.
4. Use "Add frames from Sprite Sheet" (the grid icon), set the horizontal /
   vertical split to match the sheet, and select the frames for each animation.

### Required animation names

The states call these exact names. A missing or misnamed one breaks that state.

| Animation | Loop | Notes |
|-----------|------|-------|
| `idle`  | on  | standing |
| `run`   | on  | moving on ground |
| `jump`  | off | rising (a single frame is fine) |
| `fall`  | off | descending |
| `attack`| off | all normals reuse this for now |
| `hurt`  | off | knocked / in hitstun |
| `duck`  | off | crouch |
| `dead`  | off | played on elimination |

Loop must be OFF on any one-shot animation the code waits on (`attack`, `hurt`).
Loop ON there means `animation_finished` never fires and the state hangs.

The source art must face RIGHT. `flip_h = true` is how the engine shows "facing
left". If your art faces left, flip the frames when slicing.

## 3. Create the FighterStats resource

Duplicate `characters/soldier.tres` (right-click > Duplicate), rename it
`characters/<name>.tres`, open it, and set:

| Field | Meaning |
|-------|---------|
| `display_name` | shown on the character-select button |
| `icon` | optional portrait for the button |
| `frames` | the `SpriteFrames` from step 2 |
| `tint` | `Color.WHITE` if the art is already colored; a tint recolors it |
| `speed` | horizontal run speed (px/s) |
| `jump_velocity` | jump impulse; negative is up (e.g. `-300`) |
| `max_jumps` | 2 gives a double jump |
| `weight` | higher = harder to launch (knockback divides by weight) |
| `moves` | the moveset dictionary (step 4) |
| `special` | optional `CharacterSpecial` (step 5) |

## 4. Author the moveset

`moves` is a dictionary of move name to `MoveData`. Keys:

- Ground: `jab`, `ftilt` (side), `utilt` (up), `dtilt` (down)
- Air: `nair`, `fair` (forward), `bair` (back), `uair` (up), `dair` (down)

The engine picks the key from the aim axis and whether you are grounded (see
`attack_state._pick_key`). Missing keys fall back to `jab` on the ground and
`nair` in the air, so a partial moveset still works.

Each `MoveData` (a sub-resource in the `.tres`):

| Field | Meaning |
|-------|---------|
| `animation` | which animation to play (`"attack"` for now) |
| `hitbox_pos` | hitbox offset in the facing-right frame. Negative x = behind the fighter (used by `bair`). |
| `damage` | percent added on hit |
| `angle` | launch direction, Smash convention: `0` = forward/away, `90` = straight up, `-90` = down spike |
| `kb_base` | base knockback (constant push) |
| `kb_scale` | knockback added per percent (this is what makes high-% launch) |

`hitbox_pos` is tuned to the sprite's size, so re-check it for a larger or
smaller character — the hitbox should sit on the visible swing. Read the numbers
in `soldier.tres` as a starting point.

## 5. Add special moves (optional)

Specials are the four B-moves (`neutral`, `side`, `up`, `down`), triggered by the
`special` key (K). They are the one place per-character code is justified — a
projectile behaves nothing like a recovery or a counter.

### 5a. Write the special script

Create `characters/specials/<name>_special.gd` extending `CharacterSpecial` and
override `execute`. Return `true` if a move actually fired (the state then locks
briefly for recovery); return `false` to fall straight back to neutral.

```gdscript
class_name HeavySpecial
extends CharacterSpecial

func execute(player: Node, dir: String) -> bool:
	match dir:
		"neutral":
			# example: a lunging swing that reuses the attack anim + hitbox
			player.aim_hitbox(Vector2(16, 6))
			player.hitbox.configure(14.0, 30.0, 70.0, 8.0)
			player.sprite.play("attack")
			player.hitbox.activate()
			return true
		"up":
			player.velocity = Vector2(player.velocity.x, player.jump_velocity * 1.5)
			return true
		_:
			return false
```

What you can reach through `player`:

- `player.velocity`, `player.jump_velocity`, `player.speed` — movement
- `player.sprite` — the `AnimatedSprite2D` (`play`, `flip_h`)
- `player.hitbox`, `player.aim_hitbox(pos)`, `player.hitbox.configure(...)` — melee
- `player.get_parent()` — the level, for adding projectiles
- `player.is_on_floor()` — grounded check

`dir` is `neutral`, `side`, `up`, or `down`, resolved from the aim axis at the
moment of the press.

### 5b. Assign it

Open `characters/<name>.tres`, set the `special` field to a new resource of your
`CharacterSpecial` subclass (in the Inspector: `special` > New <YourSpecial>).
See `soldier.tres` for the wiring.

### 5c. Projectiles

For a projectile special, instantiate a scene and add it to the level. Copy
`scenes/projectiles/fireball.tscn` as a template. A projectile deals damage by
calling the victim's `take_hit`:

```gdscript
target.take_hit(damage, global_position, launch_angle, kb_base, kb_scale)
```

Pass the projectile's `global_position` as the second argument — `take_hit` uses
it to decide which way to launch the victim. Skip the shooter so it doesn't hit
its own owner (fireball tracks `_shooter`).

## 6. Register in character select

Open `scenes/ui/character_select.tscn`, select the root, and add your `.tres` to
the exported `characters` array. That is all — the select screen builds a button
per entry. For a quick test without the menu, drop the `.tres` on a player
instance's `stats` export in `level_01.tscn`.

## 7. Reload and test

After adding scripts or resources with new `class_name`s, run Project > Reload
Current Project. A single parse error anywhere makes every `class_name` fail to
register and produces a flood of misleading "could not find type" errors — look
for one real syntax error, not many.

Then play: move, attack (J), and special (K). Check that every animation plays,
the hitbox lines up with the swing, and specials fire in each direction.

## Checklist

- [ ] Spritesheet imported, filter off for pixel art
- [ ] `SpriteFrames` with all required animations, correct loop flags, facing right
- [ ] `FighterStats` `.tres` with `frames`, stats, and `moves`
- [ ] `hitbox_pos` re-tuned to the new sprite size
- [ ] (optional) `CharacterSpecial` subclass assigned to `special`
- [ ] Added to the character-select `characters` array
- [ ] Project reloaded, all animations and moves verified in play
