# BARBREAK verification matrix

## What ran

| Check | Result | Evidence and limit |
|---|---|---|
| Luau compiler and pure module tests | Pass | All runtime sources compiled. Six reference timelines, all 736 default combinations (23 details × 8 bar types × 4 choices), five substitutions, topic weights, distance and scoring assertions passed. |
| Studio place | Pass | Local playtests covered all four venues. A club match and a rooftop match reached the weighted verdict. Studio reported all six dojo voices playing on the revised bank. |
| Constrained AI | Pass in Studio | The rooftop test received four immediate lines and then a fifth AI choice on each of three player turns. Each selected AI line played through TTS. |
| Phone layout | Visual check | Studio iPhone 17 Pro simulator, LandscapeSensor, DeviceSafeInsets. Inspected the picker, entrance, waiting controls, AI choices and action. This does not establish performance on a phone. |
| Concurrent stages | Pass with mock services | Four simultaneous matches, 24/30/60/4 caps, private admission, six legal turns, forged choice, early and late viewers, duplicate and participant ballots, 15 s window and no-voter fallback. No live multi-device capacity test. |
| Audio continuity | Sampled pass | Club client mix had 0 zero-RMS readings in 1,886 samples over 63 s. A separate six-line arena reel had 0 in 1,980 render samples, minimum RMS 0.000448. Both used the fallback bed. These measurements cover the software mix and can miss short gaps or inaudibly low levels. |
| Animation budget | Sampled pass | Arena reel peaked at 57 visible pooled parts out of 120 before final camera polish. Pool creation occurs at client startup. UI widgets and service requests have separate allocation costs. |
| Schemas | Pass | Studio exported the six reference specs to examples.json. All six passed the draft 2020-12 schema. TypeScript compiled with strict checking. |
| Release checks | Open | Physical phones, real simultaneous clients, network jitter, moderation across the full line bank, recorded audio loudness, imported loop alignment and publishing permissions. |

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
| Underground Club | −125, −125 | 24 | 55 | 75 | 75 |
| Neon Rooftop | 125, −125 | 30 | 65 | 80 | 85 |
| FlipBlox Main Arena | −125, 125 | 60 | 80 | 80 | 110 |
| Practice Dojo | 125, 125 | 4 invited | 45 | 45 | 45 |

- **Isolation.** Start different topics on two stages. Watch one. Verify the other stage never sends captions, punches or voices. In Walk mode cross 45, 55, 75, 80, 85 and 110 studs where applicable. Beyond 45, expect simplified cutaways. Voices are full through 55 unless the stage cuts sooner. Beyond 55, expect 55/distance and a 1,200 Hz low-pass. At the stage hard limit the mix closes. Moving past it releases the seat. Check the pulsing hub marker.
- **Time and votes.** Join before the coin, stay inside the attendance radius and cheer within 1.5 s. Compare a viewer arriving in turn six. Only the first should see a glowing ballot. Verify one vote per eligible viewer over 15 seconds, no self-voting, automatic resolution without eligible spectators, and a weighted tiebreak. The final scores should sum the 35/25/25/15 parts.
- **Input.** Try three focus taps, a wave, a taunt, timer expiry, an out-of-turn request and a mid-match quit. Expect the 15% shake reduction, a freeze penalty on expiry and release of the stage after abandonment. Cycle through all 12 entrances. Verify the first player keeps opening each round.
- **Venue.** Watch for hardwood cracks and cone movement, rooftop glass fragments and sign motion, hydraulic dip, truss and confetti, or dojo mat waves and wood splinters. Verify all restore after the hit. The stage uses stylized reversible geometry.
- **Continuity.** On failed TTS and absent music, listen for the uninterrupted room bed. For T3–5, inspect Bed.Volume for ~0.501× gain for 220 ms. Check the scheduled pre-lap at 380 ms versus the cut at 490 ms. Capture the mixed output, check for silent spans and measure loudness against −16/−14/−12/−10/−8 LUFS targets. Try poor network conditions and delayed voice generation. Exact millisecond sync is not certified.
- **Device.** Profile a physical mid-range phone for at least three full matches. Target 16.7 ms per frame at 60 Hz. Compare FX LOW, repeated heavy hits, a saturated crowd and spectator movement. Confirm no growth in the effect pool and check tap targets on the smallest supported screen.

