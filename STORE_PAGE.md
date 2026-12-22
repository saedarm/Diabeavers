# Diabeavers: store page, trailer and release plan

For when the game runs and has real art. itch.io first (free or pay-what-you-want), Steam later if people like it.

## itch.io page

**Title:** Diabeavers

**Tagline:** A beaver with type 2 diabetes holds the dam against the undead. Check your sugar.

**Short description (for the itch.io card):**
Round-based zombie survival starring Gary, a beaver who just got diagnosed with type 2. Chew logs back into the dam, drink Diet Perk-a-Colas, Pump-a-Punch your Lancet, and keep your blood sugar in range while undead otters chew through the walls.

**Full description:**

Gary the beaver woke up, got his diagnosis, and went home. Then the sugar mill upstream leaked something into the river, and everything in it came back dead.

- Hold six rooms against endless rounds of zombeavers, zombie otters, raccoons that steal your juice boxes, Zombie Fisherman Dale, undead moose and the Undead Wildlife Removal Crew.
- Chew logs back into the dam barricades for points. Upgrade them with mud, spikes and electricity. Build your own dam walls anywhere.
- Manage your blood sugar the whole time. Chewing raises it, moving burns it. Too low and you go down. Too high and your aim goes sideways.
- Beaver powers that cost sugar: Tail Slam, Log Toss and Beaver Rage.
- Wall guns, the Mystery Lunchbox, Pump-a-Punch, nine Diet Perk-a-Colas, a sugar grinder trap, and a secret quest to cure the river.
- Dr. Heron checks your numbers every 5 rounds. He is not proud of you.
- Five challenge modes, 14 trophies, an original theme song.
- Keyboard and mouse or Xbox controller.

Gary has diabetes; the game doesn't make fun of people who do. The jokes are about a beaver whose whole life is chewing wood finding out wood is now the problem.

**Tags:** zombies, survival, wave-based, third-person shooter, comedy, beaver, low-poly, retro, controller support, singleplayer

**Price:** free or pay-what-you-want with a $3 suggestion for the first release.

**Platform:** Windows. Build with `export.bat`, zip the `export` folder, upload.

## Screenshots to take (5 to 8)

Take these at the chunky pixel look, 1280x960 window, after Blender models and Poly Haven textures are in:

1. Title screen with the rainbow DIABEAVERS logo.
2. Gary at a dam barricade, mid-chew, zombies on the other side.
3. A wide shot of the Pond at round 10 with the HUD visible (tally marks gone, round number, perk icons).
4. Beaver Rage: giant Gary mid-tail-slap.
5. Dr. Heron's office, CRT graph on screen, the F grade subtitle.
6. The Mystery Lunchbox spinning.
7. A Log Toss bowling through a line of zombeavers.
8. The Glucose Golem climbing out of the pond.

## Trailer (45 to 60 seconds)

Use the theme song. Cut on the beat. Record with OBS at 1280x960.

| Time | Shot | Audio |
|---|---|---|
| 0:00 | Black screen, Dr. Heron's office light flickers on | Fluorescent buzz |
| 0:03 | Dr. Heron, slow zoom: "Gary. Sit down, Gary." | His voice line |
| 0:08 | Title card: DIABEAVERS | Hook drops in |
| 0:10 | Gary chewing a log into a dam, sugar meter climbing | "Chew a log, spike my sugar" |
| 0:15 | Zombeavers climbing out of the ground | Verse |
| 0:20 | Fast cuts: wall gun buy, Lunchbox spin, Diet Perk-a-Cola, Pump-a-Punch | Verse |
| 0:30 | Tail Slam, Log Toss, Beaver Rage | Hook |
| 0:38 | Moose round: a moose smashes a dam | Beat drop |
| 0:42 | The Glucose Golem rises | Silence, then one hit |
| 0:45 | Gary low on sugar, screen darkening, drinks a juice box | "Did you check your sugar, Gary?" |
| 0:50 | Logo, "Windows. Keyboard or controller." itch.io link | Outro |

## Release checklist

- [ ] `test.bat` passes and 30 rounds play without a crash.
- [ ] Gary and the zombeaver have real models (BLENDER_GUIDE.md order).
- [ ] At least the floors, walls and bark have Poly Haven textures.
- [ ] Theme song in `assets/music/theme.mp3`, and your Suno plan allows commercial use.
- [ ] `assets/CREDITS.md` lists Poly Haven assets, the Silkscreen font (OFL) and the song.
- [ ] `export.bat` builds `Diabeavers.exe`, and it runs on a second PC.
- [ ] 5+ screenshots and the trailer.
- [ ] itch.io page: description, tags, screenshots, trailer, a 630x500 cover image.
