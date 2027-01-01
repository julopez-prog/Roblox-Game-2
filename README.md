# BARBREAK  /  Encore

A six-round rap duel in a circular night plaza. Pick a line, land it on yellow and watch the other MC react. Walk right up to a public stage to catch a performance from the street.

[Animation guide for 11,457 bars](BARBREAK-Encore-Animation-Guide.pdf) · [Current test results](Encore/tests/Animation-checks.md) · [Open the solo Studio tour](Encore/BARBREAK-Encore-Studio-Tour.rbxlx)

Encore now chooses a setting, stage action, audience shot or outtake for each regular bar. Tier 5 triggers a signature cut every time. Earlier screenshots and the demo below predate this animation pass.

![The four stages around the microphone plaza](Media/Plaza.jpg)

**[Watch the Studio demo with sound](Media/Showcase.mp4)** · **[Open the Encore place](Encore/BARBREAK-Encore.rbxlx)** · [Play and rebuild](Encore/README.md) · [Test results](Encore/QA.md) · [Original build](Original/)

Download the repository ZIP, extract it and open `Encore/BARBREAK-Encore.rbxlx` in Roblox Studio. Press **Play → Quick Battle → Remix** for a solo round. Use **Explore hub** to watch from the pavement. This is a local Studio build. The original game remains in its own folder.

| Choose a stage | Explore as your stage MC |
|---|---|
| ![Stage picker](Media/SixRounds.jpg) | ![Rooftop performance](Media/StreetMC.jpg) |

## A bar in three scenes

The opening sends a rival through a lobby door. A recycling bin throws the profile back. The front row jumps and the floor breaks apart. Play it from **Dark Humor → Deleted Account → sixth card**.

| DJ Gold introduces the players | The room reacts |
|---|---|
| ![Host](Media/DJGold.jpg) | ![Crowd](Media/Cheers.jpg) |

| The rejection | The payoff |
|---|---|
| ![The recycle bin rejects the account](Media/Declined.jpg) | ![The floor breaks up as the front row rises](Media/FrontRow.jpg) |

## Inside Encore

- **DJ Gold** announces the players. Choose a stage, then choose a host voice and a hype level. Three-dimensional crowd members take their places behind the MCs. Seated spectators can appear as Roblox avatar portraits. A majority Wack vote triggers boos.
- **Six rounds, twelve turns.** Use the two setup looks in the plaza and on stage. Every client assembles the same visual sequence using shared time, bar text and the Remix ID.

- **Every bar gets a performance.** The server supplies movement and a vocal mood immediately. A Roblox model can refine the choices in time for the delivery. Captions, gestures and impact cues work even when speech or the model is unavailable.
- **10,000 Remix lines.** Choose places, people, animals, objects or online culture. These are combinations built around 100 measured references. Browse [the clause-by-clause animation sheet](Research/Culture/Choreography.csv).
- **Four stages.** Public rooms support human rivals, bots and an audience. The dojo adapts to the score and keeps its crowd private. Votes, counters, mic unlocks, a rotating weekly set and rematches run on the server.
- **Sound.** A local 100 BPM beat runs in Studio. Listen to [Roundhouse](Encore/audio/Roundhouse.mp3) for the alternate original production. The [audio guide](Encore/README.md#sound-and-ai) covers enabling it under the experience owner.

## Research and limits

| Study | What to inspect |
|---|---|
| [120 Roblox experiences](Research/Roblox-120/Report.html) | Open the downloaded HTML locally for the 60 matched pairs, eligibility to copy, recommendations and caveats. [Raw data](Research/Roblox-120/games.csv) |
| [1,000 battle records and field studies](Research/Battles-1000/README.md) | An expanded sample across 33 channels and observations on the host, audience and performer. |
| [500 battle videos](Research/YouTube/README.md) | Ranked public search sample, view counts, durations, channel mix and [language guidelines](Research/YouTube/Language.md). The study covers metadata only. Game lines are original. |
| [100 cultural references](Research/Culture/README.md) | English Wikipedia pageviews, survey sources, five subject groups and a repeatable audit of 10,676 distinct bank texts under fixed inputs. |

These samples guide design experiments. They cannot establish why a game succeeds or how many players recognize a joke. Studio checks, simulations and release work are separated in [QA](Encore/QA.md). The [gallery](Media/) includes earlier interface and device tests from development.
