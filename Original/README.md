# BARBREAK
### Rap Battle × Anime Action • Local Roblox Studio build

## Play in two minutes

1. Extract the project if you downloaded the ZIP. Open **BARBREAK.rbxlx** in Roblox Studio. All 15 game scripts and the four venues are already inside. Keep the file local while testing.
2. Press **Play**. Use a player session so the HUD, mixer and stage characters start.
3. Choose **Underground Club**. Keep the defaults or tap a style, your go-to line, an entrance, hometown and crew. Tap **Battle a bot**. You can also start **Practice Dojo** for adaptive difficulty.
4. Watch the entrances and coin. If the other player starts, try **Focus** three times. On your turn, choose **Gaming & Tech → Lag / Ping** and tap a line as the strip under the round number turns green. You have 16 seconds for the whole turn.
5. Play six turns. With no eligible voters, the game goes straight to the weighted scorecard. **Leave** returns to the stage picker. **FX LOW** disables the flash, camera punch, shake and cinematic cuts.
6. For human play, start Studio's **Server & Clients** test with three players. On S1, one chooses **Find a rival**, the second chooses **Challenge**, and the third taps the live stage. Spectators can switch between **Watch** and **Walk**. Use **Explore hub** at the picker to visit the physical venues.
7. Run the checks in [QA.md](QA.md) before sharing an experience. This build has not been published.

## Sound and AI

The game plays without a custom upload. A local mixer layers room tone, a crowd-like wash, timed percussion and pitched samples from Roblox's installed sound library. Those are stand-ins for bespoke foley and a recorded audience. Voices use Roblox AudioTextToSpeech. The lead time is 1.25 seconds. A late voice seeks into the current line. Failed speech leaves the caption, beat and effects running. No microphone input or voice-chat routing is used.

**To enable the included instrumental**

1. Import [AfterHours.wav](audio/AfterHours.wav) as audio under the intended Roblox owner. Grant the target experience access and wait for processing. No upload was made here.
2. In Explorer, open **ReplicatedStorage → BarBreak → Rules**. Set the empty `music` string to the approved `rbxassetid://` URI. Leave the fallback enabled until the new AudioPlayer is ready.
3. Test a full match and at least two seams of the 19.2-second loop. The timing guide is 100 BPM. The optional loop is free-running, while gameplay timing uses the server clock. Verify the downbeat against the indicator and align the uploaded asset before release.
4. For a mix pass, replace the source list and cue presets in **AudioBed** with cleared assets. Tier gains approximate relative loudness. Measure integrated LUFS separately.

The server instantly offers four authored combinations. With `Rules.useAI` enabled, Roblox TextGenerator can compose a fifth by choosing a setup, payoff and tag. Only numeric selections are accepted. The server limits generation to the first two requests per turn, ignores stale responses and never relays arbitrary model prose. Only reviewed words, topic labels and a name initial are used in lines. AI service failures leave all four choices available. Review the line bank, AI disclosures, audio permissions and platform settings for the audience before publishing.

## Source layout and rebuild

The source copies mirror the saved place. Editing a file on disk will not update that place automatically. To transfer changes, replace the matching script's Source in Studio or use the included Rojo project with a separate blank place.

| Folder under src | Explorer destination | Entry and dependencies |
| --- | --- | --- |
| shared | ReplicatedStorage / BarBreak | Rules, Topics, ParodyResolver, Timeline |
| server | ServerScriptService / BarBreak | Main (Script), Hub, StageManager, TopicRoastGenerator, AIJudgeService |
| client | StarterPlayer / StarterPlayerScripts / BarBreak | Main (LocalScript), HUD, BarToVisualController, ShowRig, Effects, AudioBed |

1. If installing manually, create the three folders named **BarBreak** with the exact casing above. Name each script after the filename before the first dot. Use ModuleScripts except for the two Main entries.
2. Start from an empty place. Remove any competing spawn, baseplate or camera controller from your test copy. Keep Workspace streaming disabled for this compact hub. The camera previews stages far from the player. Use landscape orientation on phones.
3. Server Main builds the hub when Workspace.BarbreakHub is absent and creates a single Battle RemoteEvent. The ready-made place already contains the hub. To regenerate after editing Hub, remove the generated model and its Bloom effect in a copy, then run `require(game.ServerScriptService.BarBreak.Hub).build()` in the Edit Command Bar.
4. Do not install the tests as game scripts. The JSON Schema and TypeScript definitions are export contracts. Runtime Luau has no dependency on Node, Python, HTTP services, asset plugins or paid API keys.

## Design choices and scope

- The four stages run independently on one server. A player belongs to one stage at a time. Watching requires admission so capacity and dojo invitations can be enforced. Public stages support bots or two humans. The dojo always uses an adaptive bot. The arena's bot option is an exhibition.
- The two performers are original articulated client-side characters keyed to the battlers' names and loadouts. The walkouts and reactions use scripted poses. The player's regular avatar remains parked during the duel. Stage damage is local and reversible. Audience silhouettes supplement live spectators.
- Wins and losses last for the connected session. A disconnect during play cancels the duel. The coin picks who goes first in all three rounds. A missed deadline auto-plays a low-ranked choice with a freeze penalty. Absent voters or tied votes use the rubric. Equal rubric totals produce a draw.
- The judge is deterministic. It combines wordplay, counters and timing, stage impact, and cleanliness. End-letter matches, topic continuity, line length and repetitions are proxies for rhyme, flow and reach. Difficulty changes bot choices, reaction delay and timing accuracy.
- The five level presets use 60 Hz timing, clamped shake, color grading and short holds. The close-ups use comic text, speed lines and a separate living room. Ink effects approximate inversion. There is no frame-accurate video or lip sync. The intended shared start time cannot guarantee simultaneous physical playback across devices.
- The audio gate follows the listener's character. The stage hard cut overrides the general distance table. Shared ambient room tone remains in the hub. There is no cross-stage relay of bar audio. The proximity system applies gain and filtering to a local output mix, without directional stereo positioning.

See [the QA matrix](QA.md) for exact boundaries, known gaps and how to replay the six presentations.
