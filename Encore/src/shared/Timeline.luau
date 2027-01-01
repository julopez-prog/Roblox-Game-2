-- Pure compiler. Both the Studio game and the offline conformance suite use this.
local Rules=require(if script then script.Parent.Rules else "./Rules")
local Parody=require(if script then script.Parent.ParodyResolver else "./ParodyResolver")
local T={}
local tags={
    {"reverse","reverse","no-sell","own chain","right back","return to sender"},
    {"room","24/7","all week","round the clock"},
    {"food","wcburgir","fries","burger"},
    {"fudge","fudge"}, {"lag","lag","ping","buffer"}, {"pixel","dial-up","2004","pixel"},
    {"smell","smell","stink","funk"}, {"cry","cry","boohoo","tears"},
    {"heavy","fat","heavy","weigh","ton of"},
    {"cooked","cooked","burnt","toast","grill","roast"},
    {"chess","checkmate","chess"}, {"ghost","ghost","career ended","funeral","legacy","deleted"},
    {"broke","broke","wallet","empty pockets"}, {"board","board","king","crown"},
    {"style","goochiee","swoopx","mooncup","pearpad"},
}
local cues={smell="squelch",cry="sob",heavy="sub",food="crunch",fudge="crunch",room="tick",lag="modem",pixel="laugh",
    broke="scratch",reverse="shatter",board="stone",chess="brass",ghost="organ",cooked="sizzle"}
local function classify(s)
    for _,row in ipairs(tags) do
        for j=2,#row do
            if s:find(row[j],1,true) then return row[1] end
        end
    end
    return "strike"
end
local function split(line)
    local clauses={}
    line=line:gsub(" like dial%-up",", like dial-up"):gsub(" 24/7",", 24/7")
    for c in line:gmatch("[^,!?;%.]+") do
        local clean=c:match("^%s*(.-)%s*$")
        if #clean>0 then table.insert(clauses,clean) end
    end
    return clauses
end
function T.compile(raw,tier,kind,id,a,b,previous)
    local safe,maps=Parody.resolve(raw)
    local clauses=split(safe)
    assert(#clauses>0 and Rules.tiers[tier],"invalid line")
    local p=Rules.tiers[tier]
    local spec={barId=id,speakerId=tostring(a),targetId=tostring(b),barType=kind,intensityTier=tier,
        parodySafeMode=true,beats={},parodyMappings=maps,cameraTrack={},audioCues={},text=safe}
    local cursor=0
    for i,c in ipairs(clauses) do
        local gag=classify(c:lower())
        local reverse=gag=="reverse"
        local visual=if reverse then (previous or (i>1 and spec.beats[i-1].vfxPresets[1]) or "strike") else gag
        local cut=if gag=="room" then "LIVING_ROOM_TIMELAPSE" elseif i==#clauses and tier>=3 then "NEWS_BROADCAST" else nil
        -- Keep each pictured idea on screen long enough to say it. The final
        -- pause creates room for the punchline before the audience can answer.
        local _,words=c:gsub("%S+","")
        local spoken=words*275+(i==#clauses and 245 or 120)
        local length=math.max(math.floor(3250/#clauses),1150,spoken,cut and (p[6]+630) or 0)
        local hold=math.floor(p[1]*1000/60+.5)
        local cue=cues[gag] or "thud"
        local beat={clause=c,rigMorphs=if visual=="heavy" then {{bone="Torso",scale={2.4,2.4,2.4}}} else {},
            vfxPresets={visual,"speedlines",gag},impactFrames=p[2],hitstopMs=hold,cutawayScene=cut,
            durationMs=length,audioBedOverride=cue,reverse=reverse,startMs=cursor,cutMs=cut and p[6] or 0}
        table.insert(spec.beats,beat)
        table.insert(spec.cameraTrack,{tMs=cursor+240,fov=50-p[3],shakeAmp=p[4],dutchDeg=if i%2==0 then -4 else 4})
        table.insert(spec.audioCues,{tMs=cursor+240,bus="TRANSIENT",sfxId=cue,preLapMs=0})
        if cut then table.insert(spec.audioCues,{tMs=cursor+490,bus="BED",sfxId=if gag=="room" then "tick" else "crowd",preLapMs=110}) end
        cursor+=length
    end
    spec.durationMs=cursor
    return spec
end
return T
