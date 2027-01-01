# Repeating the four-client check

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
