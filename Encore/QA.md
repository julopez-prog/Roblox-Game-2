# BARBREAK Encore verification

## What ran

| Check | Result | Scope |
|---|---|---|
| Saved place | Pass | Parsed the local XML and compared each of the 23 embedded scripts with its source. All runtime scripts compiled with Luau. |
| Final solo dojo match | Pass | Quick practice reached the weighted verdict, 77.7 to 89.8. Six distinct lines. The local plan arrived on every turn. Five AI refinements arrived within the allowed time. Two of the three player bars received AI refinements. The player’s three choices used Places, Animals and Online. |
| Delivery | Pass in this sample | The six effective moods were Cool, Triumphant, Playful, Cool, Triumphant and Fired up. TTS reported playback on 6/6 turns at a sample 1.97 seconds after the bar event. This checks playback state. It cannot establish perfect pronunciation, sync, or full playback of every line. |
| Audio and visible effects | Sampled pass | The same Studio session recorded 3,900 render frames in 65.0 seconds, 59.99 FPS, zero silent RMS readings and minimum software RMS 0.001782. Visible Ink peaked at 65/120 in every-sixth-frame sampling. The beat used the local mix. Effects other than Ink have separate costs. |
| Walk-up shows | Pass in solo Studio | Moved a test player close to the Club and Rooftop. Saw and heard a hosted performance without occupying a seat. Near the private dojo, both voice gains were zero and the show was hidden. Taking the mic replaced the exhibition. After correcting a brief transition gap, a club run including preview and stage changes recorded 0 zero-RMS frames out of 5,088, with minimum 0.000369. All six club speech samples were playing. |
| Final presentation tests | Pass in solo Studio | The server logged all six presentations followed by all 12 entrances across four venues. Checked the reactions, mood label and audience ballot on the client. The tours restored the test character to the hub. |
| Core bank | Pass offline | Six reference timelines, 736 base combinations, substitutions, gates, weights, scoring and ballot rules. The distinct text audit fixes the initial and previous topic. It checks 676 strings across base, weekly, extra and model-arranged options. |
| Remix | Pass offline | 10,000 distinct texts, two clauses each. All 80,000 line and bar-type combinations produced both gestures and a mood. The 20,000-gesture histogram uses bar type 1. The planner rejected invalid model codes and avoided repeat moods and openings in 50 repeated-input tests. |
| Controls and progression | Sampled pass | Earlier Encore Studio runs covered loadout selection, weekly and AI choices, a rematch, goals, 40 XP and a second mic. The landscape phone emulator check preceded the final plaza changes. A manual Quick Battle reached its first line in 17.19 s. The final scripted dojo test measured 16.33 s from player join, including harness setup. |
| Four stages at once | Pass with mock services | A simulated clock drove four simultaneous matches with 24/30/60/4 seats. Covered dojo invitations, spectators joining late, 15-second voting, forgery and duplicate rejection, no-voter fallback, rematch consent, reactions, XP, store merge, rotation and exhibition preemption. |
| Export contracts | Pass | Six Studio fixtures validated against JSON Schema with unsafe mode rejected. TypeScript compiled in strict mode. |
| Release tests | Open | Physical phones, real concurrent clients and full rooms, high latency, all-line speech moderation, cloud persistence, analytics, passes, imported audio seams and final loudness. No experience or audio was published to Roblox. |

| Playful delivery | Reversal |
|---|---|
| ![Playful reaction](../Media/Playful.jpg) | ![Rebuttal](../Media/Reverse.jpg) |

### Repeat the Encore checks

- Run `python tests/Place.py` to compare the saved script sources. The check ignores whitespace at the outer edges of a script.
- Run `python ../Research/Culture/audit.py` with a Luau CLI executable as an optional last argument. The script invokes Culture and Dialogue, compares with the two CSV exports and checks the Wikipedia totals.
- Start a clean single-player session and run [QuickMatch](tests/QuickMatch.luau) once in the **Client** Command Bar with the menu open. Leave it alone for 65 seconds. The output includes the initial plan, accepted AI changes, pitch, speech samples and meter summary. The client also exposes the strings in PlayerGui → BARBREAK → Log and Meter. Each fresh run draws new lines.
- Run [StageTour](tests/StageTour.luau) from the **Server** Command Bar at the picker. It cycles through twelve entrances on all four stages and exercises a sample spectator ballot. The tour and the six-bar reel below bypass normal matchmaking.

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
- **Time and votes.** Join before the coin, stay inside the attendance radius and cheer within 1.5 s. Compare a viewer arriving in turn six. Only the first should see a glowing ballot. Verify one vote per eligible viewer over 15 seconds, no self-voting, automatic resolution without eligible spectators, and a weighted tiebreak. The final scores should sum the 35/25/25/15 parts.
- **Input.** Try three focus taps, a wave, a taunt, timer expiry, an out-of-turn request and a mid-match quit. Expect the 15% shake reduction, a freeze penalty on expiry and release of the stage after abandonment. Cycle through all 12 entrances. Verify the first player keeps opening each round.
- **Venue.** Watch for hardwood cracks and cone movement, rooftop glass fragments and sign motion, hydraulic dip, truss and confetti, or dojo mat waves and wood splinters. Verify all restore after the hit. The stage uses stylized reversible geometry.
- **Continuity.** On failed TTS and absent music, listen for the uninterrupted room bed. For T3–5, inspect Bed.Volume for ~0.501× gain for 220 ms. Check the scheduled pre-lap at 380 ms versus the cut at 490 ms. Capture the mixed output, check for silent spans and measure loudness against −16/−14/−12/−10/−8 LUFS targets. Try poor network conditions and delayed voice generation. Exact millisecond sync is not certified.
- **Device.** Profile a physical mid-range phone for at least three full matches. Target 16.7 ms per frame at 60 Hz. Compare FX LOW, repeated heavy hits, a saturated crowd and spectator movement. Confirm no growth in the effect pool and check tap targets on the smallest supported screen.
