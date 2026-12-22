# Plan: Diabeavers (from intent.md 2026-12-21, rebuilt as Zombies mode 2026-12-22)

## Decisions
- Structure: endless Call of Duty Zombies-style rounds. The dam logs are the window boards: enemies chew them out, Gary chews them back in for points.
- Dr. Heron every 5 rounds; Space skips a line, Enter skips the visit, and a title-screen toggle skips all visits. His grade pays bonus points.
- Map: the Pond (start) plus the Lodge, Pharmacy and Dr. Heron's Office, opened with points. Power switch in the Office.
- Replayability: escalating rounds, special moose rounds and boss rounds, random Mystery Lunchbox, random power-up drops, saved best round and total kills.

## Approach
One Godot 4 project, GDScript, everything built in code. Pure logic lives in RefCounted classes with headless tests: `BloodSugar`, `Supplies`, `Weapon` (ammo, Pump-a-Punch, box pool) and `Run` (points, perks, power-ups, round scaling, save file). The map's walls sit under a NavigationRegion3D baked at startup and rebaked when a door opens; enemies walk straight to their barricade, then path to Gary on the navmesh. Shooting is hitscan from the camera. Every model goes through `Visuals.make`, so a Blender .glb drops in with no code change.

## Files
- `scripts/tuning.gd` numbers, `scripts/puns.gd` jokes
- `scripts/blood_sugar.gd`, `supplies.gd`, `weapon.gd`, `run.gd`: pure logic (tested)
- `scripts/main.gd`: rounds, spawning, buying, power-ups, game over
- `scripts/map.gd`, `barricade.gd`, `buyable.gd`, `tree.gd`: the level
- `scripts/gary.gd`, `enemy.gd`, `powerup.gd`
- `scripts/hud.gd`, `menu.gd`, `doctor.gd`, `sfx.gd`, `ragdoll.gd`, `visuals.gd`
- `tests/run_tests.gd`

## Assets (the contract between code and Blender)
Loaded from `assets/models/<name>.glb` if present, otherwise the placeholder. Markers are Blender empties with these exact names. Models face -Y in Blender.

| Asset (glb name) | Used by | Markers | LOD0 tris |
|---|---|---|---|
| `gary` | gary.gd, doctor.gd | `Head`, `Mouth`, `Tail`, `Gun`, `Pupil_L`, `Pupil_R` (pupils under Head) | 3,000 |
| `zombeaver` | enemy.gd | none (head above 1.05 m for headshots) | 1,500 |
| `otter`, `raccoon` | enemy.gd | none | 1,000 |
| `dale`, `moose`, `crew` | enemy.gd | none | 2,500 |
| `dr_heron` | doctor.gd | none | 3,000 |
| `sad_sun` | main.gd | none | 300 |
| `door`, `wallbuy`, `box`, `pap`, `power`, `pharmacy`, `melee`, `trap` | buyable.gd | none | 500-1,500 |
| `perk_<id>` (9 machines, e.g. `perk_juggerlog`) | buyable.gd | none | 1,500 |
| `powerup_<id>` (9, e.g. `powerup_max_insulin`) | powerup.gd | none | 300 |
| `trap_grinder` | trap.gd | none (the code spins it) | 1,500 |

Enemies fall apart into ragdolls by splitting their model into its mesh parts, so keep models in a few separate mesh objects (body, head, legs) rather than one merged mesh.

## Order of work (done)
1. Pure logic + tests. 2. Map, barricades, navmesh. 3. Gary movement, shooting, melee, rebuild. 4. Enemies and rounds. 5. Buyables. 6. Power-ups. 7. HUD, menus, Dr. Heron, sound.

## Polish pass (2026-12-22, Sam's request)
- Real zombies: undead zombeavers (new base enemy), otters, raccoons, Dale, moose; ground risers inside opened rooms; walkers to sprinters by round; crawlers from explosions; headshots; groans with 3D sound; goo and dirt particles.
- Two more rooms (Boathouse, Sugar Mill), the Sugar Grinder trap, Big Tooth melee upgrade, Electric Eel-ixir perk, three more power-ups (Copay Refund, Chomp Machine, Free Sample).
- Gun feel: per-gun sounds, recoil, muzzle flash light, impact dust and ricochets, screen shake, per-gun placeholder lengths, slow-mo when Gary goes down.
- Settings menu (audio buses, music choice, sensitivity, FOV, invert, aim assist, shake, pixel look, fullscreen, cutscenes, tips, defaults), saved to user://diabeavers.cfg.
- Silkscreen pixel font, round tally marks, perk icons, floating point popups, onboarding tips, headshot stats on game over.
- Theme song support (THEME_SONG.md: Suno prompt + lyrics; drop theme.mp3 in assets/music), synth theme fallback.
- export_presets.cfg + export.bat; run.bat imports new assets first.

## Dams, powers, Poly Haven (2026-12-22, Sam's picks)
- Logs from chewed trees (2 each, carry 6, shown on Gary's back); more trees in the Lodge, Boathouse and Mill.
- Build dam walls anywhere (G/LB, 3 logs, max 6); zombies chew them. Not in the navmesh on purpose.
- Barricade upgrades: mud-pack, spike, electrify (power). Lodge safe room: seal for 30 s, every 3 rounds.
- Beaver powers that burn sugar: Tail Slam (jump + slap), Log Toss (T/RS click), Beaver Rage (meter, H/Back).
- Poly Haven: texture slots in assets/textures/<slot>/ (Poly Haven file names recognised, world triplanar, nearest filtering in pixel look), sky HDRI in assets/sky/, decoration props that appear only when their .glb exists.

## Missing pieces added (2026-12-22, Sam's request)
- Animation playback for Blender actions (Gary, zombies, Dr. Heron) with the code wobble as fallback; rigged models play `die` instead of ragdolling.
- Gun model slots `w_<id>.glb` / `w_<id>_pap.glb` at the Gun marker, with a Muzzle empty.
- Voice lines: Windows TTS (DisplayServer.tts_speak) for Dr. Heron and Gary's barks, replaced by recordings in assets/voice/ when present.
- Easter egg "Cure the River": 3 test strips, microscope (needs power), hold the syrup valve, kill the Glucose Golem; reward all perks, PaP, 5000 points, pancreas 100%.
- Challenge modes (Denied Coverage, Tail Only, Sugar Rush, Glass Pancreas) with best round per mode; 14 trophies with a title-screen list and in-game popups.
- STORE_PAGE.md: itch.io text, screenshots, trailer plan, release checklist.

## Risks / things likely to break
- Never run in Godot yet (downloads blocked in the build environment). Expect a first round of script errors.
- Runtime navmesh baking: if enemies stand still inside the map, check the bake (Debug > Visible Navigation).
- Many ragdolls at once on high rounds may cost frame rate; lower the 2.5 s lifetime in `enemy.gd` if so.

## Proof it works
- `test.bat` prints `ALL TESTS PASSED`.
- `godot --headless --path . --quit` prints no script errors.
- `run.bat`: survive round 1, buy the Pond wall weapon, open the Lodge, see Dr. Heron after round 5.
