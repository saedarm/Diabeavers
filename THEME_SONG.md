# Diabeavers theme song

Every Zombies map has its secret rock song. This is Diabeavers'. Make it in Suno, drop the file in the game, and it plays on the title screen and the game-over screen.

## "Dam It All" (main version)

**Concept:** Gary sings his own Zombies easter-egg song. He's holding the dam against undead otters with a juice box in one paw, and every log he chews to save his life spikes his blood sugar.

**Turn:** the bridge is Dr. Heron reading his numbers out loud, flat and spoken over the breakdown. Then Gary comes back in louder than before.

**Hook:** "Every log I chew to save my life / is the one that's killing me tonight."

**Suno style prompt** (paste into Style of Music):

```
2009 alt-metal power ballad, video game easter egg song, drop-D chugging guitars, industrial synth stabs, music box intro, pounding double-kick drums, gothic choir pads, soaring powerhouse female rock vocal, spoken male baritone bridge, huge gang-shouted final chorus, glossy 2000s rock mix, 4/4, 140 BPM
```

**Lyrics** (paste into Lyrics, custom mode):

```
[Intro - music box, spoken low]
Round one.
The river came back wrong.

[Verse 1]
I was building something stupid and beautiful
Out of birch and spit and Sunday afternoons
Then a heron tapped a clipboard with his beak
Said "Sit down, Gary," and I knew it'd be soon

[Pre-Chorus]
Now the otters don't stay down when they should
And everything I love is made of wood

[Chorus]
Diabeavers! Hold the dam!
One more round and one more jab
Every log I chew to save my life
Is the one that's killing me tonight
Diabeavers! Till the end!
Juice box in my shaking hand
When the moose comes through the wall
Dam it, dam it, dam it all

[Verse 2]
There's a lunchbox in the pond that hums a lullaby
And a soda machine that glows when the power's on
I've got four diet colas and a Finger Prick of Doom
And a pancreas that called in sick since dawn

[Pre-Chorus]
Now the otters don't stay down when they should
And everything I love is made of wood

[Chorus]
Diabeavers! Hold the dam!
One more round and one more jab
Every log I chew to save my life
Is the one that's killing me tonight
Diabeavers! Till the end!
Juice box in my shaking hand
When the moose comes through the wall
Dam it, dam it, dam it all

[Bridge - spoken, flat male voice, fluorescent hum]
Gary.
Sit down, Gary.
You were in range thirty-one percent of the time.
That's an F, Gary.
I'm going to have to call your mother.

[Breakdown]
Round six, round seven, here come the runners
Two-fifty on the meter and I'm seeing double
Round eight, round nine, Fisherman Dale
Chew it in, chew it in, never gonna bail

[Final Chorus - gang vocals]
Diabeavers! Hold the dam!
One more round and one more jab
Every log I chew to save my life
Is the one that's killing me tonight
Diabeavers! Till the end!
Juice box in my shaking hand
When the moose comes through the wall
Dam it, dam it, dam it all

[Outro - music box returns, spoken low]
Round... one hundred.
```

## "Diabeavers Polka" (alternate version)

The game's built-in synth title music is a sad oom-pah tune in A minor. This version matches it, if you'd rather have the title screen sound like a sad county fair.

**Suno style prompt:**

```
Cleveland-style polka, sad minor-key oom-pah, button accordion lead, tuba bass on the downbeat, banjo and clarinet, off-beat snare, mournful male baritone with a sob in his voice, beer-hall gang vocals on the chorus, 1962 dance-hall room mic, 2/4, 120 BPM
```

Use the same lyrics, minus the spoken bridge, or ask Claude for polka-specific verses.

## Putting it in the game

1. In Suno, download the song as MP3 (or WAV).
2. Rename it `theme.mp3` and put it in `assets/music/` in the Diabeavers folder.
3. Optional: a second track named `game.mp3` (or `.ogg` / `.wav`) in the same folder plays during rounds instead of the synth loop.
4. Run `run.bat`. It imports new files before starting.
5. In **Settings > Music**, pick **Theme song**. The title and game-over screens play your song and loop it.

If the file isn't there, the game falls back to the synth theme, so nothing breaks.

**Rights:** if you ever put Diabeavers on itch.io or Steam, check that your Suno plan gives you commercial rights to songs you made on it. Paid plans do; songs made on the free plan don't.
