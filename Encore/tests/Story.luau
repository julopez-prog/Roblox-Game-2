-- Check every current selection envelope with the actual timeline and phrase library.
local Story=require("../src/shared/Story")
local T=require("../src/shared/Timeline")
local G=require("../src/server/TopicRoastGenerator")
local S=require("../src/shared/Season")
local C=require("../src/server/Culture")
local topics=require("../src/shared/Topics")
local D=require("../src/shared/Delivery")
local R=require("../src/shared/Rules")
local ids,items,scenes,objects,actions,missing={},{},{},{},{},{}
local count,total=0,0
local function check(line)
    if items[line.text] then return end
    items[line.text]=true
    local spec=T.compile(line.text,line.tier,R.types[line.kind][4],"story",1,2)
    local pages=Story.plan(spec,line.culture)
    local delivery=D.plan(spec)
    assert(D.moods[delivery.mood] and #delivery.beats==#spec.beats)
    assert(#pages==#spec.beats)
    local key=""
    for i,p in ipairs(pages) do
        local gesture=delivery.beats[i]
        assert(D.moves[gesture.move] and gesture.word==p.word and gesture.energy>0)
        if not p.explicit then missing[p.word]=true end
        assert(p.object and p.action and p.word)
        total+=1
        objects[p.object]=true
        actions[p.action]=true
        key..=p.object.."."..p.action.."."..p.seed.."/"
        scenes[p.object.."."..p.action]=true
    end
    assert(not ids[key],line.text)
    ids[key]=true
    count+=1
end
for i,t in ipairs(topics) do
    for j=1,#t-2 do
        for _,line in ipairs(G.options(i,j,1,"C","Easy Win")) do check(line) end
        for _,pack in ipairs(S.packs) do check(G.bonus(i,j,1,pack)) end
        for a=1,2 do for b=1,2 do for c=1,6 do check(G.arrange(i,j,1,"Easy Win",a..b..c)) end end end
    end
end
for i=1,10000 do check(C.line(i,1)) end
local function size(t)
    local n=0
    for _ in pairs(t) do n+=1 end
    return n
end
print(count,"line plans",total,"clauses",size(objects),"objects",size(actions),"actions",size(scenes),"object/action pairs")
assert(count==10676)
-- Names and previous-detail substitutions can change clause boundaries.
for i=65,90 do check(G.options(6,1,4,string.char(i),"Easy Win")[1]) end
local extra={"a travel guide","a history lesson","a zoo tour","a shopping list","a highlight reel","a warmup"}
for _,group in ipairs(topics) do for j=3,#group do table.insert(extra,group[j]) end end
for _,last in ipairs(extra) do
    for _,line in ipairs(G.options(6,2,1,"C",last)) do check(line) end
    for a=1,2 do for b=1,2 do for c=1,6 do check(G.arrange(6,2,1,last,a..b..c)) end end end
end
assert(count==11457,count)
local tiers={}
for kind=1,#R.types do
    for i,line in G.options(5,2,kind,"C","Easy Win") do
        local spec=T.compile(line.text,line.tier,R.types[line.kind][4],"tv",2,1)
        assert(Story.inLounge(spec),line.text)
        if i==2 then
            tiers[line.tier]=true
            local pages=Story.plan(spec)
            assert(pages[2].object=="clock" and pages[3].object=="remote" and pages[3].action=="sleep")
        end
    end
end
assert(size(tiers)==3 and tiers[1] and tiers[2] and tiers[3])
assert(not Story.inLounge(T.compile("You order fries 24/7!",5,"scheme","food",1,2)))
for k in pairs(missing) do print("missing",k) end
assert(not next(missing))
print("PASS",count,"including substitutions and zero unassigned clauses")
