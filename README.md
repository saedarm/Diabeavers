# Diabeavers

Gary the beaver just got diagnosed with type 2 diabetes. Then the sugar mill upstream leaked something into the river, and everything in it came back wrong.

A third-person, round-based zombie survival game in the style of Call of Duty Zombies:
- Hold the dam barricades against undead zombeavers, otters, raccoons and Fisherman Dale.
- Buy guns off the walls and gamble at the Mystery Lunchbox.
- Drink Diet Perk-a-Colas and Pump-a-Punch your Lancet into the Finger Prick of Doom.
- Keep your blood sugar in range the whole time.

Dr. Heron checks your numbers every 5 rounds.

Godot 4 (GDScript), Windows desktop, keyboard and mouse or Xbox controller. Greybox: placeholder shapes until Blender models land in `assets/models/` (see `BLENDER_GUIDE.md`). All sound is synthesized in code; your own theme song can replace the music (see `THEME_SONG.md`).

## Run, test, export
- `run.bat`: imports new assets, then starts the game. Set `GODOT` to your Godot exe if `godot` isn't on PATH.
- `test.bat`: headless tests (blood sugar, weapons, points, perks, round rules, settings, data checks).
- `export.bat`: builds `export\Diabeavers.exe`. Needs Godot's export templates installed once (Editor > Manage Export Templates > Download and Install).

## Controls
| Action | Keyboard / mouse | Xbox |
|---|---|---|
| Move / sprint | WASD / Shift | Left stick / click |
| Look / shoot / zoom | Mouse / LMB / RMB | Right stick / RT / LT |
| Reload | R | RB |
| Tail slap | V | B |
| Switch weapon | 1-3, wheel | Y |
| Buy, hold to rebuild dam or snack, upgrade a full dam | E | X |
| Build a dam wall (hold, let go to place) | G | LB |
| Log Toss | T | Right stick click |
| Tail Slam | jump, then tail slap | A, then B |
| Beaver Rage (when full) | H | Back |
| Fast pen / long pen / glucose tab / juice | Q / F / Z / X | D-pad up / right / down / left |
| Jump, next line at Dr. Heron's | Space | A |
| Skip Dr. Heron | Enter | Back |
| Pause | Esc | Start |

Prompts on screen switch between keys and Xbox buttons based on what you touched last. On a controller, holding LT pulls your aim gently toward the nearest zombie.

## Beaver stuff
**Logs.**
- Chew a tree down (hold E) for 2 logs and some sugar.
- Gary carries up to 6, stacked on his back. Trees grow back every round.

**Dam walls.**
- Hold G to see a ghost wall in front of you; let go to build it, for 3 logs.
- Walls block zombies and Gary. Zombies that hit one stop and chew it down.
- Build up to 6, to plug doorways or funnel zombies into a line.

**Dam upgrades.**
- Walk up to a full dam and press E.
- **Mud-pack** (2 logs, 250): twice the logs.
- **Spike** (3 logs, 500): zombies take damage for every log they chew.
- **Electrify** (1000, needs power): zaps every zombie waiting at it.

**Lodge safe room.**
- In the Lodge, pay 1500 and 4 logs to seal its dams and doorway for 30 seconds.
- Then the zombies rip it open.
- You can use it once every 3 rounds.

**Beaver powers.** Each one burns blood sugar, and none work if it would drop you under 70, so a little high is useful now.
- **Tail Slam:** jump, then tail slap in the air. Gary slams down and knocks back everything within 4 m. Costs 25 sugar.
- **Log Toss:** T throws a spinning log that bowls through a whole line of zombies. Costs 1 log and 10 sugar.
- **Beaver Rage:** a meter that fills from kills, faster from headshots and tail slap kills.
  - When it's full, press H. Gary grows 60% bigger for 12 seconds and can't be hurt.
  - Every tail slap one-shots, and he moves faster.
  - It burns 3 sugar a second.

## Challenge modes and trophies
Pick a mode on the title screen. Your best round is saved per mode.

| Mode | Rules |
|---|---|
| Normal | The way Dr. Heron intended |
| Denied Coverage | No insulin pens at all |
| Tail Only | No guns; tail slaps do double damage |
| Sugar Rush | Sugar moves twice as fast; powers cost half; rage fills twice as fast |
| Glass Pancreas | One hit and you're down; no Quick Glucagon |

There are 14 trophies, from reaching round 10 to curing the river. The title screen shows which ones you have.

## The easter egg
There's a secret quest. The pause menu's NOTES line gives cryptic hints. Finish it and Gary's pancreas comes back from vacation, plus some very nice rewards.

## Voice
Dr. Heron and Gary talk, using Windows text-to-speech by default. Record your own lines to replace any of them (`BLENDER_GUIDE.md` section 9.4). Voice can be turned off or down in Settings.

## The zombies
- **Zombeavers:** the basic zombie. Gary's old neighbors.
- **Zombie otters:** faster and weaker, from round 2.
- **Raccoons:** from round 3. They steal a supply instead of hitting you, until you have nothing left.
- **Zombie Dale:** from round 6. Three times the health, hits twice as hard.
- **Moose rounds:** every 7th round is all undead moose. They smash barricades in one hit. Clearing the round drops Max Insulin and sometimes a Free Sample.
- **Undead Wildlife Removal Crew:** a boss truck every 10th round.

Zombies either chew through a dam barricade from outside or claw out of the ground inside a room you've opened. Early rounds are slow walkers; sprinters show up from round 5 and take over by round 10. Explosions can take a zombie's legs and leave it crawling. Headshots do double damage and pay 100 points. They groan, and you can hear where.

## Points
| Action | Points |
|---|---|
| Starting points | 500 |
| Hit | 10 |
| Kill | 60-150 by type |
| Headshot kill | 100 |
| Tail slap kill | 130 |
| Each log chewed back into a dam | 10 |

Dr. Heron's grade every 5 rounds pays A 1500, B 1000, C 500, D 250, F nothing.

## The map
| Room | Door | What's there |
|---|---|---|
| Pond | start | Quick Glucagon, Sugar Glider (wall), Mystery Lunchbox, 3 dams, snack trees |
| Lodge | 750 | Juggerlog, Speed Insulin, The Insulinator (wall), the safe room switch, 2 dams |
| Pharmacy | 1000 | Double Prick, Stamin-Dam, A1C-47 (wall), supply counters, 1 dam |
| Dr. Heron's Office | 1250 | Power switch, Pump-a-Punch, Metformin Mojito, Chompy Cola, Beaver Kick, 1 dam |
| Boathouse | 1000 | Electric Eel-ixir, Type 2 Tommy (wall), 2 dams |
| Sugar Mill | 1500 | Big Tooth (3x tail slap), the Sugar Grinder trap (1000), 2 dams |

The Mystery Lunchbox can turn up in the Pond, Lodge, Pharmacy, Boathouse or Mill. Sometimes it gives you a sad stuffed beaver, refunds you and waddles off to another room.

## Weapons
| Weapon | Where | Pump-a-Punched |
|---|---|---|
| The Lancet | start | The Finger Prick of Doom |
| Sugar Glider | Pond wall, 1000 | Sugar Crash Glider |
| The Insulinator | Lodge wall, 1200 | The Insulin Terminator |
| A1C-47 | Pharmacy wall, 1500 | A1C-47: Fasting Edition |
| Type 2 Tommy | Boathouse wall, 1800 | Type 2 Tommy: Tubular |
| Dam Buster | Lunchbox | Dam It All |
| Pancreas Ray | Lunchbox (wonder) | Pancreas Ray: Beta Cell Edition |
| Thunder Dam | Lunchbox (wonder) | Thunder Dam: Flood Warning |

Every gun has its own sound, recoil and muzzle flash.

## Diet Perk-a-Colas (max 4; all but Quick Glucagon need power)
| Perk | Cost | Does |
|---|---|---|
| Quick Glucagon | 500 | Get back up once when you go down |
| Juggerlog | 2500 | 5 hits instead of 3 |
| Speed Insulin | 3000 | Reload twice as fast |
| Double Prick | 2000 | Faster fire, 1.5x damage |
| Stamin-Dam | 2000 | Move 25% faster |
| Metformin Mojito | 1500 | Blood sugar moves half as much |
| Chompy Cola | 1500 | Chew twice as fast, tail slap twice as hard |
| Beaver Kick | 4000 | Third weapon slot |
| Electric Eel-ixir | 2000 | Reloading zaps everything near you |

## Power-ups
Max Insulin (refill ammo), Insta-Chill (one-hit kills), Double Dose (double points), Sugar Rush (everything explodes, your sugar spikes), Dam Good Carpenter (rebuild every dam), Generic Brand Sale (Lunchbox costs 10), Copay Refund (free points), Chomp Machine (30 seconds of minigun), Free Sample (a free perk, moose rounds only).

## Blood sugar
- **Under 70:** slow, shaky, dark edges.
- **40 or under:** you go down.
- **Over 250:** faster, but blurry, and your aim sways.

Chewing (logs and trees) raises it. Moving, sprinting and slapping burn it. Getting hit spikes it.

## Poly Haven
Drop Poly Haven textures into `assets/textures/<slot>/` (file names as downloaded), a 1K HDRI at `assets/sky/sky.hdr`, and props as `assets/models/prop_*.glb`. The game picks them up on the next `run.bat`. `BLENDER_GUIDE.md` section 8 lists every slot and what to search for.

## Settings
From the title screen or the pause menu:
- **Audio:** Master, Music and Sound effects volume; music choice (your theme song, synth, or off).
- **Controls:** mouse and stick sensitivity, field of view, invert Y, controller aim assist.
- **Display:** screen shake, chunky pixel look (320x240) or sharp 3D, fullscreen.
- **Game:** Dr. Heron cutscenes on/off, tips on/off, voice lines on/off and voice volume.
- **DEFAULTS** resets everything.

Settings, best rounds, trophies and lifetime stats are saved in `user://diabeavers.cfg`.

## Releasing
`STORE_PAGE.md` has the itch.io page text, a screenshot list, a shot-by-shot trailer plan and a release checklist.

## Files
- All numbers are in `scripts/tuning.gd`. All jokes are in `scripts/puns.gd`.
- The pixel font is Silkscreen (SIL Open Font License, `assets/fonts/OFL.txt`).
