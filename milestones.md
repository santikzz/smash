# Milestones — test-game

Live backlog. Done work lives in `CLAUDE.md` (roadmap + architecture). This file
is the "what's next" + handoff. Keep it short; move detail into CLAUDE.md once a
feature is built and stable.

## Done
- Attack + hitbox/hurtbox + hurt reaction.
- Damage % per fighter + on-screen `PercentLabel` (white → red).
- Knockback with fixed launch angles, scaling with %.
- Hitstun (timer-driven hurt state) → combos at low %, launches at high %.
- Directional attacks: tilts (up/down/neutral) + aerials (uair/dair-spike/nair),
  data-driven in `attack_state.ATTACKS`. Attack has priority from any state.
- Blast zones + stocks + respawn + winner check (GameManager autoload).

## Pending

### Gameplay feel
- [x] **Double jump** — `player.max_jumps` + `jumps_left`; `player.jump()` /
      `can_jump()`; air jump re-enters `jump_state` from jump/fall. Velocity SET
      (not add). Same strength as ground jump for now.
- [x] **Duck** — `duck_state.gd` (grounded, hold `duck`); plays `duck` anim,
      freezes horizontal, jump/attack out of it. `fall_state` now plays the real
      `fall` anim instead of the `jump` placeholder.
- [x] **Stock HUD** — `scenes/ui/stock_hud.gd` (programmatic CanvasLayer, added
      by `level_01.gd`). Builds a label per fighter from GameManager's
      `stocks_changed` signal.
- [x] **Respawn i-frames** — brief invulnerability + blink on respawn (Smash
      does this). Add an `invulnerable` flag on the fighter; `take_hit` early-
      returns while set; clear after a timer or on first action.
- [ ] **Respawn platform** — drop-in platform you stand on for a moment, instead
      of falling straight back into the fray.
- [x] **Hitlag / freeze frames** — `player.hitlag` timer freezes physics +
      `sprite.speed_scale` on hit; both fighters freeze, scaled by damage
      (`HITLAG_BASE` / `HITLAG_PER_DAMAGE`). Attacker frozen via hitbox only
      when `take_hit` reports a landed hit.
- [~] **Knockback decay / DI** — decay done: `hurt_state.KNOCKBACK_DECAY` bleeds
      off horizontal launch during hitstun (gravity owns vertical). DI (victim
      nudging trajectory) still pending.
- [ ] **Active-frame windows** — narrow the hitbox to specific frames of the
      attack anim instead of the whole animation.
- [ ] **Shield / dodge / grab** — defensive options. Big, do after HUD + i-frames.

### Camera & stage
- [x] **Camera movement** — `scenes/levels/camera.gd` on the level's `Camera2D`.
      Lerps to the fighters' bounding-box center, zooms to fit their spread +
      `margin`, clamped `min_zoom`..`max_zoom`. Level feeds targets via
      `set_targets`; skips eliminated (hidden) fighters. Frame-independent
      smoothing (`smooth_speed`). Soft-zone `deadzone` absorbs small pops (hit
      jitter). `world_bounds` Rect2 clamps the view AND floors the zoom so it
      never shows past the stage box — tune it in the Inspector.
- [ ] **Multiple stages** + a stage select.

### Flow & UI
- [x] **Main menu** — start / character select (later) / quit. Separate scene;
      `change_scene_to_file` into the level. Decide where match config (stocks)
      is chosen.
- [x] **Pause menu** + match results screen (winner from `match_over`).
- [x] **Char select + characters as inherited scenes** — REWORKED 2026-07: the
      `FighterStats`/`MoveData` .tres system was removed (no editor preview,
      opaque). Now each character = an inherited scene of `player.tscn` in
      `characters/<name>.tscn` overriding SpriteFrames/stats/`special` in the
      Inspector; basic attacks are the shared `ATTACKS` table in `attack_state`;
      full moveset resolver (jab/ftilt/utilt/dtilt + nair/fair/bair/uair/dair,
      bair = negative hitbox x via signed `_orient_hitbox`). `character_select`
      carries a `PackedScene` → `MatchConfig.p1_character` → swapped in by
      `level_01._swap_fighter()`. Authoring guide: `docs/creating-characters.md`.
      Still open: P2 picking, per-move anims, adventurer SpriteFrames.
- [x] **Specials (B moves)** — `special` input (K) + `special_state` (shared
      dispatcher, 0.3s recover, deactivates hitbox on exit) delegating to
      `player.special` (a `CharacterSpecial` subclass — the one place
      per-character code is justified). Soldier: neutral/side = fireball
      projectile (`scenes/projectiles/fireball.tscn`), up = recovery hop.

### Platform / integration
- [ ] **Steam (Spacewar appid 480) integration** — via GodotSteam (GDExtension)
      for local testing. Init the API, overlay, then P2P lobbies/matchmaking.
      This is the bridge to networked multiplayer; pairs with the netcode work.
      Do AFTER local multiplayer input (device/keyboard split) works.
- [ ] **Local multiplayer** — 2nd HumanInput on a different device/key set;
      generalize the InputSource enum / input map per player.
- [ ] **Networked multiplayer** — the long game. Rollback (preferred for a
      fighter) is a large effort; design the fighter to be deterministic and
      input-driven first (the brain abstraction already helps here).

### Polish / tech debt
- [x] Replace placeholder jump frame with real jump/fall art (`jump`, `fall`,
      `duck` anims now in `player.tscn` SpriteFrames).
- [ ] SFX + hit VFX (impact spark, launch trail).
- [ ] Tune `ATTACKS` angles/damage and `knockback_*` / `HITSTUN_*` for feel.
- [ ] Dead fighter still has an active Hurtbox after `eliminate()` (harmless in
      1v1, matters with 3+ fighters) — disable hurtbox on eliminate.

## Handoff notes (for the next session / agent)
- **Project won't compile a clean error?** One parse error in any `.gd` breaks
  ALL `class_name` registrations → flood of fake "could not find type". Find the
  ONE real syntax error. After fixing, Project → Reload Current Project.
- **`GameManager` not declared** in the editor → autoload not loaded yet; reload
  the project (it's registered in `project.godot [autoload]`).
- **Re-instance fighters** in `level_01.tscn` if `player.tscn` gained nodes they
  predate (e.g. `PercentLabel`) — an old instance won't have the new child and
  `@onready` refs will be null.
- **Combat bugs hide in `player.tscn`** (text): node tree, attached scripts,
  collision layer/mask bits, Hitbox shape `disabled`. Read it directly.
- **Tuning knobs:** `attack_state.ATTACKS` (per-move pos/angle/damage),
  Hitbox Inspector (`knockback_base`, `knockback_scale`), `player.gd`
  (`HITSTUN_BASE`, `HITSTUN_PER_PERCENT`), level Inspector (`stocks`), and the
  blast zone rectangles (drag in editor).
- **Suggested next step:** DI on top of the knockback decay → respawn platform →
  main menu. Menu + Steam are bigger and can wait until the core match feels good.
