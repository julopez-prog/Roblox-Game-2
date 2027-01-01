-- Data only. Indices are stable network IDs.
local R = {
    premiumPassId = 0, -- optional early unlock of Mint chip only
    music = "", -- approved rbxassetid:// for RoundhouseMenu
    audioIds = {Turnstile="", Skyline="", AfterHours="", Whip="", Crack="", Cheers="", Murmur="", Laugh="", Roar=""},
    stageMusic = {"Turnstile","Skyline","RoundhouseMenu","AfterHours"},
    studioAudio = true, -- audio/Install-StudioAudio.ps1 supplies local previews
    rounds=6, intro=5.6,
    tones={"Arena roar","Smooth radio","Quick fire","Grand final"},
    praise={"Straight up","Hype me","Legend status","Max glaze"},
    useAI = true, bpm = 100, pickTime = 16, lead = 1.25,
    venues = {
        {name="Underground Club",cap=24,radius=55,hard=75,x=0,z=-66,yaw=0,color="FF714C",tag="BASSMENT"},
        {name="Neon Rooftop",cap=30,radius=65,hard=85,x=-66,z=0,yaw=math.pi/2,color="63E5FF",tag="SKYLINE"},
        {name="FlipBlox Main Arena",cap=60,radius=80,hard=110,x=0,z=66,yaw=math.pi,color="D0FA50",tag="HEADLINER"},
        {name="Practice Dojo",cap=4,radius=45,hard=45,x=66,z=0,yaw=-math.pi/2,color="FF90BB",tag="INVITE ONLY"},
    },
    types = {
        {"Quick Zingers",78,.10,"punchline"}, {"Double Meaning",88,.15,"entendre"},
        {"Theme Streak",84,.12,"scheme"}, {"Flip Their Name",70,.08,"nameflip"},
        {"Wild Comparisons",75,.10,"metaphor"}, {"Expose Them",90,.18,"personal"},
        {"Uno Reverse",94,.35,"rebuttal"}, {"Room Shaker",99,.20,"haymaker"},
    },
    styles={{"Hard Hitter",1},{"Brainy Wordsmith",2},{"Loud Intimidator",8},{"Crowd Hypeman",3},
        {"Roast Master",5},{"Detective",6},{"Quick Thinker",7}},
    entries={"Superhero Landing","Confident Slow Walk","Anime Flash-Step","Sprint & Slide","Floating Hover",
        "Smoke-Bomb Teleport","Meteor Crash","Red Carpet Rollout","Chair Throw Entrance","Lightning Strike Spawn",
        "Spotlight Drop-In","Hoverboard Drift"},
    cities={"Metro Bay","Cloud City","South Loop","New Heights","West Pier"},
    crews={"Night Shift","Top Shelf","Off Grid","Solo","Day One"},
    -- Hitstop frames, flash frames, FOV offset, shake, LUFS target, cut length
    tiers={{2,0,3,.25,-16,0},{4,1,6,.50,-14,0},{5,2,9,.80,-12,1200},
        {7,2,12,1.15,-10,1800},{10,3,16,1.55,-8,2400}},
}
function R.frame(i,h)
    local v=R.venues[i]
    return CFrame.new(v.x,h or 0,v.z)*CFrame.Angles(0,v.yaw,0)
end
function R.gate(i,d)
    local v=R.venues[i]
    if not v or d>=v.hard then return 0,0,false end
    local ambient=math.min(1,v.radius/math.max(1,d))
    return if d>=80 then 0 else math.min(1,55/math.max(1,d)),ambient,d>55
end
function R.eligible(seen,elapsed)
    return elapsed>0 and seen>=elapsed*.5
end
function R.announce(f)
    -- A listener may receive a different, role-based introduction from TTS.
    if f.hostLine then return f.hostLine end
    local i=f.tone or 1
    local title=({"Make some noise","Show some love","Get loud","On your feet"})[i]
    local endline=({""," Here we go!"," This stage is theirs!"," Crown the champ!"})[f.praise or 4]
    return title.." for "..f.name..", from "..f.city.."!"..endline
end
return R
