# BARBREAK Encore

![Microphone monument in the hub](../Media/Center.jpg)

[Animation guide](../BARBREAK-Encore-Animation-Guide.pdf) · [Two-client playtest results](tests/Animation-checks.md) · [Watch the earlier Studio replay](../Media/Showcase.mp4) · [Earlier four-client verification](QA.md) · [Original choreography data](../Research/Culture/Choreography.csv)

## Play a round

1. Open [BARBREAK-Encore.rbxlx](BARBREAK-Encore.rbxlx) in Roblox Studio. Press **Play** to start the character, HUD, sound and camera. The file includes 28 scripts and the plaza.
2. Tap **Quick Battle** for first mic against a bot. To customize your entrance, choose a stage first. Pick a style, go-to line, entrance, crew, hometown, host voice, hype level and street look. Try **Max glaze** for the biggest introduction. The gold-hatted host introduces one player at a time. Practice Dojo adjusts difficulty as you play.
3. On your turn, tap **Remix** and pick a category to see six lines. Or try **Gaming & Tech → Lag / Ping**. Select a line on yellow. You have 16 seconds including navigation. A missed turn auto-plays a line with a penalty. While your rival picks, try three **Focus** taps to soften camera shake.
4. After six rounds (12 turns), eligible audience members have 15 seconds to vote. With no eligible voters the rubric decides immediately. Ties in votes use the same rubric. A tied score is a draw. Choose **Rematch** within 12 seconds. Both human rivals must agree.
5. In **Explore hub**, follow a crosswalk toward a public stage. Inside 39 studs, a live performance or an idle exhibition appears with captions, sound and gestures. At 44 studs the preview closes. **Take the mic** replaces the exhibition. **Join crowd** enters a real audience. A passerby has no ballot. The dojo stays private.
6. For two-player testing, start **Server & Clients** in Studio with **2 clients**. On a public stage, pick **Find a rival** on one client and **Challenge** on the other. In the Dojo, start a bot match, then use **Invite** to bring the second client into the audience. Have that player accept the invitation and watch at least half the match to vote. Tap **Cheer** or **Wack** in the first 1.5 seconds of a bar. Only one reaction counts per viewer and bar. Boos require a majority of the seated audience at the start of that bar. See the [two-client test steps](tests/Multiplayer.md).

The comic menu includes a microphone locker, achievements, help and separate controls for camera effects, music, voice and sound effects. Use landscape orientation on phones.

## Cinematics

ShotList maps game text or a Remix ID to its guide entry. Cinema samples the scene from the server clock. Public-stage previews follow the active cut automatically. A seated spectator can choose **Walk** to keep control. Low effects retains the main action and drops secondary copies. Both MCs return to the venue for the crowd reply.

Use the [single-session tour instructions](tests/Animation-checks.md) to check all four stages with one local Studio session. The first and second MC are articulated stage rigs.

## Playing the joke

![Host options](../Media/HostSettings.jpg)

- Choose **Dark Humor → Deleted Account** and the sixth card to reproduce the disappearing lobby, rejected profile and rising front row. This combination is always available even when model requests fail.
- **Story** maps normalized phrases to scenes and decodes each Remix ID into a setup, online subject and ending. **Illustrate** draws animated 3D objects in the space between the rappers. Exaggerated hits move the stage boards, eject debris and restore the floor for the next turn. Different bars combine recurring motifs. The geometry uses 115 object types and 28 motions. The pictures are generated in Luau without external image assets.
- **Room** seats up to 12 fan figures at once. With larger groups the seated roster rotates. It uses Roblox headshots when available and stylized block faces for unavailable or simulated accounts. No real-world face data is collected. Anyone in range of a public show receives the same bar and crowd reaction, even without occupying a seat.
- **Street look** switches the character between Cyan cap and Cherry spikes. The choice follows you from the setup screen into Explore and the stage in this session. Visible movement follows the underlying Roblox character to keep its normal physics. The choice is cosmetic.
- The host has four deliveries and four praise settings. The introduction card shows hometown, crew and record. Each performer gets 5.6 seconds for an introduction. If synthesis of an introduction fails, the host tries a preset style and hometown announcement. The card remains visible. Crowd voices use separate playback and effects volume. Live cheering can boost a score. Simulated crowd noise never casts a vote.

## Sound and AI

Every accepted line gets an immediate server plan. **Timeline** divides it into clauses. **Delivery** assigns a mood, a moving pose, energy and an accent to each performance. **Director** asks Roblox TextGenerator to act as voice coach and choreographer in one request. It accepts constrained numeric choices through 150 ms after the scheduled start. Late or unusable responses leave the initial plan in place. A variation pass avoids repeating the previous opening move and mood, including the speaker’s own previous turn. The bot checks openings and punchlines from the current match before selecting its response.

- Six moods shape pitch, pace, gain, head tilt and movement intensity. The six gestures are point, sweep, uppercut, shrug, bounce and salute. The original 54 prop codes remain in the study export. Story supplies the expanded live scenes. Scripted articulated MCs perform the battle while player avatars stay parked. People in the Remix bank are text references only.
- Standard topics offer four base lines and a fifth authored or rotating line immediately. Where the sixth card is free, a model can assemble an option from preset phrases on the first two requests. The server verifies the offered text and index. Set `Rules.useAI = false` for fully local selection and direction. The judge uses a fixed scoring formula in either mode. The lyric card shows the performance mood. A separate notice covers model assistance. Review the [Roblox AI guidance](https://create.roblox.com/docs/generative-AI) and complete the content questionnaire before publication.
- English speech uses Roblox AudioTextToSpeech. No live microphone, voice imitation or arbitrary typed lyrics are involved. The lead is 1.25 seconds. Late speech seeks forward. Unavailable or filtered speech leaves the authored caption, motion, beat and cues running. Timing and facial animation are approximate.
- The local 100 BPM backing uses pitched Roblox sounds, percussion, room ambience and a bass and lead pattern during the show. Heavy impacts briefly duck the beat. It works without an audio upload. Each client listens to one stage. The mixer uses distance and filtering without directional stereo placement.

### Studio preview and production audio

Run [Install-StudioAudio.ps1](audio/Install-StudioAudio.ps1) locally to install the ten preview files for the current Studio version. RoundhouseMenu plays on the menu and at the Main Arena. Turnstile, Skyline and AfterHours cover the Club, Rooftop and Dojo. When no track is available the local backing pattern takes over. Only Studio reads the local preview paths. A published experience needs permitted asset IDs in Rules.music and Rules.audioIds.


1. Preview [Roundhouse Menu MP3](audio/RoundhouseMenu.mp3) or [WAV](audio/RoundhouseMenu.wav). [After Hours](audio/AfterHours.wav) is an alternate. Import the chosen WAV under the experience owner, grant access to the experience and wait for processing.
2. Set the empty `music` field in **ReplicatedStorage → BarBreak → Rules** to the approved `rbxassetid://` URI. The local beat is used until the track loads. The WAV has not been uploaded.
3. Check at least two loop boundaries and alignment with the yellow indicator. The menu loop runs 38.4 seconds and the three stage loops run 19.2 seconds each at 100 BPM. Check the final mix and loudness before release.

## Progression and measurement

| Action | XP |
|---|---:|
| Select a bar manually | 5 |
| First weekly line of the week | 10 extra |
| Finish a battle with a manual pick | 15 |
| Win that battle | 10 extra |
| Cast an eligible vote | 5 |

Six mics unlock at 0, 30, 70, 110, 160 and 220 XP. There are ten achievement goals. Four three-line packs rotate on Thursday UTC. Revert **Season** to undo a pack change. The optional early Mint chip pass is disabled with `premiumPassId = 0`. All looks can be earned. No purchase was made.

Studio stores progress for the session and exposes `BB_` attributes on the player. Outside Studio a published game uses `BarbreakEncore_1` with periodic saves every 90 seconds and on departure and shutdown. Load failure leaves progress temporary. Validate saves with a separate test experience before release.

Compare the share of new sessions reaching the first manual bar within 20 seconds (including the longer introductions), first counters, crowd stays, votes, rematches and next-day returns. **Career** sends custom events including FirstLineSeconds, FirstLineWithin20, FirstCounter, DirectionAI, DirectionLocal, EarlyExit, StayedForVerdict, WatchedRematch and DayOneReturn. Keep population and observation windows comparable. Count unique players when estimating retention. Studio sessions cannot establish retention.

[Custom events](https://create.roblox.com/docs/production/analytics/custom-events) · [Data stores](https://create.roblox.com/docs/cloud-services/data-stores) · [Passes](https://create.roblox.com/docs/production/monetization/passes) · [Language notes](../Research/YouTube/Language.md)

## Source and rebuild

The saved place is ready for local Play. Disk edits require a new sync. Use [Rojo](default.project.json) with a separate blank place or copy the matching sources into these three **BarBreak** folders.

| Source | Roblox service | Contents |
|---|---|---|
| src/shared | ReplicatedStorage | Delivery, ParodyResolver, Rules, Season, ShotList, Story, Timeline, Topics |
| src/server | ServerScriptService | Main (Script), AIJudgeService, Career, Culture, Director, Hub, StageManager, TopicRoastGenerator |
| src/client | StarterPlayer / StarterPlayerScripts | Main (LocalScript), AudioBed, BarToVisualController, Cinema, Effects, HUD, Illustrate, Ink, Marquee, Props (legacy), Room, ShowRig |

Use ModuleScripts except for the two Main scripts. Remove competing spawns, baseplates and cameras in your blank copy. Keep Workspace streaming disabled for distant previews. Server Main creates the Battle remote and builds the hub if absent. To regenerate the map in a copy, remove the generated BarbreakHub model and its Bloom effect and run `require(game.ServerScriptService.BarBreak.Hub).build()` in Edit. Tests, schemas and research exports stay outside the game.

[Source comparison and test steps](QA.md) · [Remix methodology](../Research/Culture/README.md) · [Earlier build](../Original/)
