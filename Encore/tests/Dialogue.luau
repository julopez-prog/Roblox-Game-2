-- Deterministic audit. These are possibilities, not generated player activity.
local D=require("../src/shared/Delivery")
local G=require("../src/server/TopicRoastGenerator")
local S=require("../src/shared/Season")
local T=require("../src/shared/Timeline")
local topics=require("../src/shared/Topics")
local R=require("../src/shared/Rules")
assert(G.arrange(1,1,1,nil,"ignore112")==nil)
assert(G.arrange(1,1,1,nil,"227")==nil)
local seen={}
local function record(source,entry)
    if seen[entry.text] then return end
    seen[entry.text]=true
    assert(not entry.text:find("@") and #entry.text<=150)
    local spec=T.compile(entry.text,entry.tier,R.types[entry.kind][4],"audit",1,2)
    assert(spec.text==entry.text)
    local d=D.plan(spec)
    assert(D.moods[d.mood] and #d.beats==#spec.beats)
    for _,b in ipairs(d.beats) do assert(D.moves[b.move] and b.energy>0) end
    local count=0
    local named=0
    for _ in entry.text:gmatch("%S+") do count+=1 end
    for _,b in ipairs(spec.beats) do
        if b.vfxPresets[3]~="strike" then named+=1 end
    end
    print(source,entry.topic,entry.sub,count,#spec.beats,named,entry.text)
end
for i,t in ipairs(topics) do
    for j=1,#t-2 do
        for _,line in ipairs(G.options(i,j,1,"C","Easy Win")) do record("base",line) end
        for _,pack in ipairs(S.packs) do
            local entry=G.bonus(i,j,1,pack)
            record(entry.weekly and "weekly" or "extra",entry)
        end
        for a=1,2 do for b=1,2 do for c=1,6 do
            record("arrangement",G.arrange(i,j,1,"Easy Win",a..b..c))
        end end end
    end
end
