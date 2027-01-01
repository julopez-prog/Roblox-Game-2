# Multiplayer checks

## Two real Studio clients

Use a temporary copy of the playable place with the [Studio audio previews](../audio/Install-StudioAudio.ps1) installed. This test starts one server and exactly two player clients. The editor is separate. Keep only one test session running.

1. Append [PairServer](PairServer.luau) to `ServerScriptService.BarBreak.Main` and [PairClient](PairClient.luau) to `StarterPlayer.StarterPlayerScripts.BarBreak.Main`. The latter uses the actual HUD, renderer, and battle remote that the game initializes.
2. Run the following from a Studio plugin context in Edit. The script must have StudioTestService access.

```luau
local service = game:GetService("StudioTestService")
assert(not game.ServerStorage:FindFirstChild("EncorePairReport"))
local result = Instance.new("StringValue")
result.Name = "EncorePairReport"
result.Parent = game.ServerStorage
task.spawn(function()
    result.Value = service:ExecuteMultiplayerTestAsync(2, "EncorePair")
end)
```

3. Wait for the test server to end the session. Copy the JSON from the result value into a local file, then discard the temporary place. Do not save the drivers into the release build.
4. Run `python tests/CheckPair.py path/to/report.json` from the Encore directory. The checker returns a nonzero status for a disconnect, a missing venue or any failed client check.

Before the first match, the server sends R07554 for a separate speech check. This line failed synthesis for both listeners during the first complete run. Each client now checks that the revised reading loads successfully and has a positive duration. This check does not count as a played bar.

The server driver assigns roles, waits for both reports and advances to the next venue. The production game handles joining, picking, line delivery, crowd responses, votes and scores. Both clients play the first three matches. In the private Dojo, client one battles MC Circuit and invites client two to watch. The spectator sends one negative vote on turn four, cheers on the other turns, and votes for side one at the verdict. Both clients must see the same reaction and final score outcome.

Each venue must include a full set, a stage shot, a crowd shot, a blooper and a legendary signature. The test selects C500 for a guaranteed tier-five performance. Other selections include the rerun lounge, front row and outtake, plus draws from the Remix pool. Any substitute voice line during a match fails the check.

Each client samples the ordered scenes and the first visible frame of each clause using server time. The rendered bit mask requires a moving mic, a visible effect, the correct stage or cutaway camera and both performers in frame for each clause. Audio values are peak RMS readings multiplied by 1,000,000. Music must be measurable on the selected track and music bus while the voice is playing. The crowd check measures the specific shout and the crowd bus while the crowd moves. `lateVoice` records speech still playing at the network cue. `overlap` records a rapper and shout playing together. The onset differences compare local frame sampling and include render stalls.

## Historical four-client check

The older test below is separate from the two-client check.

Use an unsaved copy of the local Encore place. The tests drive inputs and end the test session. Leave all other game sources unchanged.

1. In Edit, create a temporary Script in ServerScriptService with the contents of [SessionServer](SessionServer.luau). The server waits for four distinct ready signals.
2. Append [SessionClient](SessionClient.luau) at the end of StarterPlayer → StarterPlayerScripts → BarBreak → Main, after the HUD initialization. It needs that script's local ui variable.
3. From a Studio plugin context with test access, start the run using the following snippet.

```luau
task.spawn(function()
    local service=game:GetService("StudioTestService")
    local result=service:ExecuteMultiplayerTestAsync(4,"EncoreQA")
    print(result)
end)
```

4. Wait for the local server to return a JSON report. On timeout the server sends any available partial report. The test uses a 275-second timeout including startup. Discard the test copy afterward.

Roles 1 and 2 battle with different host tones. Role 3 claims a seat and chooses Wack on turn four and Cheer on the others. Role 4 listens from the street without taking a seat. The server uses real attendance and ballots. No results or scores are injected.

Expected for each client are 12 bars, 12 replies, one boo on turn four, door → bin → crowd on turn one, both introductions, nonzero music playback, shown equal to expected, one vote for side two and zero game errors. The final six choices are drawn at random. Audio measurements are local playback flags. The driver separately counts unrelated Studio plugin icon messages.

[Roblox Studio testing modes](https://create.roblox.com/docs/studio/testing-modes) · [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService)
