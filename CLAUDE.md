# smash-game - Godot 4.7 (GDScript, no C#)

A 2D platform fighter (Super Smash Bros–style) built from scratch as a learning
project. Side-view, gravity-based, melee combat. Architecture is deliberately
future-proofed for **eventual local + online multiplayer**, so favor seams that
make multiplayer tractable over shortcuts.

## How I work
- Explain what's wrong and why BEFORE changing code. Don't rewrite things I
  didn't ask you to touch.
- Production-ready but simple: cleanest solution that's correct, no
  overengineering, no premature abstraction.
- No comments by default. Header comment only for genuinely complex logic,
  inline only where truly necessary - lowercase, no emojis.
- Strong error handling / guard against bad input and edge cases.
- Early returns over nested ifs.
- Mimic the existing style of the file you're editing.
- If there might be no correct answer, or you don't know, say so - don't guess.

## GDScript conventions used in this project
- Typed everything: `func foo() -> void:`, `var x: float = ...`.
- Tabs for indentation (Godot default). Never mix tabs/spaces - it causes parse
  errors that masquerade as type errors.
- `class_name X` registers a global type. NOTE: if ANY script in the project has
  a parse error, ALL class_name registrations fail at once, producing a flood of
  misleading "could not find type" errors across unrelated files. When you see
  that, look for ONE real syntax error, not many.
- `@export` for tunables so they're editable per-instance in the Inspector.
- `@onready var x = $NodeName` for node refs; the path must match the node name
  exactly.

## Project structure
res://

scenes/

player/

player.gd            # CharacterBody2D, the fighter chassis

   player.tscn          # the fighter scene (instanced per fighter)

hitbox.gd            # attached to the Hitbox Area2D

input/

fighter_input.gd   # base "brain": returns no input (= dummy/null object)

       human_input.gd     # reads keyboard

states/

  player_state.gd    # base class for all states

state_machine.gd   # the manager (auto-discovers child state nodes)

   idle_state.gd

run_state.gd

      jump_state.gd

fall_state.gd

attack_state.gd

      hurt_state.gd

      duck_state.gd

      special_state.gd   # delegates B-moves to the character's CharacterSpecial

autoload/

game_manager.gd    # autoload: stocks, spawns, KO/respawn/winner
   match_config.gd    # autoload: chosen character + stocks -> level

vfx/                 # one_shot_vfx.gd + hit_spark/ko_blast (Vfx autoload spawns them)

projectiles/         # fireball.tscn/.gd - special-move projectiles

characters/            # NOT under scenes/ - the playable roster

soldier.tscn / heavy.tscn  # inherited scenes of player.tscn (see below)

   specials/            # <name>_special.gd - per-character CharacterSpecial subclass

frames/              # external SpriteFrames, e.g. adventurer.tres (WIP)

levels/

level_01.tscn / .gd  # stage + registers fighters with GameManager

blast_zone.gd        # Area2D border, body_entered -> fighter.ko()

assets/

sprites/

   characters/soldier/  # per-animation sprite strips (Idle, Run, Attack,

                     # Hurt, Dead, Walk, Grenade, Recharge, Shot_1/2,

                      # Explosion). NO jump/fall art - jump is a 1-frame

# placeholder sliced from Idle.

tiles/               # Tileset.png atlas (16x16 tiles) + individual tiles

fx/                  # hit/impact effect sheets (fire_effect_*, etc.)

## Core architecture

### Fighter = scene + brain
A fighter is an instance of `player.tscn`. The human player, the test dummy, and
(later) AI/networked opponents are all the SAME scene with a different **input
brain** plugged in. The fighter never reads the keyboard directly - it asks
`player.input` for intent. This is the keystone that makes multiplayer/AI slot in
without touching fighter logic.

- `FighterInput` (base) returns 0/false for everything → this IS the dummy.
- `HumanInput` overrides to read the Input Map.
- `player.gd` picks the brain in `_ready()` via an exported `InputSource` enum
  (HUMAN / DUMMY), set per-instance in the Inspector.

### Characters = inherited scenes (NOT a .tres data system)
Each character is an **inherited scene** of `player.tscn` living in
`characters/<name>.tscn` (soldier, heavy). The scene overrides only what
differs: the AnimatedSprite2D's SpriteFrames (its art/anims), exported stats
on the root (`speed`, `jump_velocity`, `max_jumps`, `weight`), and the
`special` slot (a `CharacterSpecial` subclass resource - the ONLY
per-character code, `characters/specials/<name>_special.gd`). The script is
always `player.gd`, inherited, never copied. Basic attacks are SHARED - the
`ATTACKS` const table in `attack_state.gd`; specials (K) are per-character
via `special_state.gd` delegating to `player.special.execute(player, dir)`.
Levels place character scenes (`characters/soldier.tscn`), not `player.tscn`;
char select carries a `PackedScene` through `MatchConfig.p1_character` and
`level_01._swap_fighter()` instances it over the placeholder.
IMPORTANT: a `FighterStats`/`MoveData` .tres data system was tried and
REMOVED (2026-07) - the user rejected it (no editor preview, opaque text
files). Do not reintroduce it; extend the inherited-scene pattern instead.
Full authoring walkthrough: `docs/creating-characters.md`.

### State machine
Behavior is a finite state machine, one node per state under a `StateMachine`
node on the fighter.
- `player_state.gd`: base. Has `player` + `state_machine` refs, `enter()` and
  `physics_update(delta)`.
- `state_machine.gd`: `setup(player)` injects refs into child state nodes and
  registers them by lowercased node name. States switch via
  `state_machine.transition_to("name")`.
- Shared physics (gravity + a single `move_and_slide()`) lives on `player.gd`;
  each state only sets velocity / picks transitions.
- States that play a one-shot animation (attack, hurt) wait on the sprite's
  `animation_finished` signal, connected with `CONNECT_ONE_SHOT`, rather than
  counting frames.

### Combat (Smash model)
- **Hurtbox** (Area2D): region where a fighter CAN be hit. Always on.
  Layer = `hurtbox`, mask = empty (it's passive, it doesn't scan).
- **Hitbox** (Area2D): region that DEALS a hit. Shape `disabled` by default;
  un-disabled only during the swing. `monitoring` stays ON always so
  `get_overlapping_areas()` is fresh and `area_entered` fires reliably; the
  SHAPE is what gets gated. Layer = `hitbox`, mask = `hurtbox`.
- `hitbox.gd` listens for `area_entered` AND scans existing overlaps on
  `activate()` (a fresh enter won't fire for a target already inside). It finds
  the hurtbox's parent, skips self (`owner`) and anything in `_already_hit`
  (one hit per swing), then calls `take_hit()` via duck-typing.
- `attack_state` calls `hitbox.activate()` / `deactivate()` and
  `hitbox.configure(damage, angle)` per swing - the hitbox owns its activation.
- The hitbox sits in front of the fighter and mirrors when he turns -
  `player.face(facing_left)` flips the sprite (`flip_h`) and the hitbox shape's
  x. `player.aim_hitbox(pos)` repositions it per attack (and stores the magnitude
  so `face()` keeps mirroring correctly). States call these, never `flip_h`
  directly. The stored offset lives on the Hitbox's CHILD CollisionShape2D, NOT
  the Hitbox Area2D (the Area2D position is 0 - nothing to mirror there).

### Damage, knockback, hitstun (the Smash feel)
- Each fighter has `damage_percent` (starts 0) shown via a `PercentLabel` above
  the head (white → red as it climbs, `_update_percent_label()`).
- `take_hit(amount, from, angle_deg, kb_base, kb_scale)`: adds damage, computes
  `power = kb_base + percent * kb_scale`, and launches along a FIXED move angle
  (Smash convention: 0 = forward/away, 90 = straight up, -90 = down spike),
  mirrored by which side the victim is on. Small base + per-% scaling = low %
  barely pushes (combos), high % launches (KO).
- **Hitstun** is decoupled from knockback: `HITSTUN_BASE + percent *
  HITSTUN_PER_PERCENT`. `hurt_state` is TIMER-driven (counts `hitstun` down),
  not animation-driven - this is what locks you out and enables combos. The
  attack animation `speed` is tuned so the attacker recovers before low-%
  hitstun ends (the combo window).
- **Moveset** is the `ATTACKS` const table in `attack_state.gd`, SHARED by all
  characters: 9 variants chosen by aim axis (`get_vertical_axis()`) + move axis
  + grounded/air - jab/ftilt/utilt/dtilt and nair/fair/bair/uair/dair (bair =
  negative hitbox x, behind). Each entry = hitbox pos + damage + launch angle +
  kb_base/kb_scale. One animation for now; swap real art per move later.
  Grounded attacks zero horizontal velocity; aerials keep momentum (drift).

### Match flow (blast zones + stocks)
- **GameManager** (autoload, `scenes/autoload/game_manager.gd`): owns stocks + spawn
  point per fighter. `register(fighter, stocks)` captures spawn; `on_ko(fighter)`
  decrements → `respawn()` if stocks remain, else `eliminate()` + winner check.
  Emits `match_over(winner)`. Match state lives here, NOT on fighters.
- **Blast zones** (`scenes/levels/blast_zone.gd`): 4 Area2D borders on the LEVEL
  ringing the stage, `collision_mask = fighter layer`. `body_entered` →
  `fighter.ko()`. Tunable visually in the editor.
- Fighter: `ko()` (with `_ko_locked` guard vs double-count), `respawn(pos)`
  (resets pos/velocity/hitstun/% and drops in via fall), `eliminate()` (hide +
  freeze + disable body collision, deferred).

### Collision layers (Project Settings → Layer Names → 2D Physics)
1 = world (tiles)  ·  2 = hurtbox  ·  3 = hitbox  ·  4 = fighter
Fighter BODY = layer `fighter` (value 8), mask `world` (value 1) - fighters pass
THROUGH each other but stand on tiles. Blast zone Area2Ds mask `fighter` (8) to
detect a body crossing.

## Input Map actions (Project Settings → Input Map)
- `move_left` (A), `move_right` (D), `jump` (W), `attack` (J).
- `aim_up` (Up arrow), `duck` (Down arrow) - pick directional attacks.
  `duck` held (grounded, not moving) also triggers `duck` - no separate
  crouch action.
- Always reference these, never raw keycodes.

## Animations (AnimatedSprite2D SpriteFrames)
- Loop ON: `idle`, `run`.
- Loop OFF: `attack`, `hurt`, `dead`, `fall`, `duck`, `jump`, `d_jump`, and any
  one-shot you wait on with `animation_finished` (loop-on here = the signal
  never fires = state hangs). `fall`/`duck` don't wait on the signal, so their
  loop flag is cosmetic (they play once and hold the last frame).
- `d_jump` plays on the air jump (`jump_state` picks it when not on the floor);
  falls back to `jump` if a character's SpriteFrames doesn't have it. Base
  frames currently reuse the jump art at higher speed - placeholder.
- Source art faces RIGHT by default → `flip_h = true` means facing left.

## Known gotchas (have bitten us already)
- Parse error in one file → fake "could not find type" errors everywhere.
- `:=` inference needs the right-hand method to have a typed return; if a base
  method lost its `-> float`, inference breaks. Fix the base type, don't just
  paper over with explicit types downstream.
- One-shot animation with Loop ON → state never exits.
- Stale global-class cache after fixing errors → Project → Reload Current Project.
- Runtime "Nonexistent function 'x'" = a method-name typo; the stack trace gives
  the exact file:line. (vs parse errors, which fire before the game runs.)
- Camera2D as a child of the fighter → every instanced fighter carries one and
  they fight for control. Camera belongs on the LEVEL, not the fighter.
- A dummy instanced BEFORE a node was added to player.tscn won't have that node;
  re-instance if the scene didn't propagate.

## Roadmap (so you know where this is heading)
1. [done] Attack + Hitbox/Hurtbox + Hurt reaction.
2. [done] Damage percent that accumulates per fighter (+ on-screen label).
3. [done] Knockback that scales with percent (fixed launch angles) + hitstun/combos.
4. [done] Directional attacks (tilts + aerials), attack priority from any state.
5. [done] Blast zones + stocks + respawn + winner check (GameManager autoload).
6. [next] See `milestones.md` - stock HUD, i-frames, camera, menu, Steam, etc.
7. [done] Characters as inherited scenes + specials (`docs/creating-characters.md`).
   Still open: a real 2nd character's art (adventurer sheet imported, frames pending).
8. Local multiplayer (device/keyboard split), then networked multiplayer.

See **`milestones.md`** for the live backlog and the handoff notes.

When debugging combat, read `player.tscn` directly (it's text) to verify the
node tree, attached scripts, collision layer/mask bits, and the Hitbox's
`disabled` flag - those editor-side settings are where bugs hide.