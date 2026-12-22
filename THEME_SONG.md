# Diabeavers theme song

Every Zombies map has its secret rock song. This is Diabeavers'. Make it in Suno, drop the file in the game, and it plays on the title screen and the game-over screen.

## "Diabeavers (Type 2 Till I Die)" (main version)

**Concept:** a Brooklyn drill track rapped by Gary himself, deadly serious. He wakes up, gets his type 2 diagnosis, and learns the one thing he's built to do (chew wood) is now the problem. Then the otters come back undead and he runs the pond anyway.

**Turn:** the beat drops out for a Dr. Heron skit reading Gary's numbers, flat. Gary cuts him off and the beat slams back in.

**Hook:** "Diabeavers, type 2, check the levels."

**Suno style prompt** (paste into Style of Music):

```
Brooklyn drill, sliding 808 bass glides, skittering drill hi-hat triplets, dark minor-key piano loop, eerie choir pad, hard snare on the 3, deep gravelly raspy male rap vocal, chanted call-and-response hook, ad-libs, spoken skit over a beat drop, 144 BPM half-time feel
```

**Lyrics** (paste into Lyrics, custom mode):

```
[Intro - spoken over the piano loop]
Round one.
The river came back wrong.
(Check the levels, check the levels)

[Hook]
Diabeavers, type 2, check the levels (check)
Insulin in the backpack, pen on me, no pressure (click)
Chew a log, spike my sugar, pull up to the dam (dam)
Pancreas on vacation, I don't give a dam (dam)
Diabeavers, Diabeavers, A1C high (high)
Prick the finger, slap the otter, type 2 till I die

[Verse 1]
Woke up, got my diagnosis, type 2, I'm shook
Heron with the clipboard gave me that look
Said my A1C's nine-two, I said "Doc, that's a lot"
He said "Gary, lay off the birch," I said "That's all I got"
Paper gown don't fit the tail, cold in the clinic
Count carbs in the tree rings, every bite, I'm in it
Glucose tabs in the tail pouch, juice box on deck
Metformin in the morning, prick it, then I check

[Hook]
Diabeavers, type 2, check the levels (check)
Insulin in the backpack, pen on me, no pressure (click)
Chew a log, spike my sugar, pull up to the dam (dam)
Pancreas on vacation, I don't give a dam (dam)
Diabeavers, Diabeavers, A1C high (high)
Prick the finger, slap the otter, type 2 till I die

[Verse 2]
Otters came back undead, slidin' to the pond
Spiked dam on the south side, electric on the front
Moose up in the Mill, I don't run, I just pivot
Tail slam on the block, every otter get evicted
Diet Perk-a-Cola, zero sugar, all smoke
Pump-a-Punched the Lancet, Finger Prick of Doom, no joke
Mama on the phone like "Gary, did you check your levels?"
"Ma, I'm on round thirty, I'm out here with the devils"

[Skit - beat drops out, fluorescent hum, flat male voice]
Gary.
Sit down, Gary.
Your fasting glucose was one-eighty.
Your A1C is nine point two.
That's an F, Gary. I'm going to have to call your mother.
(Gary:) Call her, Doc. Tell her I'm on round fifty.

[Verse 3 - beat slams back in]
Fasting glucose one-eighty, zombies at the door
Rebuild the dam, plus ten, and they keep sendin' more
Log toss down the hallway, ten otters in a line
Beaver Rage, sixty percent bigger, type 2 till I die

[Hook]
Diabeavers, type 2, check the levels (check)
Insulin in the backpack, pen on me, no pressure (click)
Chew a log, spike my sugar, pull up to the dam (dam)
Pancreas on vacation, I don't give a dam (dam)
Diabeavers, Diabeavers, A1C high (high)
Prick the finger, slap the otter, type 2 till I die

[Outro - spoken, piano only]
Diabeavers.
Did you check your sugar, Gary?
...Yeah. It's high.
```

## "Diabeavers Polka" (alternate version)

The game's built-in synth title music is a sad oom-pah tune in A minor. This version matches it, if you'd rather have the title screen sound like a sad county fair.

**Suno style prompt:**

```
Cleveland-style polka, sad minor-key oom-pah, button accordion lead, tuba bass on the downbeat, banjo and clarinet, off-beat snare, mournful male baritone with a sob in his voice, beer-hall gang vocals on the chorus, 1962 dance-hall room mic, 2/4, 120 BPM
```

Use the same lyrics, minus the skit; it works as a sad sing-along.

## Putting it in the game

1. In Suno, download the song as MP3 (or WAV).
2. Rename it `theme.mp3` and put it in `assets/music/` in the Diabeavers folder.
3. Optional: a second track named `game.mp3` (or `.ogg` / `.wav`) in the same folder plays during rounds instead of the synth loop.
4. Run `run.bat`. It imports new files before starting.
5. In **Settings > Music**, pick **Theme song**. The title and game-over screens play your song and loop it.

If the file isn't there, the game falls back to the synth theme, so nothing breaks.

**Rights:** if you ever put Diabeavers on itch.io or Steam, check that your Suno plan gives you commercial rights to songs you made on it. Paid plans do; songs made on the free plan don't.
