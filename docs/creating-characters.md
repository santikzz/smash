# Creating a new character

Every character **inherits** the base fighter scene. You never copy `player.gd`.
You never edit resource files by hand. Everything happens in the editor, and you
can see the character and preview its animations the whole time.

## How it works

```
scenes/player/player.tscn  +  player.gd     <- THE BASE. all movement, jumps,
                                               attacks, knockback, states.
                                               shared by every character.
            |
            |  "New Inherited Scene"
            v
characters/soldier.tscn                     <- a character. inherits everything
characters/heavy.tscn                          from the base. only overrides
characters/your_new_one.tscn                   what makes it different:
                                               sprites, stats, special moves.
```

Fix a bug or add a mechanic in `player.gd` once — every character gets it,
because they all run the same script. A character scene only stores its
*differences* from the base.

- Basic attacks (J) are the same for everyone: the table at the top of
  [attack_state.gd](../scenes/player/states/attack_state.gd) (`ATTACKS`).
  Tweak a number there and it changes for all characters.
- Special moves (K) are per-character: one small script each (step 4).

## Step 1 — import the spritesheet

Put the sheet in `assets/sprites/characters/<name>/`. Click it in the FileSystem
dock; in the Import tab set **Filter: Off** (pixel art stays crisp), then
Reimport.

## Step 2 — create the character scene

1. Menu **Scene > New Inherited Scene**, pick `scenes/player/player.tscn`.
2. Rename the root node to your character (right-click > Rename, e.g. `Adventurer`).
   This name is what shows on the select screen and the HUD.
3. **Ctrl+S**, save as `characters/adventurer.tscn`.

You now see the full fighter in the viewport — soldier art for now, with all
nodes (StateMachine, Hitbox, etc.) inherited. Don't touch those.

## Step 3 — give it its own animations

1. Select the **AnimatedSprite2D** node.
2. In the Inspector, click the `Sprite Frames` value > **New SpriteFrames**.
   (This replaces the inherited soldier frames — only for this character.)
3. Click the `SpriteFrames` value again to open the animation panel at the bottom.
4. For each animation: create it (the "Add Animation" icon, top-left of the
   panel), then use **Add frames from Sprite Sheet** (the grid icon), set the
   horizontal/vertical frame counts to match your sheet, and click the frames
   that belong to that animation.

You must create these exact names — the code plays them by name:

| name     | loop | notes                                       |
|----------|------|---------------------------------------------|
| `idle`   | ON   |                                             |
| `run`    | ON   |                                             |
| `jump`   | off  | one frame is fine                           |
| `d_jump` | off  | double jump. optional — uses `jump` if missing |
| `fall`   | off  |                                             |
| `attack` | off  | used by every basic attack                  |
| `hurt`   | off  |                                             |
| `duck`   | off  |                                             |
| `dead`   | off  |                                             |

Rules that will bite you if ignored:
- **Loop OFF on `attack` and `hurt`.** Loop ON means the "animation finished"
  signal never fires and the character gets stuck mid-attack.
- **Art must face RIGHT.** The code flips it for facing left.

**Preview:** select an animation in the panel and press its ▶ button — it plays
on your character in the viewport. This is the whole point of this setup.

## Step 4 — set its stats

Select the **root node**. In the Inspector:

| property        | meaning                                    |
|-----------------|--------------------------------------------|
| `speed`         | run speed (soldier: 150)                   |
| `jump_velocity` | jump power, negative = up (soldier: -300)  |
| `max_jumps`     | 2 = double jump                            |
| `weight`        | heavier = harder to launch (soldier: 100)  |

Overridden values show a ↺ revert arrow — that's the inherited-scene system
telling you "this differs from the base".

If the new art is a different size than the soldier's, adjust the
AnimatedSprite2D `scale` so it stands correctly on the ground.

## Step 5 — special moves (optional)

Specials are the K-button moves (neutral / side / up / down, picked by what
you're holding). Each character gets one small script — this is the *only*
per-character code.

Create `characters/specials/adventurer_special.gd`:

```gdscript
class_name AdventurerSpecial
extends CharacterSpecial

func execute(player: Node, dir: String) -> bool:
	match dir:
		"up":
			# recovery: a big boosted jump
			player.velocity = Vector2(player.velocity.x, player.jump_velocity * 1.5)
			return true
		_:
			return false
```

Return `true` when a move fired; `false` falls back to idle (nothing happens).

Then assign it: select the character scene's root node > Inspector > `Special`
slot > **New AdventurerSpecial**. Done.

For a working example with a projectile, read
[soldier_special.gd](../characters/specials/soldier_special.gd) (neutral/side =
fireball, up = recovery hop) and
[fireball.gd](../scenes/projectiles/fireball.gd). Copy `fireball.tscn` as a
template for your own projectiles.

Useful things `player` gives you inside `execute`:

```gdscript
player.velocity                    # push the character around
player.sprite.play("attack")       # play an animation
player.sprite.flip_h               # true = facing left
player.is_on_floor()               # grounded?
player.aim_hitbox(Vector2(12, 6))  # place the melee hitbox
player.hitbox.configure(damage, angle, kb_base, kb_scale)
player.hitbox.activate()           # turn it on (auto-off when the special ends)
player.get_parent().add_child(x)   # drop a projectile into the level
```

## Step 6 — add it to the select screen

Open `scenes/ui/character_select.tscn`, select the root node, and in the
Inspector add your `characters/adventurer.tscn` to the **Characters** array.
The button appears automatically, labeled with the root node's name.

## Step 7 — test

Run the game (F5) > Start > pick your character. Check:

- [ ] every animation plays (walk, jump, fall, attack, get hit, duck)
- [ ] attacks connect (the shared hitboxes assume a roughly soldier-sized
      sprite — if your character is much bigger, say so and we'll scale them)
- [ ] specials fire (K, up+K)

If the editor shows type errors after adding a script: **Project > Reload
Current Project**. One syntax error anywhere breaks all class registrations
with misleading errors — find the one real error first.

## Cheat sheet

| I want to...                        | Go to...                                        |
|-------------------------------------|-------------------------------------------------|
| change how EVERYONE moves/fights    | `scenes/player/player.gd` + states              |
| tune basic attack damage/knockback  | `ATTACKS` table in `attack_state.gd`            |
| change one character's art/anims    | that character's scene > AnimatedSprite2D       |
| change one character's stats        | that character's scene > root node Inspector    |
| change one character's specials     | `characters/specials/<name>_special.gd`         |
| add a character to the roster       | `character_select.tscn` > Characters array      |
