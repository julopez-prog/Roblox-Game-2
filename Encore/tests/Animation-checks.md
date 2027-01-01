# Encore animation checks

**Two-client Studio playtest passed.** One local test server ran four six-round matches with exactly two independent player clients. Both clients dueled at the three public venues. In the private Dojo, the first client faced MC Circuit and the second accepted an invitation to watch, react and vote. The [client measurements](LivePair.json) came from the [two-client test](Multiplayer.md). The playable place excludes the test drivers.

| Venue | Music | Voiced bars with music and crowd replies per client | Animation cues per client |
|---|---|---:|---:|
| Underground Club | Turnstile | 12/12 | 27/27 |
| Neon Rooftop | Skyline | 12/12 | 27/27 |
| FlipBlox Main Arena | RoundhouseMenu | 12/12 | 27/27 |
| Practice Dojo | AfterHours | 12/12 | 26/26 |
| **Total** | **4 tracks** | **48/48** | **107/107** |

Both clients matched the scene order, performers, guide IDs and crowd response on every turn. Each venue included a full set, a stage shot, a crowd shot, a blooper and a legendary signature. The run covered 27 distinct guide IDs, with repeated selections across venues for comparison. The median difference between observed cue starts was 26 ms, the 95th percentile was 46 ms and the largest difference was 129 ms. These figures include local frame sampling delays.

Both clients registered eight host introductions with matching captions, all six crowd reply types across the matches and the same verdicts. The Dojo spectator triggered the only boo on turn four and voted for side one. Both clients recorded the 1–0 vote. The final run had zero game script errors, sound-load or rate warnings, substitute lines or observed speech and shout overlap. The separate R07554 synthesis check succeeded on both clients.

**Scope.** Client-side probes measured playback and RMS levels in Studio using the local preview files. The camera checks sampled actor positions, movement, active effects and stage return. These checks cannot establish speaker quality, perceived lip sync or continuous visibility between frames. The full catalogue was checked offline. The [earlier solo tour](LiveTour.json) used scripted events with two animated performers on one client.

## What shipped

The [shot guide](../../BARBREAK-Encore-Animation-Guide.pdf) and the runtime use 676 core texts, 10,000 Remix combinations and 781 extra name or prior-topic variants. Press **Quick Battle** to play a solo match. The main place contains 28 scripts. The automated tour is a separate test place.

| Direction | Regular | Tier 5 |
|---|---:|---:|
| Full set | 9,737 | 10,052 |
| Stage | 802 | — |
| Crowd | 573 | — |
| Blooper | 344 | — |
| Total | 11,456 | 10,052 |

C500 plays only at tier 5. A total of 10,051 lines have both a regular and a signature version. Selection varies by match.

Each entry runs a combination of reusable 3D shapes, scenery, prop paths, camera curves and actor poses. The shot book supplies the cue choices, accent word, reaction and special timing. The game interprets the directions with a limited prop and sound library. Distinct geometry traces do not prove a literal match to every detail of the prose. Speech stress uses estimated phrase position. Audio effects use mapped samples, and actual audience votes can override a scheduled reaction.

## Results on this build

| Check | Evidence |
|---|---|
| Packaging | 28 scripts compiled. All embedded sources matched disk, including Cinema under StarterPlayer and ShotList under ReplicatedStorage. |
| Catalogue | The Story and Draw checks covered 11,457 distinct texts with no missing clause art or gesture. |
| Shot rendering | AllShots.py exercised 21,508 regular and legendary takes through the game renderer with a scalar transform recorder. It checked the guide ID, mode, voice preset, effect and reaction. All 21,508 ordered draw traces differed. The test sampled 177,012 frames with 14,311,923 draw calls. Peak use was 182 of 200 parts in full mode and 125 in low mode. This is a geometry check, not a frame-rate measurement. |
| Studio frame probe | 1,188 simulated frames using native Roblox transforms. Four venue transforms, 12 entrances, 24 reactions, 36 TV runs and 52 further scene runs. The TV checks verified prop cleanup, a return to the arena or street, and changed pitch values. |
| Studio camera probe | 245 eligible regular and legendary setting combinations. Two camera aspect ratios and four times per take produced 1,960 frames. All 3,920 face centers were in view and clear of opaque pooled props after the visibility fix. This test does not check rendered text or screen-space controls. |
| Server simulation | Four simultaneous six-round matches and 48 responses. The majority-negative path booed once. Public preview, Dojo privacy, seat limits, voting, duplicate actions and verdict timing passed. |
| Sound | All ten Ogg previews decoded and matched the installed files. No fully quiet 50 ms block was found in the four music files. In Studio Play all four tracks registered during speech, with six different crowd replies and no speech overlap at the reply events. The local previews require the Studio installer. Roblox asset IDs for published music and crowd samples are still unconfigured. |
| Voice timing | MixClock.py ran the production playback logic on a simulated clock for the six tour bars at 24, 30 and 60 FPS, five audio lengths and three load delays. Before the fix, 70 of 270 lines continued into the response and 30 short delays cut the opening. The repeat found zero of each. All 24 late joins into shorter clips sought to the expected phrase position. These cases do not measure Roblox synthesis latency. |
| Tour checks | TourAudit.py compared the 28 embedded scripts in both places. Only the two Main scripts differ. A fixture built from the six tour bars resolved all 14 clause cues. The checker rejected 143 deliberate faults, including a single silent stage and a cheer during a boo. |
| Live tour | Twelve introductions matched the spoken text, all six lines showed pitch changes, and all 14 visual cues appeared in order. Every scene showed performer movement, both faces in frame, a crowd response and a camera return. No client errors, audio load warnings or failed assertions appeared in the final tour. |
| Live Quick Battle | The regular game started from the Quick Battle button and reached a 66.5 to 64.9 verdict against MC Circuit in the Practice Dojo. The [match report](LiveQuick.json) recorded six rounds, 12 voiced bars, 24 of 24 clause cues and 12 crowd replies with no overlap, client errors or audio loading warnings. Stage select showed the win and 55 XP. Achievements displayed four completed goals. |

## Defects found and fixed

- Roblox Studio read only the first section of a split XML CDATA string and truncated the menu module. The achievement comparison is now safe to embed. Both the packer and place test reject that sequence.
- Filtered host reads could leave incorrect subtitles. Shorter introductions now use the same alternate wording as the voice if the first read fails. The tour checks both captions on each stage.
- A forced break in C005 caused a speech loading warning. All six deliveries now keep the comma before its final clause.
- During Dojo turn eight both clients received a speech rejection for R07554. The voiceover now refers to a film crew. The authored caption, shot ID and camera gag stay intact. A rejected line gets one clean call to the room before falling back to captions if speech remains unavailable.
- A crowd reply could interrupt a late syllable or disappear as the choices opened. The reply now waits up to 260 ms for speech to finish, starts both crowd layers together, and can ring into the pick or vote screen. A new bar or stage exit cancels pending audio.
- The rerun lounge could disappear at low tiers or leave an MC behind. It now stays up from the first word through the payoff and seats both performers.
- Live music retained gain beyond the hard radius. The mixer now gates output while the playback clock continues.
- The projection test initially detected 83 foreground intersections. A face visibility check now fades a blocking part for that frame. The repeated test detected zero.
- Layering large props left only four spare parts at the sampled peak. Reducing optional duplicate scenery left 18 spare parts.
- Slow delivery could overlap the crowd. Playback now uses the remaining audio and stage time to adjust speed, compensates for the pitch change and keeps the opening syllable when time allows. Late spectators join shorter clips at the corresponding fraction of the line.

## Reproduction

Run these from the Encore folder with Python and Luau available.

```text
python design/compile.py
python design/pack.py
python tests/Place.py
luau tests/Core.luau
python tests/Simulate.py
python tests/Contracts.py
python tests/Draw.py
python tests/AllShots.py
python tests/MixClock.py
python tests/BuildTour.py
python tests/TourAudit.py
python tests/CheckPair.py
```

StudioFrames.py and StudioProjection.py each emit a self-contained command for Studio's Luau evaluator. AllShots.py uses the data behind the PDF in design. The audio preview installer is [Install-StudioAudio.ps1](../audio/Install-StudioAudio.ps1). No audio was uploaded to Roblox.

## Live acceptance

Open the separate [Studio tour](../BARBREAK-Encore-Studio-Tour.rbxlx) in a free Studio slot and use solo **Play**. Leave the picker alone for about two minutes. The tour runs two MC rigs in one session and never starts additional clients. The third bar uses the spectator camera. The driver is absent from the main place.

| Venue | Shots | Expected replies |
|---|---|---|
| Underground Club | C530 rerun lounge, C531 signature premiere | Ooh, run it back |
| Neon Rooftop | C397 live stage, R00001 Tokyo signature | Whoa, boo without a cheer layer |
| FlipBlox Main Arena | C005 front row | Laughter |
| Practice Dojo | C062 outtake | Oh snap |

Inspect the BARBREAK_TOUR result in Output or the TourCheck string in PlayerGui. Each run checks both introductions, the selected track during speech, vocal pitch change, effects, the expected shout and audience response, performer motion, camera framing, return to stage and the ordered visual cues. The issues list identifies the affected run and missing evidence. A CHECK result also flags client errors, speech overlap or timeout. Listen separately for clipping, natural phrasing and loop seams. The scripted boo tests presentation. The [two-client test](Multiplayer.md) exercises an actual spectator reaction and vote in the Dojo. Physical-phone performance remains unverified.

For the six-round match, run [QuickMatch.luau](QuickMatch.luau) in the client command bar during a fresh solo Play of the main place. Set `clickToJoin` to true to test the menu button. The helper chooses one card per category. The game server handles the bot, reaction selection, timing, scoring and progression. Inspect `PlayerGui.BARBREAK.QuickCheck` at the verdict. The match samples voice activity through the lip meter and checks the crowd player's playback state. The separate tour uses isolated meters for the voice and crowd buses.
