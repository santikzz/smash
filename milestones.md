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
- [ ] **Stock HUD** — show lives per fighter on screen (currently console-only).
      CanvasLayer + a small control per fighter; read counts from GameManager
      (expose a getter or a `stocks_changed` signal).
- [ ] **Respawn i-frames** — brief invulnerability + blink on respawn (Smash
      does this). Add an `invulnerable` flag on the fighter; `take_hit` early-
      returns while set; clear after a timer or on first action.
- [ ] **Respawn platform** — drop-in platform you stand on for a moment, instead
      of falling straight back into the fray.
- [ ] **Hitlag / freeze frames** — tiny pause on hit for impact (both fighters
      freeze a few frames scaled by damage).
- [ ] **Knockback decay / DI** — directional influence; let the victim nudge
      their trajectory (a real Smash mechanic, optional/advanced).
- [ ] **Active-frame windows** — narrow the hitbox to specific frames of the
      attack anim instead of the whole animation.
- [ ] **Shield / dodge / grab** — defensive options. Big, do after HUD + i-frames.

### Camera & stage
- [ ] **Camera movement** — follow + zoom to frame both fighters (Smash-style
      dynamic camera). Camera lives on the LEVEL, never the fighter (see CLAUDE
      gotcha). Lerp position to the fighters' midpoint, zoom to fit their spread
      with margins and clamps.
- [ ] **Multiple stages** + a stage select.

### Flow & UI
- [ ] **Main menu** — start / character select (later) / quit. Separate scene;
      `change_scene_to_file` into the level. Decide where match config (stocks)
      is chosen.
- [ ] **Pause menu** + match results screen (winner from `match_over`).
- [ ] **Char select + a real 2nd character** — needs the stats Resource (.tres)
      split (weight/speed/jump/moveset/sprites) before a 2nd char is worth it.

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
- [ ] Replace placeholder jump frame with real jump/fall art.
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
- **Suggested next step:** Stock HUD (makes matches readable) → respawn i-frames
  → camera. Menu + Steam are bigger and can wait until the core match feels good.
