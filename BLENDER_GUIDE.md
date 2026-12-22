# Diabeavers: Blender models with Claude + MCP

**You don't need Blender to play.** Every model in the game has a placeholder made of simple shapes, so Diabeavers runs fine as a greybox right now. Play it first (`test.bat`, then `run.bat`) and fix any errors before you model anything. Blender is for replacing those shapes with real models, one at a time. The game stays playable after every model you add.

This guide follows the same pattern as the Close Encounters and Throne Down guides: each model is one `.glb` file with a fixed name (its "slot"). It assumes:

- **MCP for Blender** (ahujasid, addon 2.3+) is running on your Windows PC. Turn Poly Haven on in the MCP panel if you want its textures.
- Claude drives Blender through `execute_blender_code`, `look`, `search_assets`, `import_asset` and `generate_image`.
- The `blender-agent-assets-windows` and `blender-to-godot` skills are loaded. They hold the house rules: the review loop, freezing accepted parts, bakes, export settings and the Godot import check. This guide covers what's specific to Diabeavers.

---

## 0. Before you open Blender

1. **Play the greybox.** Run `test.bat` (should print `ALL TESTS PASSED`), then `run.bat`. Survive a round, buy something, open a door. If anything errors, fix that first; art won't help a game that doesn't start.
2. **Make the models folder.** Create `assets/models/` inside the Diabeavers project folder (next to `project.godot`). Every `.glb` goes straight in there, no subfolders.
3. **Start a Blender file for the game.** Save it as `diabeavers_art.blend` next to the project, not inside `assets/`. One file with one collection per slot keeps everything together.
4. **Set up the scene once.** Ask Claude: "Set this Blender file to metric units, scale 1.0, and make a collection per Diabeavers slot from the guide." 1 Blender unit = 1 metre.
5. **Connect Claude to Blender.** In Blender, press N, open the BlenderMCP tab and start the server (the button says Start MCP Server or Connect to Claude, depending on the addon version). In the Claude desktop app, check the Blender tools are available. Ask "What's in my Blender scene?" to test it.

---

## 1. How the game picks up a model

1. Export the model to `assets/models/<slot>.glb`, for example `assets/models/gary.glb`.
2. Run the game. The Godot output prints `[Visuals] loaded res://assets/models/gary.glb`.
3. Every place that used Gary's placeholder now shows your model. Delete or rename the file to get the placeholder back.

No code changes are needed. The loader is `Visuals.make` in `scripts/visuals.gd`.

### Size, origin and facing

- **1 Blender unit = 1 metre.** The game does **not** rescale models. Build them at the size in the slot table (section 2), or they'll look too big or too small next to the collision shapes the code uses.
- **Face -Y in Blender.** In Blender's Front view (numpad 1) you should be looking at the model's face. The game turns imported models 180° so this ends up as Godot's forward.
- **Origin on the ground**, centred under the model (between the feet for Gary and the critters, centre of the base for machines and props). The one exception is power-ups, whose origin is the centre of the bottle (the game floats them at 1 m).
- **Apply rotation and scale** before export (Ctrl+A > All Transforms).

### Keep models in separate parts

When an enemy dies, or Gary goes down for good, the game pulls the model apart into its mesh objects and lets them flop around as a ragdoll. Each **separate mesh object** becomes one floppy piece.

- Good: body, head, tail, each leg, each eye as separate objects. They fall apart nicely.
- Bad: everything joined into one mesh. It falls over as one stiff lump.
- Aim for 4 to 12 parts per character. More parts cost frame rate on high rounds when lots of enemies die at once.

This also means **don't rig characters yet**. A skinned mesh is one object, so it would ragdoll as one lump. Rigging waits for the animation code job in section 7.

### No colliders in the models

The code makes its own collision shapes (a capsule for Gary and each enemy, boxes for walls and doors). Don't add `-col` or `-colonly` objects to any Diabeavers model for now. A collider on a perk machine would block Gary but not the enemies' pathfinding, so enemies would get stuck on it.

### Markers (empties the code looks for)

Only Gary has markers. These are Blender empties with **exactly** these names. The code finds them by name, so a typo means the game stops with `missing marker <name>`.

| Empty | Parent | Blender location (x, y, z) | What the code does with it |
|---|---|---|---|
| `Head` | the root | (0, -0.05, 1.45) | Wobbles on a spring when Gary moves |
| `Pupil_L` | `Head` | (0.16, -0.38, 0.17) from the head | Jiggles like a googly eye (Gary's left eye) |
| `Pupil_R` | `Head` | (-0.16, -0.38, 0.17) from the head | Same, right eye |
| `Tail` | the root | (0, 0.35, 0.25) | Swings for the tail slap |
| `Gun` | the root | (-0.35, -0.55, 1.0) | The weapon box is attached here (Gary's right hand) |
| `Mouth` | the root | (0, -0.55, 1.25) | Reserved for carrying things |

Locations are where the placeholder has them. Move them to fit your model, but keep the parents the same. **Parent the head mesh, eyes, nose, teeth and tear under `Head`**, the pupil meshes under `Pupil_L` and `Pupil_R`, and the tail mesh under `Tail`, so they move with their marker.

---

## 2. Slots

### 2.1 Characters

| Slot | Size | Notes |
|---|---|---|
| `gary` | 1.8 m tall | The hero. Markers above. Sad dress shirt, red tie, buck teeth, huge googly eyes, one permanent tear. Fits a capsule 0.8 m wide, 1.4 m tall (plus the head). |
| `zombeaver` | 1.6 m tall | The main zombie: one of Gary's old neighbors, undead. Upright, rotting grey-green fur, torn dress shirt, arms stretched out in front, glowing yellow eyes, buck teeth. Fits a capsule 0.8 m wide, 1.6 m tall. Its head must sit above 1.05 m, because the code counts hits above that height as headshots. |
| `otter` | 1.1 m long, 0.6 m tall | Zombie otter. Low and long, mangy, glowing eyes. Headshot height 0.42 m, so keep the head up at the front. |
| `raccoon` | 0.8 m long, 0.6 m tall | Zombie raccoon thief. Bandit mask, a stolen juice box in one paw. |
| `dale` | 2.2 m tall | Zombie Fisherman Dale. Waders, bucket hat, shovel, grey-green skin. The code adds the "ZOMBIE DALE" tag above him, so don't model text. Headshot height 1.75 m. |
| `moose` | 3 m tall, 3 m long | Undead moose for moose rounds. Fits a capsule 1.8 m wide, 2.4 m tall, so keep the body inside that and let the antlers and head stick out. |
| `crew` | 2.2 × 2.2 × 3.5 m | The Undead Wildlife Removal Crew boss: a rusted orange truck with a cage on the back, a light bar, glowing headlights. The code adds the name tag. |

All zombies get **glowing eyes**: give the eyes their own material with Emission on, yellow (1.0, 0.85, 0.15), so they read in the fog. Keep each zombie in separate parts (head, body, each arm or leg), because the code sometimes knocks their legs off and they ragdoll when they die.
| `dr_heron` | 3.6 m tall | Only appears in the cutscene. Tall grey heron, white coat, stethoscope, clipboard, reading glasses on the beak. The face is where the stretched photo goes (section 3). |

### 2.2 Buyables

Every buyable has a floating price label at 2.6 m, so keep these models under about 2.4 m tall. All of them face -Y in Blender.

| Slot | Size (W × H × D) | Notes |
|---|---|---|
| `door` | 3.2 × 3.0 × 0.3 m | Fills a doorway. Wooden barricade door with a "KEEP OUT" plank. Origin bottom centre. Used for all three doors. |
| `wallbuy` | 1.4 × 0.4 × 0.05 m | A chalk outline of a gun drawn on the wall. Origin on the ground under it; model the outline centred at z = 1.5 so it sits at eye height. One model is shared by all wall weapons. |
| `box` | 1.6 × 0.7 × 0.8 m | The Mystery Lunchbox: a giant dented metal lunchbox with a question mark sticker and a thermos. |
| `pap` | 1.6 × 2.2 × 1.2 m | Pump-a-Punch: a big insulin pump bolted to a workbench, with a tube, a hopper on top and a dial. |
| `power` | 0.8 × 1.8 × 0.3 m | Breaker box on a post with a big lever. |
| `pharmacy` | 1.2 × 1.3 × 0.8 m | Pharmacy counter with a little sign. One model shared by all four counters. |
| `perk_quick_glucagon` | 1.1 × 2.2 × 0.8 m | Vending machine, orange. |
| `perk_juggerlog` | same | Red, with a log carved into the front. |
| `perk_speed_insulin` | same | Green, with a stopwatch. |
| `perk_double_prick` | same | Yellow, two lancets crossed like swords. |
| `perk_stamin_dam` | same | Gold, a running beaver silhouette. |
| `perk_metformin_mojito` | same | Mint, a cocktail glass with a pill. |
| `perk_chompy_cola` | same | Purple, giant teeth. |
| `perk_beaver_kick` | same | Brown, a beaver doing a karate kick. |
| `perk_electric_eel` | same | Electric blue, an eel shaped like a lightning bolt. |
| `melee` | 0.5 × 0.9 × 0.05 m | Chalk outline of a giant buck tooth on the Sugar Mill wall (the Big Tooth). Origin on the ground, outline centred at z = 1.5. |
| `trap` | 0.6 × 1.6 × 0.3 m | The Sugar Grinder's switch: a yellow box on the wall with a red lever. |
| `trap_grinder` | 6 × 1 × 6 m | The trap itself: a shallow pit of steel blades and sugar cubes. Origin at the centre on the ground. **The code spins the whole model**, so build it as one round thing that looks good spinning. |

Every perk machine says **DIET** across the top. That's the joke: zero sugar, all perk.

### 2.3 Power-ups and sky

| Slot | Size | Notes |
|---|---|---|
| `powerup_max_insulin` | 0.6 m | An insulin pen. Origin at its centre. The code spins it and floats it. |
| `powerup_insta_chill` | 0.6 m | An ice cube with a skull. |
| `powerup_double_dose` | 0.6 m | Two pills. |
| `powerup_sugar_rush` | 0.6 m | A sugar cube with a lit fuse. |
| `powerup_carpenter` | 0.6 m | A hammer and a log. |
| `powerup_generic_sale` | 0.6 m | A price tag that says "$0.10". |
| `powerup_copay_refund` | 0.6 m | An envelope with a check sticking out. |
| `powerup_chomp_machine` | 0.6 m | A set of wind-up chattering teeth with a minigun barrel. |
| `powerup_free_sample` | 0.6 m | A tiny paper cup of soda on a toothpick tray. |
| `sad_sun` | 10 m across | The sad sun hangs far away in the sky. A flat-shaded sphere with a drawn-on frowning face. Origin at its centre. |

Make the power-up materials **emissive** so they glow on the dark map.

### 2.4 Not slots yet (still built in code)

These are still code-built shapes and can't be replaced by a .glb until there's a code job for them (section 7): the walls, floors and pond, the dam barricade logs, the snack trees, the guns (Gary holds a coloured box), and Dr. Heron's exam room.

---

## 3. The look: cursed Divorce Horse style

The game renders at 320×240 and scales up, so detail you can't see at that size is wasted. The goal is the cheap, uncanny late-90s look from the Divorce Horse screenshot, not realism.

- **Low poly, on purpose.** Chunky shapes and visible facets. See the budgets below.
- **Stretched photo textures.** Take a real photo (beaver fur, wood grain, a white dress shirt) and project it straight onto the model with Blender's "Project From View" UV unwrap, so it stretches and smears. That smear is the style. Don't clean it up.
- **Googly eyes everywhere.** Big white spheres with black pupils, on Gary and every critter. Gary's pupils are real markers that jiggle; on enemies they're just meshes.
- **One painted tear on Gary.** A blue, glossy, slightly too big teardrop.
- **Faces:** keep them simple. For Dr. Heron's "stretched photo face", use your own face photo (you've already got samify for that), an AI image from `generate_image`, or a CC0 photo. Don't use a photo of someone who hasn't agreed to it.
- **Flat lighting is fine.** The map is at dusk with fog. Bright, saturated colours read best in it.

### Budgets

| Asset | Triangles | Texture |
|---|---|---|
| Gary | 1,500–3,000 | one 1024 atlas |
| Otter, raccoon | 500–1,000 | 512 |
| Dale | 1,000–2,000 | 512 |
| Moose, crew truck | 1,000–2,500 | 1024 |
| Dr. Heron | 1,500–3,000 | 1024 (the face can be its own 512) |
| Perk machines | 300–1,500 each | 512 each, or one shared 1024 atlas |
| Box, Pump-a-Punch, door, power, pharmacy | 200–1,500 | 512 |
| Power-ups | 100–300 | 256 |
| Sad sun | 200 | 256 |

The rules from the skills still apply: OpenGL normals, Principled BSDF plus image textures only, backface culling on, power-of-two textures.

---

## 4. Making one asset with Claude

Use the review loop from `blender-agent-assets-windows` every time. Here's what it looks like for Gary, which is also the best first asset.

1. **Reference.** Ask Claude: "Use generate_image to make three reference images of Gary from Diabeavers: a sad low-poly beaver in a white dress shirt and red tie, huge googly eyes, one tear, late-90s PC game look." Pick the one you like. Add one line on the point of the asset, like "he should look like he's about to apologize."
2. **Budget.** Claude says the cap out loud: "Gary: 3,000 triangles, one 1024 texture."
3. **Blockout.** "Build Gary as separate low-poly parts at 1.8 m tall, facing -Y: torso, shirt, tie, head, snout, two teeth, nose, two eyes, two pupils, tear, tail, two arms, two feet. Add the empties Head, Pupil_L, Pupil_R, Tail, Gun, Mouth at the guide's positions and parent the parts to them."
4. **Review renders.** Claude sets up fixed cameras once: front, side, back, three-quarter, and a close-up of the face. Each round renders to `renders/gary/round_NN/`. A fresh reviewer agent scores each part out of 10. You decide which fixes to take.
5. **Freeze what you like.** "Freeze the head and eyes." Claude won't touch them again.
6. **Textures.** "Find a beaver fur photo (or generate one), and project it onto the torso and head from the front view so it stretches." For the shirt: a white fabric photo. For the tie: a red silk photo.
7. **Check the markers.** "Check the gary markers: list every empty, its parent and location, and the triangle count." Claude prints it; you compare with the table in section 1.
8. **Export** (section 5).
9. **Play.** Run the game, look at Gary from every side, tail slap something, sprint and watch the eyes wobble. Then let a few otters kill you to check that he falls apart into pieces.
10. **Report.** Claude sends you a screenshot and the numbers before calling it done.

### Prompts for the others

- **Zombeaver:** "Build the Diabeavers zombeaver: an undead beaver, 1.6 m tall, upright, arms out in front, torn dress shirt, separate parts (body, shirt, head, 2 teeth, 2 glowing eyes, 2 arms, 2 legs, tail), head above 1.05 m, facing -Y, under 1,500 triangles. Stretched mangy-fur photo texture tinted grey-green, emissive yellow eyes."
- **Zombie otter:** "Build the Diabeavers zombie otter: 1.1 m long, low and mangy, separate parts (body, head, 4 legs, tail, 2 glowing eyes), head up at the front above 0.42 m, facing -Y, under 1,000 triangles."
- **Perk machines:** "Build one Diet Perk-a-Cola vending machine 1.1 × 2.2 × 0.8 m, facing -Y, with a big DIET sign on top and a logo panel on the front. Then make 8 copies named perk_quick_glucagon and so on, each with the colour and logo from the guide." Export each one separately.
- **Dr. Heron:** "Build Dr. Heron: 3.6 m tall grey heron in a white coat, long legs, reading glasses on the beak, clipboard, facing -Y. Put a flat plane on the face for a stretched photo." Then pick the face photo yourself.

---

## 5. Export and check

Once per Blender session, check the exporter's real parameter names (Blender 5.x may differ):

```python
print([p.identifier for p in bpy.ops.export_scene.gltf.get_rna_type().properties])
```

Select the slot's collection (all its parts and empties), then:

```python
bpy.ops.export_scene.gltf(
    filepath=r"<project>\assets\models\gary.glb",
    export_format="GLB",
    export_yup=True,
    export_apply=True,
    use_selection=True,
    export_extras=False,
)
```

Then from the project folder:

```
godot --headless --path . --import
run.bat
```

Read the import output for errors. In the game, look for:

- The model faces the way it walks. If it walks backwards, it was modelled facing +Y; turn it 180° in Blender, apply rotation, export again.
- It's the right size next to the placeholders you haven't replaced yet.
- For Gary: the eyes jiggle, the head wobbles, the tail swings on V, and he falls apart into pieces when he dies.
- For enemies: they fall apart into pieces when killed.

---

## 6. Order of assets

Most visible first. Gary goes first because he proves the whole pipeline (Blender → .glb → Godot → screen) and you see him every second.

1. **`gary`.** Proves the pipeline, the markers and the ragdoll.
2. **`zombeaver`.** The zombie you see most. Then `otter`.
3. **`perk_juggerlog`**, then the other 7 machines as copies. Cheap, colourful, and they make the map look like a real Zombies map.
4. **`box`** and **`pap`**.
5. **`raccoon`**, **`dale`**.
6. **`door`**, **`wallbuy`**, **`pharmacy`**, **`power`**.
7. **`moose`** and **`crew`**.
8. **`dr_heron`**, with the stretched photo face.
9. **The six power-ups.**
10. **`sad_sun`.**

---

## 7. Code jobs still needed for the art

These are game-code jobs, not Blender jobs. Ask Claude for them in Claude Code when you get there.

1. **Animations.** The code doesn't play any animations yet; everything moves with code wobble. When it does, use these action names (`_loop` where it repeats): Gary `idle_loop`, `walk_loop`, `sprint_loop`, `slap`, `chew_loop`, `drink`, `down`. Enemies `walk_loop`, `chew_loop`, `attack`. Dr. Heron `idle_loop`, `point`, `sigh`. That job also needs ragdoll support for rigged models, so wait to rig until then.
2. **Weapon slots.** One .glb per gun (`w_lancet`, `w_sugar_glider`, `w_insulinator`, `w_a1c_47`, `w_type2_tommy`, `w_dam_buster`, `w_pancreas_ray`, `w_thunder_dam`), attached at Gary's `Gun` marker instead of the box, with an upgraded look after Pump-a-Punch.
3. **Map slots.** Let the wall segments, floors, pond, barricade logs and snack trees load .glb files too (`wall_2m`, `barricade_log`, `tree_birch`, `tree_willow`, `pond`).
4. **Turn wall weapons to face the room.** Right now the chalk outlines on east and west walls face the wrong way.
5. **Pixelated 3D textures.** Set nearest-neighbour filtering on imported textures so photo textures get chunky pixels like Divorce Horse.
6. **Dr. Heron's office as a slot** (`doctor_office`), so the cutscene room can be modelled too.

---

## 8. Poly Haven: free textures, props and sky

Poly Haven (polyhaven.com) is CC0, so it's free for anything, including selling the game. It has no animals, so Gary and the zombies are still yours to model. It's the fastest way to make everything else look real.

There are three kinds of asset, and each goes in a different place.

### 8.1 Textures (no Blender needed)

The walls, floors, ground, trees, dam logs and mud are still built in code, but they now pick up textures from `assets/textures/<slot>/`. To use one:

1. On polyhaven.com, pick a texture, choose **1K** and **JPG**, and download it (or use the Blender MCP `search_assets` / `import_asset` tools and copy the images out of the downloaded folder).
2. Make the slot's folder, for example `assets/textures/floor_lodge/`.
3. Drop in the colour, normal and roughness images **with Poly Haven's file names as they are** (`..._diff_1k.jpg`, `..._nor_gl_1k.jpg`, `..._rough_1k.jpg`). The game recognises those names. Use the **nor_gl** normal map, not nor_dx.
4. Run `run.bat`. The game prints `[Visuals] texture floor_lodge: [...]`, and the floor is textured. Delete the folder to go back to the flat colour.

1K is plenty: the game renders at 320x240, and with the chunky pixel look on, textures are drawn with nearest filtering for that crunchy late-90s look. Textures tile in world space, so you never have to UV anything.

| Slot | What it covers | Search Poly Haven for |
|---|---|---|
| `ground` | the grass outside the buildings | grass, forest ground, leaves |
| `grass_pond` | the Pond's floor | grass, meadow |
| `water` | the pond and the boat slip | water textures are rare there; wet mud or dark pebbles work too |
| `floor_lodge` | the Lodge floor | wood planks, old planks |
| `floor_pharmacy` | the Pharmacy floor | tiles, linoleum, terrazzo |
| `floor_office` | Dr. Heron's Office floor | tiles, carpet |
| `floor_boathouse` | the Boathouse floor | weathered planks, dock |
| `floor_mill` | the Sugar Mill floor | concrete, factory floor |
| `wall` | every wall | wood siding, planks, brick |
| `bark` | dam logs, built dam walls, thrown logs, willow trunks | bark, tree bark, log |
| `bark_birch` | birch trunks | birch bark |
| `leaves` | tree tops | leaves, moss |
| `mud` | mud-packed dams | mud, wet soil |

### 8.2 Props (through Blender)

Poly Haven models come into Blender through the MCP `import_asset` tool. These decoration slots only appear in the game once their .glb exists; there are no placeholders, so the map looks the same until you add them:

| Slot | Where it shows up | Search Poly Haven for |
|---|---|---|
| `prop_log_pile` | Pond corner, Lodge | log pile, firewood, wood logs |
| `prop_stump` | the Pond | tree stump |
| `prop_rock` | the Pond | rock, boulder |
| `prop_barrel` | Boathouse, Sugar Mill | barrel |
| `prop_crate` | Pharmacy, Sugar Mill | wooden crate, crate |
| `prop_canoe` | the Boathouse slip | boat, canoe |
| `prop_sugar_sacks` | the Sugar Mill | sack, bag |
| `prop_exam_table` | Dr. Heron's Office | table, bench |
| `prop_shelf` | the Pharmacy | shelf, shelving |

Steps for each one:

1. Ask Claude: "Search Poly Haven for a log pile and import the best one."
2. Scale it to real size, set its origin on the ground at its centre, and have it face -Y.
3. Ask Claude to check the triangle count. Poly Haven models are often 10,000-100,000 triangles, which is far too many for this game. Have Claude add a Decimate modifier and bring each prop under about 2,000 triangles. At 320x240 nobody will notice.
4. Export with the section 5 settings to `assets/models/prop_log_pile.glb`.

Props have no collision; Gary walks through them. Keep them against walls and out of walkways.

Poly Haven models also make good starting points for slots that aren't props: a Poly Haven barrel or crate can be the base of a perk machine, and a Poly Haven bench can be the Pump-a-Punch workbench.

### 8.3 Sky

Download any Poly Haven HDRI at **1K**, in HDR or EXR format, rename it `sky.hdr` (or `sky.exr`), and put it in `assets/sky/`. The game uses it as the sky and to light the scene. A dusk or night HDRI fits best; the fog stays on top of it.

### 8.4 Two more model slots

| Slot | Size | Notes |
|---|---|---|
| `player_dam` | 3 × 1.5 × 0.6 m | The dam wall Gary builds with G. Separate log objects (about 4), because the game hides logs one at a time as zombies chew it. Origin on the ground at the centre. |
| `thrown_log` | 1.6 m long | Log Toss. One log lying along X; the code spins it. Origin at the centre. |

### 8.5 Credits

Poly Haven doesn't require credit, but add a line to `assets/CREDITS.md` for each asset anyway (name, link, CC0). It's polite and it keeps track of where things came from.

---

## 9. Animations, guns, voice and the easter egg models

### 9.1 Animations (now played by the code)

Name Blender actions exactly like this. The game plays whichever ones exist; anything missing falls back to the code wobble, so you can add them one at a time. Actions ending in `_loop` loop.

| Model | Action names |
|---|---|
| `gary` | `idle_loop`, `walk_loop`, `sprint_loop`, `chew_loop` (rebuilding, snacking, the valve), `slap`, `slam`, `throw`, `drink`, `down`, `die` |
| zombies (`zombeaver`, `otter`, `raccoon`, `dale`, `moose`, `crew`, `golem`) | `walk_loop`, `run_loop` (sprinters), `crawl_loop` (lost its legs), `chew_loop` (at a dam or wall), `attack`, `rise` (climbing out of the ground), `die` |
| `dr_heron` | `idle_loop`, `talk_loop`, `point` (when the CRT graph is up) |

**Rigged models and death:** once a model has a skeleton, the game stops pulling it apart into pieces. It plays `die` where the model stands (or tips it over if there's no `die`), then removes it after a few seconds. So unrigged models ragdoll, rigged models need a `die` action.

Rig Gary with the markers from section 1 still in place: parent `Head`, `Tail`, `Gun`, `Mouth` and the pupils to the right bones so they follow the animation.

### 9.2 Gun models

One .glb per gun, attached at Gary's `Gun` marker. The barrel points -Y in Blender, the grip is at the origin. Add an empty named **`Muzzle`** at the barrel tip for the muzzle flash. A `_pap` version is used after Pump-a-Punch if it exists; otherwise the normal model stays.

| Slot | Gun | Look |
|---|---|---|
| `w_lancet` / `w_lancet_pap` | The Lancet / The Finger Prick of Doom | A lancing device turned pistol |
| `w_sugar_glider` | Sugar Glider | SMG with a flying-squirrel stock |
| `w_insulinator` | The Insulinator | Pump shotgun made from an insulin pen |
| `w_a1c_47` | A1C-47 | Rifle with a glucose meter for a sight |
| `w_type2_tommy` | Type 2 Tommy | Drum-mag gun, the drum is a candy tin |
| `w_dam_buster` | Dam Buster | Launcher that fires rolled-up logs |
| `w_pancreas_ray` | Pancreas Ray | Retro ray gun with a glowing pancreas in a jar |
| `w_thunder_dam` | Thunder Dam | Big brass air cannon with a beaver tail fan |
| `w_chomp_machine` | Chomp Machine | Minigun whose barrels are wind-up chattering teeth |

Keep each gun under 1,500 triangles.

### 9.3 Easter egg models

| Slot | Size | Notes |
|---|---|---|
| `golem` | 4 m tall | The Glucose Golem: a lumpy pile of pink sugar crystals with a glowing syrup core and two glowing eyes. Headshot height 2.6 m. Separate crystal chunks ragdoll beautifully. |
| `quest_strip` | 0.3 m | A glucose test strip, glowing pink. The code spins and floats it. |
| `quest` (shared by the valve and microscope) | | Not split yet; the valve and microscope use placeholders. Ask for separate slots when you want to model them. |

### 9.4 Voice recordings

Voice lines use Windows text-to-speech until you record your own. Drop a file in `assets/voice/` with one of these names (.ogg, .wav or .mp3) and it replaces the robot voice:

- `heron_01.ogg` to `heron_12.ogg`: Dr. Heron's lines in order (the first line is silence, so start with `heron_02` = "Gary.").
- `heron_quest.ogg`: the microscope line.
- `gary_rage`, `gary_down`, `gary_door`, `gary_low`, `gary_high`, `gary_cured`: Gary's barks.

---

## Appendix: pre-export checklist

- [ ] Built at the size in the slot table, 1 unit = 1 metre.
- [ ] Faces -Y (Front view shows the face).
- [ ] Origin on the ground, centred (power-ups: centre of the bottle).
- [ ] Rotation and scale applied.
- [ ] Separate mesh parts (4 to 12 for characters), not one joined mesh, not rigged.
- [ ] No `-col` / `-colonly` objects.
- [ ] Gary only: `Head`, `Pupil_L`, `Pupil_R`, `Tail`, `Gun`, `Mouth` empties, named exactly, parented as in section 1.
- [ ] Under the triangle budget; textures power-of-two at the listed size.
- [ ] Principled BSDF + image textures only; backface culling on.
- [ ] Exported to `assets/models/<slot>.glb` with the slot's exact name.
- [ ] `godot --headless --path . --import` runs with no errors, and the game prints `[Visuals] loaded ...`.
- [ ] Checked in the game: right way round, right size, falls apart when it dies.
- [ ] Any outside photo or asset is CC0, yours, or AI-made, and has a line in `assets/CREDITS.md`.
