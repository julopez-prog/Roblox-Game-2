-- Expected scenes are fixed independently of ShotList so a lookup regression fails here.
local shots={
    {"C530","back.spin,clock.spin,remote.sleep","Roar"},
    {"C397","load.buffer,back.slide,crowd.rise","Cheers"},
    {"C005","comb.sweep,comb.laugh","Laugh"},
    {"C062","shoe.fume,wind.exit","Roar"},
    {"C531","chair.rise,burger.rise","Cheers"},
    {"R00001","city.rise,video.erase",nil},
}
return function(data)
    local issues={}
    local function check(ok,why)
        if not ok then table.insert(issues,why) end
    end
    check(#data.runs==6,"incomplete tour")
    check(data.errors==0,"client errors")
    check((data.audioWarnings or 0)==0,"audio loading warnings")
    check(data.overlaps==0,"overlap")
    check(data.hosts==12 and data.lines==6 and #data.replies==6,"voice counts")
    check(#data.animations==14 and data.expected==14,"clause count")
    check(data.crowd.Murmur,"missing audience murmur")
    for i,expected in ipairs(shots) do
        local r=data.runs[i]
        if not r then continue end
        local tag="Run "..i.." / "..expected[1].." / "
        local venue=(i-1)%4+1
        local song=({"Turnstile","Skyline","RoundhouseMenu","AfterHours"})[venue]
        check(r.stage==venue and r.track==song and r.side==i%2+1,tag.."routing")
        check(r.id=="tour-"..i and r.guide==expected[1] and r.signature==(i>4),tag.."shot")
        check(r.first==2*i-1 and r.second==2*i,tag.."entrances")
        check(r.caption1 and r.caption2,tag.."introduction captions")
        check(not r.audioWarning,tag..(r.audioWarning or "").." audio loading")
        check(table.concat(r.scenes,",")==expected[2],tag.."clauses")
        check(r.motion and r.framed and r.returned,tag.."performers or camera")
        check(r.reaction==i and r.shout==i and r.crowdMotion,tag.."reaction")
        check(r.layer==expected[3] and not r.wrongLayer,tag.."crowd sample")
        for _,key in {"host1","host2","voice","music","musicUnderVoice","effect","crowd","chant"} do
            check((r[key] or 0)>.00001,tag..key)
        end
        check((r.pitchHigh or 0)>(r.pitchLow or 0),tag.."flat pitch")
    end
    return #issues==0 and "PASS" or "CHECK",issues
end
