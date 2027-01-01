-- UTC weekly rotation. All lines are original and only affect topic variety.
local S={}
S.packs={
    {"Cold Front","I froze the beat, your comeback caught a cold!","Your ping hit the snow, now the replay steals the show!","I turned your blizzard right back, now you're shoveling the show!"},
    {"Night Shift","I'm king of the night, checkmate by sunrise!","Your signal lost sleep, now it skips every beat!","You sent a ghost at midnight, I sent it right back!"},
    {"Heat Check","Oh fudge, you dropped the punch before the judge!","Your ping hit the sky, fries arrived before your reply!","Reverse the heat, now you're toast on your own beat!"},
    {"Final Bell","Your track missed the bell, I took your spot as well!","Your signal went ghost, even dial-up did the most!","I flipped your big speech, right back to the cheap seats!"}
}
S.looks={{"Studio black","20182A",0},{"Ice pop","4CE9FF",30},{"Gold standard","FFCB38",70},{"Hot streak","FF416D",110},{"Ultraviolet","B468FF",160},{"Mint chip","73FFAA",220}}
S.goals={{"First drop","lines",1},{"Counterpunch","counters",1},{"In the pocket","timed",3},{"Sound check","matches",1},{"Run it back","rematches",1},{"Fan favorite","wins",1},{"Front row","cheers",1},{"Judge's seat","votes",1},{"On tour","matches",5},{"Headliner","wins",5}}
function S.current(stamp)
    local week=math.floor((stamp or os.time())/604800)
    return S.packs[week%#S.packs+1],week
end
function S.new()
    return {joinedDay=0,lastDay=0,counters=0,xp=0,lines=0,matches=0,wins=0,losses=0,cheers=0,votes=0,rematches=0,timed=0,look=1,week=-1}
end
return S
