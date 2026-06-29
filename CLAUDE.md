# test-game — Godot 4.7 (GDScript, no C#)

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
  inline only where truly necessary — lowercase, no emojis.
- Strong error handling / guard against bad input and edge cases.
- Early returns over nested ifs.
- Mimic the existing style of the file you're editing.
- If there might be no correct answer, or you don't know, say so — don't guess.

## GDScript conventions used in this project
- Typed everything: `func foo() -> void:`, `var x: float = ...`.
- Tabs for indentation (Godot default). Never mix tabs/spaces — it causes parse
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

levels/

level_01.tscn

assets/

sprites/

   soldier_1/           # per-animation sprite strips (Idle, Run, Attack,

                     # Hurt, Dead, Walk, Grenade, Recharge, Shot_1/2,

                      # Explosion). NO jump/fall art — jump is a 1-frame

# placeholder sliced from Idle.

tiles/               # Tileset.png atlas (16x16 tiles) + individual tiles

## Core architecture

### Fighter = scene + brain
A fighter is an instance of `player.tscn`. The human player, the test dummy, and
(later) AI/networked opponents are all the SAME scene with a different **input
brain** plugged in. The fighter never reads the keyboard directly — it asks
`player.input` for intent. This is the keystone that makes multiplayer/AI slot in
without touching fighter logic.

- `FighterInput` (base) returns 0/false for everything → this IS the dummy.
- `HumanInput` overrides to read the Input Map.
- `player.gd` picks the brain in `_ready()` via an exported `InputSource` enum
  (HUMAN / DUMMY), set per-instance in the Inspector.

There is intentionally **NO character/hero base class yet**. Per-fighter
differences (weight, speed, jump, moveset, sprites) will eventually live in a
stats Resource (.tres) + animations, not an inheritance tower. We'll build the
shared chassis only once there's a real second character to generalize from.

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
- **Hitbox** (Area2D): region that DEALS a hit. Disabled by default; switched on
  ONLY during the attack's active frames (currently the whole attack animation —
  to be narrowed to active frames later). Layer = `hitbox`, mask = `hurtbox`.
- `hitbox.gd` listens for `area_entered`, finds the overlapped hurtbox's parent,
  skips self (`owner`), and calls `take_hit()` on the target via duck-typing
  (doesn't care what the target is, only that it can be hit).
- The hitbox sits in front of the fighter and must mirror when he turns —
  `player.face(facing_left)` flips BOTH the sprite (`flip_h`) and the hitbox
  x-position. States must call `player.face(...)`, never set `flip_h` directly.

### Collision layers (Project Settings → Layer Names → 2D Physics)
1 = world (tiles)  ·  2 = hurtbox  ·  3 = hitbox
Fighters currently collide on the world layer; eventually they'll pass through
each other and only boxes will register contact.

## Input Map actions (Project Settings → Input Map)
- `move_left` (A + Left), `move_right` (D + Right), `jump` (Space), `attack` (J).
- Always reference these, never raw keycodes.

## Animations (AnimatedSprite2D SpriteFrames)
- Loop ON: `idle`, `run`.
- Loop OFF: `attack`, `hurt`, `dead`, and any one-shot you wait on with
  `animation_finished` (loop-on here = the signal never fires = state hangs).
- `jump` is a single placeholder frame (no jump art in the pack).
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
1. [in progress] Attack + Hitbox/Hurtbox + Hurt reaction.
2. Damage percent that accumulates per fighter.
3. Knockback that scales with accumulated percent.
4. Off-stage blast zones + respawn (this is where code-spawning fighters via
   preload/instantiate comes in).
5. Stocks/lives, then a stats Resource per character + a real 2nd character.
6. Local multiplayer (device/keyboard split), then networked multiplayer.

## Current bugs to fix
1. **Hitbox doesn't flip sides when the fighter turns.** Suspect the states still
   set `player.sprite.flip_h = ...` directly instead of calling `player.face(...)`,
   or `player.gd` is missing the `face()` helper / stored hitbox offset, or the
   Hitbox node's resting x-position is 0 (nothing to mirror).
2. **Hitting the dummy does nothing.** The chain
   hitbox-goes-live → overlaps-hurtbox → `area_entered` → `take_hit()` →
   transition to `hurt` is broken somewhere. Check: hitbox shape actually
   un-disables during the swing and overlaps; `hitbox.gd` is attached; layers/
   masks are correct; the dummy instance actually HAS a Hurtbox child;
   `take_hit()` exists on player.gd and a `Hurt` state node exists.

When debugging combat, read `player.tscn` directly (it's text) to verify the
node tree, attached scripts, collision layer/mask bits, and the Hitbox's
`disabled` flag — those editor-side settings are where bugs hide.