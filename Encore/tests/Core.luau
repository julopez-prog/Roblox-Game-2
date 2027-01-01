-- Run from the project root with luau tests/Core.luau.
local T=require("../src/shared/Timeline")
local P=require("../src/shared/ParodyResolver")
local R=require("../src/shared/Rules")
local Topics=require("../src/shared/Topics")
local G=require("../src/server/TopicRoastGenerator")
local J=require("../src/server/AIJudgeService")
local D=require("../src/shared/Delivery")
local cameraLine=require("../src/server/Culture").line(7554,3)
local camera=T.compile(cameraLine.text,3,"scheme","camera",2,1)
for mood=1,#D.moods do
    assert(D.reading(camera,mood):find("film crew needs a volunteer",1,true))
    assert(camera.text==cameraLine.text)
end
local comb=T.compile("Your cut draws a crowd, even combs laugh out loud!",3,"scheme","tour-3",2,1)
for mood=1,#D.moods do
    assert(D.reading(comb,mood):find(", even combs",1,true))
end
local separate=T.compile("That couch knows your name, your snacks got top billing!",5,"scheme","tour-5",1,2)
assert(D.reading(separate,5):find("...",1,true))
assert(D.reading(separate,1)==separate.text)
assert(R.announce({hostLine="Welcome to the stage!"})=="Welcome to the stage!")
local cases={
    {"You smell like poo, and you will cry boohoo.",3,"scheme",{"smell","cry"},2},
    {"You are so fat, you eat McDonald’s 24/7.",5,"haymaker",{"heavy","food","room"},3},
    {"Your aim is laggy like dial-up in 2004.",2,"punchline",{"lag","pixel"},1},
    {"You said I’m broke? Look at your own chain!",4,"rebuttal",{"broke","reverse"},2},
    {"I’m the king of the board, checkmate every move.",3,"scheme",{"board","chess"},2},
    {"Your career ended before Round 1 even started.",4,"personal",{"ghost"},2},
}
for i,c in ipairs(cases) do
    local spec=T.compile(c[1],c[2],c[3],"QA-"..i,"1","2")
    assert(#spec.beats==#c[4] and #spec.cameraTrack==#c[4])
    local cursor=0
    for k,b in ipairs(spec.beats) do
        assert(b.vfxPresets[3]==c[4][k],b.clause)
        assert(b.impactFrames==c[5] and b.hitstopMs<=200 and b.startMs==cursor)
        cursor+=b.durationMs
    end
    assert(cursor==spec.durationMs)
    for _,cue in ipairs(spec.audioCues) do
        if cue.bus=="BED" then assert(cue.preLapMs>=80 and cue.preLapMs<=150) end
    end
    if i==2 then
        assert(spec.beats[1].rigMorphs[1].scale[1]==2.4)
        assert(spec.beats[3].cutawayScene=="LIVING_ROOM_TIMELAPSE")
        assert(spec.text:find("WcBurgir") and not spec.text:find("McDonald"))
    elseif i==4 then assert(spec.beats[2].reverse) end
    print("PASS",spec.barId,spec.text)
end
local swapped,maps=P.resolve("MCDONALD'S Gucci Nike Starbucks iPhone")
assert(swapped=="WcBurgir Goochiee SwoopX MoonCup PearPad" and #maps==5)
local n=0
for i,row in ipairs(Topics) do
    local weight=0
    for k=1,100 do if G.weighted(k)==i then weight+=1 end end
    assert(weight==row[2])
    for j=1,#row-2 do
        for kind=1,8 do
            local choices=G.options(i,j,kind,"Q","Easy Win")
            assert(#choices==4)
            for _,line in ipairs(choices) do
                local spec=T.compile(line.text,line.tier,R.types[line.kind][4],"x",1,2)
                assert(#spec.beats>0 and not spec.text:find("@"))
                n+=1
            end
        end
    end
end
assert(n==736)
assert(R.gate(1,55)==1 and R.gate(1,56)<1 and R.gate(1,75)==0)
assert(R.gate(2,79)>0 and R.gate(2,80)==0 and R.gate(3,80)==0)
assert(select(2,R.gate(3,109))>0 and select(2,R.gate(3,110))==0 and R.gate(4,45)==0)
assert(R.eligible(50,100) and not R.eligible(49.99,100) and not R.eligible(0,0))
local line=G.options(2,1,3,"X")[1]
local spec=T.compile(line.text,3,"scheme","z",1,2)
local a=J.score(line,{},nil,-.12,3,5,spec)
local b=J.score(line,{a},nil,.121,2,5,spec)
assert(a.onBeat and not b.onBeat and a.boosted and not b.boosted)
assert(b.chain==1 and b.reach and b.filler)
line.timeout=true
local c=J.score(line,{},nil,0,0,0,spec)
assert(not c.onBeat and c.points<a.points)
local full=J.result({{raw={100,100,100,100}}})
assert(full.total==100 and table.concat(full.parts,",")=="35,25,25,15")
assert(J.winner(full,J.result({c}),{0,0})==1 and J.winner(full,full,{0,2})==2 and J.winner(full,full,{1,1})==0)
print("PASS",n,"line variants, weights, parodies, gates, ballots, bonuses and verdicts")
