> This file records earlier builds. See the [current animation checks](tests/Animation-checks.md) for this release and the remaining live tests.

# Encore verification  /  six-round edition

## Studio multiplayer

Two simulated Roblox players dueled on the Underground Club stage. One spectator joined the audience, and one entered Explore 22 studs from the stage. These were four independent Studio clients connected to a local server. A temporary driver picked lines and tapped reactions through the same Battle remote as the menu. The driver is only in the tests directory. It is excluded from the saved game.

[Watch the 19-second Studio reel with sound](../Media/Showcase.mp4) · [Inspect the four client measurements](tests/FourClients.json) · [Read the choreography sheet](../Research/Culture/Choreography.csv)

| Final multiplayer sample | Rapper A | Rapper B | Seated spectator | Street listener |
|---|---:|---:|---:|---:|
| Custom host introductions heard by the client | 2 | 2 | 2 | 2 |
| Spoken bars playing with positive volume | 12/12 | 12/12 | 12/12 | 12/12 |
| Distinct clause positions drawn | 26/26 | 26/26 | 26/26 | 26/26 |
| Crowd replies and shout playbacks | 12 | 12 | 12 | 12 |
| Only boo, by turn | 4 | 4 | 4 | 4 |
| Nonzero RMS and playing bass, sampled frames | 991/991 | 988/988 | 991/991 | 993/993 |
| Game errors or sound-load warnings | 0 | 0 | 0 | 0 |

Each client saw the same door, bin and rising audience on turn one. Nine turns received timely model direction. Three used the local plan. The vote was 0–1 and all clients named the second rapper the winner. Each client bound a spectator ID, and the street listener detected its walking MC. The mix was positive on all 3,963 sampled performance frames. These frame counts exclude introductions, picking and voting. They are not FPS figures. Studio also reported unrelated plugin-icon fetch errors, counted separately in the JSON.

### What changed during testing

1. The first session reached the verdict with 12 voice playbacks on each client. Simultaneous host synthesis generated a client rate warning. The two requests were staggered.
2. The next test had 11/12 lead playbacks per client. The logs also showed HTTP 429 responses during the early chant preloads. We removed bulk chant preloading, load only the crowd response selected after the reaction window and use playback controls to fit the voice within the time available.
3. The last four-client run passed the checks above. The final solo review removed a redundant choice heading, moved the information card clear of the host, varied the host pitch and reduced effect levels during speech. These presentation changes were tested in solo Studio after the multiplayer run.
4. The included video uses a scripted Studio replay with fictional players. [Stems](tests/Stems.luau) verified nonzero output separately from the host, MC, bass, backing mix and crowd. Each measurement came from a temporary Roblox AudioAnalyzer. The user-facing game contains no test drivers.

Run `python tests/CheckSession.py` to check the stored report. The [test setup](tests/Multiplayer.md) describes how to generate another report.

## Test coverage

| Check | Result and scope |
|---|---|
| Saved place | Parsed the local XML and compared all 26 embedded scripts with their source copies. The 26 include the previous prop library for compatibility. |
| Choreography | The fixed-input bank produced 10,676 plans containing 21,917 spoken clauses. No selectable clause used the emergency fallback. Including alternate initials and previous topics, 10,813 plans passed. |
| Visual coverage | The code exercised 115 object names, 28 actions and 702 distinct object/action pairs. Each full plan had a distinct sequence of parameters and geometry fingerprints in the offline sample. The test recorded 2,630,073 primitive draws at three points per clause including the fracture overlay. The peak illustration with fracture used 58 pooled pieces. The pool has 200 parts shared with the rest of the show. |
| Interpretation | Two bars can reuse the same bin, crown or other motif. The fingerprint checks differences in model placement, timing and size. A passing fingerprint does not guarantee every combination will look equally distinctive or convey every figure of speech. |
| Core and Remix | Six timeline fixtures, 736 base combinations, weights, substitutions and scoring. All 80,000 combinations of Remix ID and bar type produced both gestures and a mood. The 20,000-gesture study histogram uses bar type 1. |
| Simulation | Four concurrent twelve-turn matches with mock services, 24/30/60/4 caps, private invites, voting and timeout, duplicate rejection, rematch consent, rotation, XP, store merge, previews and exhibition priority. |
| Export contracts | Six Studio fixtures checked against JSON Schema with unsafe mode rejected. TypeScript checked in strict mode. |
| Release work | Test physical phones, streaming, full rooms, regional TTS availability, real avatar thumbnail retrieval, requests under load, cloud persistence and final loudness. The four-client test runs on one computer. It is not a device performance benchmark. No game or audio was published to Roblox. |

A voice sample records the playback flag and audible gain on the client. The meter covers the entire bus. Neither measures pronunciation, end-to-end intelligibility, every sample of speech or physical device volume. TTS can still be unavailable or moderated. A seat binding proves the spectator ID arrived, while Studio test IDs may have no avatar thumbnail.

| Recycle bin | Breakaway stage |
|---|---|
| ![Declined](../Media/Declined.jpg) | ![Front row](../Media/FrontRow.jpg) |

### Reproduce the checks

- Run `python tests/Place.py` to compare source and place. Then run `python tests/Draw.py` and `python ../Research/Culture/audit.py` with the Luau CLI executable as an optional last argument. Draw uses a scalar transform recorder, not screenshots. The audit compares the game bank with the study CSV files.
- Run [StoryReel](tests/StoryReel.luau) in the **Server** Command Bar during solo Play at the menu. Expect a lobby portal, a trash can rejecting a file, then the front audience row jumping. This reproduces the reported example without waiting for the relevant topic to be picked.
- In a new solo session, use [QuickMatch](tests/QuickMatch.luau) in the **Client** Command Bar to play all six Remix groups in the dojo. Leave it running for 152 seconds. Read PlayerGui → BARBREAK → Log and Meter.
- The [four-client test instructions](tests/Multiplayer.md) explain the temporary server and client scripts. Never install these in a live experience.
- The [entrance tour](tests/StageTour.luau) bypasses the normal match timer and shows all twelve entrances in pairs at the four stages.

## Six core bars

The inputs below exercise the **compiler**. The reel uses the same beat sequences, with revised lines for cases 1 and 2. Roblox filtered the first original TTS line in testing. The second live line puts the heavy gag on the order. The original strings are offline fixtures. Do not send the whole export to voice or captions. Only the resolved text is presentation copy.

| ID and reference input | Beats • tier • frames per impact | Expected picture | Sound cue order |
|---|---|---|---|
| 1. You smell like poo, and you will cry boohoo. | 2 • T3 • 2 | Green plumes and flies, then twin tear jets and a puddle | Squelch → sob → crowd |
| 2. You are so fat, you eat McDonald’s 24/7. | 3 • T5 • 3 | 2.4× torso and cracks, WcBurgir carton, then couch, TV, clock and changing sky | Sub → crunch → tick with pre-lap |
| 3. Your aim is laggy like dial-up in 2004. | 2 • T2 • 1 | Four updates per second on the target, signal bars and pixel fragments | Modem → laugh |
| 4. You said I’m broke? Look at your own chain! | 2 • T4 • 2 | Coins, then the last gag travels back to the speaker. With no previous bar the coins return. | Scratch → shatter |
| 5. I’m the king of the board, checkmate every move. | 2 • T3 • 2 | Tiled grid and a giant descending king | Stone → brass |
| 6. Your career ended before Round 1 even started. | 1 • T4 • 2 | Cartoon tombstone and dust | Organ → crowd swell |

Cue names describe the intended sound design. The local build uses pitched stock transients, noise and percussion. A full foley and loudness pass remains open.

## Reproduce the tests

1. From this folder run `luau tests/Core.luau`. The last line should report 736 variants. The standalone Luau CLI is only needed for offline tests.
2. Run `python tests/Simulate.py` with Luau on PATH, or supply its executable as the next argument. The harness loads StageManager unchanged inside a simulated clock, player service and remote. It creates and removes a temporary test file.
3. With Python jsonschema installed, run `python tests/Contracts.py`. Run `tsc --strict --noEmit schemas/BarAnimationSpec.ts` for the type declarations. The JSON file contains two reusable definitions under $defs and a BarAnimationSpec root.
4. In a fresh Studio solo **Play** session, wait at the stage picker. Select the **Server** context and paste the contents of [StudioReel.luau](tests/StudioReel.luau) in the Command Bar. Do not join a match or press Leave during the reel. Watch for the six numbered beats above on the arena, then a return to the hub. This skips matchmaking and does not award scores.
5. In a separate normal match, select the lead line from Stink / Hygiene, Fast-Food Parody, Lag / Ping, Flip Last Bar, Skill Issue or Career Funeral. Compare captions, speech and the first visible response. Confirm the old effects disappear before the next turn. Repeat with FX LOW.
6. In the **Client** Command Bar, run [MeasureMix.luau](tests/MeasureMix.luau) during a normal session. Start a match and play through the verdict. Compare the summary with the sampled results above. Check speakers or a proper audio capture separately.

## Boundary and multiplayer checks

Use a local test server with real clients for these acceptance checks. The simulation covers game logic only. Distances use the HumanoidRootPart relative to each center at Y = 4.

| Stage | Center X, Z | Seats | Attendance radius | Vocal cutoff | All stage audio off |
|---|---|---|---|---|---|
| Underground Club | 0, −66 | 24 | 55 | 75 | 75 |
| Neon Rooftop | −66, 0 | 30 | 65 | 80 | 85 |
| FlipBlox Main Arena | 0, 66 | 60 | 80 | 80 | 110 |
| Practice Dojo | 66, 0 | 4 invited | 45 | 45 | 45 |

- **Isolation.** Start different topics on two stages. Watch one. Verify the other stage never sends captions, punches or voices. In Walk mode cross 45, 55, 75, 80, 85 and 110 studs where applicable. Beyond 45, expect simplified cutaways. Voices are full through 55 unless the stage cuts sooner. Beyond 55, expect 55/distance and a 1,200 Hz low-pass. At the stage hard limit the mix closes. Moving past it releases the seat. Check the pulsing hub marker.
- **Time and votes.** Join before the coin, stay inside the attendance radius and cheer within 1.5 s. Compare a viewer arriving in turn twelve. Only the first should see a glowing ballot. Verify one vote per eligible viewer over 15 seconds, no self-voting, automatic resolution without eligible spectators, and a weighted tiebreak. The final scores should sum the 35/25/25/15 parts.
- **Input.** Try three focus taps, a wave, a taunt, timer expiry, an out-of-turn request and a mid-match quit. Expect the 15% shake reduction, a freeze penalty on expiry and release of the stage after abandonment. Cycle through all 12 entrances. Verify the first player keeps opening each round.
- **Venue.** Watch for hardwood cracks and cone movement, rooftop glass fragments and sign motion, hydraulic dip, truss and confetti, or dojo mat waves and wood splinters. Verify all restore after the hit. The stage uses stylized reversible geometry.
- **Continuity.** On failed TTS and absent music, listen for the uninterrupted room bed. For T3–5, inspect Bed.Volume for ~0.501× gain for 220 ms. Check the scheduled pre-lap at 380 ms versus the cut at 490 ms. Capture the mixed output, check for silent spans and measure loudness against −16/−14/−12/−10/−8 LUFS targets. Try poor network conditions and delayed voice generation. Exact millisecond sync is not certified.
- **Device.** Profile a physical mid-range phone for at least three full matches. Target 16.7 ms per frame at 60 Hz. Compare FX LOW, repeated heavy hits, a saturated crowd and spectator movement. Confirm no growth in the effect pool and check tap targets on the smallest supported screen.
