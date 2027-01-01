-- One constrained model call per bar for the voice and movement decisions.
-- The two roles share a request. Unrecognized outputs are discarded.
local D=require(game.ReplicatedStorage.BarBreak.Delivery)
local Director={}
function Director.read(base)
    local generator=Instance.new("TextGenerator")
    generator.SystemPrompt="You direct animated rap battles. As voice coach choose overall feeling 1 cool 2 playful 3 fired up 4 deadpan 5 amazed 6 triumphant. Then as choreographer choose one gesture PER numbered clause matching the words, 1 point 2 sweep 3 uppercut 4 shrug 5 bounce 6 salute. Return exactly four consecutive digits, first feeling then the first three gestures. If fewer than three clauses repeat the last gesture. Example 2511."
    generator.Parent=game:GetService("ServerStorage")
    local prompt={}
    for i,beat in ipairs(base.beats) do table.insert(prompt,i.." "..beat.word) end
    local ok,response=pcall(function()
        return generator:GenerateTextAsync({UserPrompt=table.concat(prompt," / "),MaxTokens=16})
    end)
    generator:Destroy()
    if ok and response then return D.refine(base,response.GeneratedText) end
    return nil
end
return Director
