# Diabeavers theme song

Every Zombies map has its secret rock song. This is Diabeavers'. Make it in Suno, drop the file in the game, and it plays on the title screen and the game-over screen.

## "Diabeavers (Type 2 Till I Die)" (main version)

**Concept:** an arena-rock power ballad sung by Gary himself, played completely straight. He wakes up, gets his type 2 diagnosis, and learns the one thing he's built to do (chew wood) is now the problem. Then the otters come back undead.

**Turn:** the bridge is Dr. Heron reading his numbers out loud, flat and spoken over the quiet part. Then Gary comes back in a key higher and louder than ever.

**Hook:** "Diabeavers! Type 2 and undead!"

**Suno style prompt** (paste into Style of Music):

```
1988 hair-metal power ballad, arena rock, piano intro, clean chorus-pedal guitar arpeggios, huge gated-reverb drums, soaring wailing male rock tenor, stacked harmony backing vocals, spoken deadpan male baritone bridge, key change into the last chorus, screaming guitar solo, lighter-in-the-air anthem, glossy 1980s stadium mix, 4/4, 76 BPM
```

**Lyrics** (paste into Lyrics, custom mode):

```
[Intro - solo piano, spoken low]
Round one.
The river came back wrong.

[Verse 1]
Woke up, got my diagnosis
Type 2, in a paper gown that wouldn't fit my tail
Dr. Heron read my A1C like a weather warning
Said, "Gary, all that birch is why your pancreas is pale"

[Verse 2]
Now I count my carbs in tree rings
Prick my finger every time I chew a log
The pharmacist knows me by my buck teeth and my insulin
And the otters came back dead out of the fog

[Pre-Chorus]
Glucose tabs in my tail pouch
Blood sugar's climbing, so am I

[Chorus]
Diabeavers! Type 2 and undead!
Insulin in my backpack and a juice box by my bed
Diabeavers! Check my sugar, hold the dam!
My pancreas quit on me, but my teeth don't give a dam
Every log I chew to save my life
Is the one that spikes my sugar tonight
Diabeavers! Diabeavers!
Type 2 till I die, I'm a Diabeaver

[Verse 3]
They put me on Metformin and a Diet Perk-a-Cola
I tried to give up birch, but willow tastes like sin
My mother keeps on calling, "Gary, did you check your levels?"
"Ma, I'm on round thirty, can I call you when I win?"

[Pre-Chorus]
Glucose tabs in my tail pouch
Blood sugar's climbing, so am I

[Chorus]
Diabeavers! Type 2 and undead!
Insulin in my backpack and a juice box by my bed
Diabeavers! Check my sugar, hold the dam!
My pancreas quit on me, but my teeth don't give a dam
Every log I chew to save my life
Is the one that spikes my sugar tonight
Diabeavers! Diabeavers!
Type 2 till I die, I'm a Diabeaver

[Bridge - piano only, spoken, flat male voice, fluorescent hum]
Gary.
Sit down, Gary.
Your fasting glucose was one-eighty.
Your A1C is nine point two.
You were in range thirty-one percent of the time.
That's an F, Gary.
I'm going to have to call your mother.

[Guitar Solo]

[Breakdown]
Fasting glucose one-eighty, zombies at the door
A1C of nine point two and they keep on sending more
Prick it, pen it, chew it in
Diabeavers never quit

[Final Chorus - key change up, gang vocals]
Diabeavers! Type 2 and undead!
Insulin in my backpack and a juice box by my bed
Diabeavers! Check my sugar, hold the dam!
My pancreas quit on me, but my teeth don't give a dam
Every log I chew to save my life
Is the one that spikes my sugar tonight
Diabeavers! Diabeavers!
Type 2 till I die, I'm a Diabeaver

[Outro - solo piano, spoken low]
Round... one hundred.
...Did you check your sugar, Gary?
```

## "Diabeavers Polka" (alternate version)

The game's built-in synth title music is a sad oom-pah tune in A minor. This version matches it, if you'd rather have the title screen sound like a sad county fair.

**Suno style prompt:**

```
Cleveland-style polka, sad minor-key oom-pah, button accordion lead, tuba bass on the downbeat, banjo and clarinet, off-beat snare, mournful male baritone with a sob in his voice, beer-hall gang vocals on the chorus, 1962 dance-hall room mic, 2/4, 120 BPM
```

Use the same lyrics, minus the spoken bridge and guitar solo.

## Putting it in the game

1. In Suno, download the song as MP3 (or WAV).
2. Rename it `theme.mp3` and put it in `assets/music/` in the Diabeavers folder.
3. Optional: a second track named `game.mp3` (or `.ogg` / `.wav`) in the same folder plays during rounds instead of the synth loop.
4. Run `run.bat`. It imports new files before starting.
5. In **Settings > Music**, pick **Theme song**. The title and game-over screens play your song and loop it.

If the file isn't there, the game falls back to the synth theme, so nothing breaks.

**Rights:** if you ever put Diabeavers on itch.io or Steam, check that your Suno plan gives you commercial rights to songs you made on it. Paid plans do; songs made on the free plan don't.
