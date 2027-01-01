local Rules=require(if script then game.ReplicatedStorage.BarBreak.Rules else "../shared/Rules")
local Judge={}
local function limit(x) return math.clamp(x,0,100) end
function Judge.score(line,history,opponent,offset,cheers,crowd,spec)
    local t=Rules.types[line.kind]
    local prior=history[#history]
    local tail=line.text:lower():gsub("[^a-z]",""):sub(-2)
    local repeatCount=0
    for _,past in ipairs(history) do
        if past.sub==line.sub and past.topic==line.topic then repeatCount+=1 end
    end
    local n=0
    for _ in line.text:gmatch("%S+") do n+=1 end
    local chain=if prior and (prior.tail==tail or (line.kind==3 and prior.topic==line.topic)) then math.min(3,prior.chain+1) else 0
    local flow=if prior and math.abs(prior.words-n)<=3 then .25 elseif n>=7 and n<=15 then .1 else 0
    local onBeat=math.abs(offset)<=.120 and not line.timeout
    local counter=opponent and (line.kind==7 or line.topic==6 or opponent.topic==line.topic)
    local boosted=crowd>0 and cheers/crowd>=.6
    local reach=repeatCount>0 or (not opponent and line.kind==7)
    local filler=n<6 or (prior and prior.text==line.text)
    local multi=1+.15*chain+flow+(onBeat and .2 or 0)+(boosted and .18 or 0)+(counter and t[3] or 0)-(line.timeout and .30 or 0)
    local points=t[2]*multi*(reach and .88 or 1)*(filler and .8 or 1)
    local raw={
        limit(points*.65+line.tier*5+(line.kind==2 and 8 or 0)),
        limit(36+(counter and 30 or 0)+(onBeat and 34 or 0)-(line.timeout and 36 or 0)),
        limit(line.tier*11+math.min(3,#spec.beats)*7+#spec.parodyMappings*8+(boosted and 16 or 0)),
        limit(100-20*repeatCount-(reach and 12 or 0)-(filler and 20 or 0)-(line.timeout and 30 or 0)),
    }
    return {raw=raw,points=points,chain=chain,words=n,text=line.text,tail=tail,topic=line.topic,sub=line.sub,
        onBeat=onBeat,boosted=boosted,reach=reach,filler=filler,timeout=line.timeout}
end
function Judge.result(history)
    local weights={.35,.25,.25,.15}
    local score={0,0,0,0}
    for _,h in ipairs(history) do
        for i,w in ipairs(weights) do score[i]+=h.raw[i]*w/#history end
    end
    local total=0
    for i,v in ipairs(score) do score[i]=math.round(v*10)/10 total+=score[i] end
    return {parts=score,total=math.round(total*10)/10}
end
function Judge.winner(a,b,votes)
    if votes[1]~=votes[2] then return if votes[1]>votes[2] then 1 else 2 end
    if a.total==b.total then return 0 end
    return if a.total>b.total then 1 else 2
end
return Judge
