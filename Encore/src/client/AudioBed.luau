-- One listener-local mixer. Never send a stage stream to the world mix.
local S=game:GetService("SoundService")
local R=require(game.ReplicatedStorage.BarBreak.Rules)
local D=require(game.ReplicatedStorage.BarBreak.Delivery)
local A={}
local clips={"action_jump_land.mp3","action_jump.mp3","impact_explosion_03.mp3","impact_water.mp3",
    "volume_slider.ogg","action_falling.ogg","action_footsteps_plastic.mp3"}
local presets={
    squelch={4,1.75},sob={2,.76},sub={3,.68},crunch={7,2.7},tick={1,2.9},modem={5,2.7},
    laugh={2,1.7},scratch={7,3.1},shatter={4,2.5},stone={1,.6},brass={5,.8},organ={5,.47},
    sizzle={4,1.4},crowd={4,.72},thud={1,.68},coin={5,1.95},wave={2,1.3},
}
local function node(class,name)
    local obj=Instance.new(class)
    obj.Name=name
    obj.Parent=S
    return obj
end
local function wire(a,b)
    local w=Instance.new("Wire")
    w.SourceInstance=a
    w.TargetInstance=b
    w.Parent=a
end
function A.new()
    local self=setmetatable({duck=0,pulse=0,token=0,ready=false,last=-1,ambient=1},{__index=A})
    local out=node("AudioDeviceOutput","House")
    local filter=node("AudioFilter","Distance")
    filter.FilterType=Enum.AudioFilterType.Lowpass24dB
    filter.Frequency=1200
    self.filter=filter
    wire(filter,out)
    self.meter=node("AudioAnalyzer","BarbreakMeter")
    wire(filter,self.meter)
    local assets={}
    local function player(i,target,name,loop)
        local o=node("AudioPlayer",name)
        o.Asset=if type(i)=="number" then "rbxasset://sounds/"..clips[i] else i
        o.Looping=loop or false
        wire(o,target)
        table.insert(assets,o)
        return o
    end
    self.bed=node("AudioFader","Bed")
    self.fx=node("AudioFader","Transient")
    wire(self.bed,filter)
    wire(self.fx,filter)
    self.noise=player(6,self.bed,"Room",true)
    self.noise.Volume=.016
    self.noise.PlaybackSpeed=.75
    self.noise:Play()
    self.crowd=player(4,self.bed,"Gallery",true)
    self.crowd.Volume=0
    self.crowd.PlaybackSpeed=.48
    self.crowd:Play()
    -- A private Studio preview never resolves local paths in the published client.
    local preview=game:GetService("RunService"):IsStudio() and R.studioAudio
    local function source(name)
        local id=if name=="RoundhouseMenu" then R.music else R.audioIds[name]
        if id and id~="" then return id end
        if preview then return "rbxasset://sounds/BarbreakEncore/"..name..".ogg" end
        return nil
    end
    self.songs={}
    self.hits={}
    self.score=node("AudioFader","MusicBus")
    wire(self.score,out)
    self.mouth=0
    self.gain=.38
    for _,name in ipairs({"RoundhouseMenu","Turnstile","Skyline","AfterHours"}) do
        local id=source(name)
        if id then
            local song=player(id,self.score,name,true)
            song.Volume=0
            self.songs[name]=song
        end
    end
    for _,name in ipairs({"Whip","Crack"}) do
        local id=source(name)
        if id then self.hits[name]=player(id,self.fx,name,false) end
    end
    self.kick=player(1,self.score,"Kick")
    self.hat=player(7,self.score,"Hat")
    self.snare=player(2,self.score,"Clap")
    -- Pitched local chime and percussion. Sixteenth-note clock follows the stage epoch.
    self.bass=player(5,self.score,"808")
    self.lead=player(5,self.score,"Stab")
    self.roll=player(7,self.score,"Roll")
    self.pool={}
    for k=1,2 do
        for i=1,#clips do table.insert(self.pool,player(i,self.fx,"Cue"..i)) end
    end
    self.flip={}
    self.voices={}
    self.level=node("AudioAnalyzer","LipLevel")
    self.level.SpectrumEnabled=false
    self.pitch=node("AudioPitchShifter","DeliveryPitch")
    self.pitch.Pitch=1
    wire(self.pitch,filter)
    wire(self.pitch,self.level)
    for side=1,2 do
        local voice=node("AudioTextToSpeech","MC"..side)
        voice.VoiceId=side==1 and "3" or "5"
        voice.Speed=1.18
        voice.AutoLocalize=false
        wire(voice,self.pitch)
        self.voices[side]=voice
    end
    self.hosts={}
    self.chants={}
    self.hostBus=node("AudioFader","HostBus")
    self.chantBus=node("AudioFader","CrowdBus")
    wire(self.hostBus,filter)
    wire(self.hostBus,self.level)
    self.audience={}
    for _,name in ipairs({"Cheers","Murmur","Laugh","Roar"}) do
        local id=source(name)
        if id then self.audience[name]=player(id,self.chantBus,name,false) end
    end
    wire(self.chantBus,filter)
    for i=1,2 do
        local obj=node("AudioTextToSpeech","Host"..i)
        obj.AutoLocalize=false
        wire(obj,self.hostBus)
        self.hosts[i]=obj
    end
    for i,word in ipairs({"Ooooooh!","Whoa!","Ha ha ha ha!","Oh snap!","Run it back!","Boooo!"}) do
        local v=node("AudioTextToSpeech","Shout"..i)
        v.AutoLocalize=false
        v.VoiceId=i%2==0 and "3" or "4"
        v.Speed=1.25
        v.Text=word
        -- Keep reflections brief so the next line remains intelligible.
        local echo=node("AudioEcho","Reflections"..i)
        echo.DelayTime=.079
        echo.Feedback=.18
        echo.DryLevel=0
        echo.WetLevel=-6
        wire(v,echo) wire(echo,self.chantBus)
        self.chants[i]=v
    end
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(assets) end) end)
    return self
end
local function play(o,speed,vol)
    o.PlaybackSpeed=speed
    o.Volume=vol
    o.TimePosition=0
    o:Play()
end
function A:cue(id,volume)
    local crack=id=="sub" or id=="stone" or id=="crunch" or id=="shatter"
    local whip=id=="wave" or id=="scratch" or id=="thud" or id=="squelch" or id=="sizzle"
    local hit=if crack then self.hits.Crack elseif whip then self.hits.Whip else nil
    if hit and hit.IsReady then
        play(hit,if id=="thud" then .86 elseif id=="wave" then 1.22 else 1,math.min(1.1,(volume or .4)*1.7))
        return
    end
    if id=="crowd" then self.pulse=math.max(self.pulse,.22) return end
    local row=presets[id]
    local i=row and row[1] or 1
    self.flip[i]=not self.flip[i]
    local o=self.pool[i+(self.flip[i] and 0 or #clips)]
    if row and o.IsReady then play(o,row[2],volume or .25)
    else
        -- Procedural granular fallback using local transients and a rising noise envelope.
        self.pulse=.42
        play(self.pool[1],.55,volume or .5)
        play(self.pool[2],1.75,.21)
    end
end
local voices={"3","6","1","5"}
function A:roomSound(name,speed,volume)
    local sound=self.audience[name]
    if not sound or not sound.IsReady then return false end
    play(sound,speed,volume)
    return true
end
function A:intro(fighters,elapsed)
    local current=self.token
    self.introVoiced={}
    self.hostReady={}
    self.hostCurve={}
    elapsed=elapsed or 0
    for i,f in ipairs(fighters) do
        local obj=self.hosts[i]
        local tone=f.tone or 1
        -- Leave headroom between the two synthesis requests. Late viewers load the current host first.
        if elapsed>=R.intro and i==1 then continue end
        task.delay(i==2 and elapsed<R.intro and math.min(2.1,math.max(.3,R.intro-elapsed-1.65)) or 0,function()
            if self.token~=current then return end
            obj.VoiceId=voices[tone]
            obj.Speed=({1.08,1.02,1.19,1.04})[tone]
            obj.PlaybackSpeed=({1.02,.96,1.045,.92})[tone]
            obj.Text=R.announce(f)
            local ok,status=pcall(function() return obj:LoadAsync() end)
            if current~=self.token then return end
            if not ok or status~=Enum.AssetFetchStatus.Success then
                task.wait(.52)
                if self.token~=current then return end
                obj.VoiceId=voices[tone]=="3" and "5" or "3"
                -- Keep the HUD and street captions in sync with the safe alternate read.
                f.hostLine="Make some noise for the "..R.styles[f.style][1].." from "..f.city.."!"
                obj.Text=f.hostLine
                ok,status=pcall(function() return obj:LoadAsync() end)
            end
            if current==self.token and ok and status==Enum.AssetFetchStatus.Success then
                -- Speed is a synthesis setting. Adjust only playback on an already loaded clip.
                obj.PlaybackSpeed=math.clamp(math.max(obj.PlaybackSpeed,obj.TimeLength/4.85),.9,1.32)
                self.hostCurve[i]={speed=obj.PlaybackSpeed,tone=tone,hype=f.praise or 4}
                self.hostReady[i]=true
            end
        end)
    end
end
function A:announce(side,age)
    if not self.hostReady or age<.36 then return end
    if self.hostReady[side] and not self.introVoiced[side] then
        if side==2 then self.hosts[1]:Pause() end
        self.introVoiced[side]=true
        self.hosts[side].TimePosition=0
        self.hosts[side]:Play()
    end
    if self.introVoiced[side] then
        local obj,curve=self.hosts[side],self.hostCurve[side]
        local u=math.clamp(obj.TimePosition/math.max(.1,obj.TimeLength),0,1)
        local amount=({.066,.024,.047,.05})[curve.tone]*(.62+.11*curve.hype)
        local final=math.sin(math.pi*math.clamp((u-.63)/.37,0,1))
        local pitch=math.sin(u*math.pi*4-.4)*.60+final*1.08-.31
        obj.PlaybackSpeed=curve.speed*(1+amount*pitch)
        obj.Volume=math.clamp(.96+amount*(.56*math.sin(u*11)+final),.82,1.18)
        if not curve.response and age>2.1 and (u>.9 or not obj.IsPlaying or age>4.57) then
            curve.response=true
            self:roomSound(curve.hype>=3 and "Cheers" or "Murmur",side==1 and 1.07 or .98,.68)
        end
    end
end
function A:warmChant(i)
    self.loaded=self.loaded or {}
    if self.loaded[i] then return end
    self.loaded[i]=true
    local v=self.chants[i]
    task.spawn(function()
        local ok,status=pcall(function() return v:LoadAsync() end)
        if not ok or status~=Enum.AssetFetchStatus.Success then self.loaded[i]=nil end
    end)
end
function A:chant(i)
    local v=self.chants[i]
    -- The network reaction can arrive while a delayed voice still has a
    -- syllable left. Let that finish before starting either crowd layer.
    self.spoken=true
    self.chantEpoch=(self.chantEpoch or 0)+1
    local epoch=self.chantEpoch
    local performer=self.voice
    local function answer()
        if self.chantEpoch~=epoch then return end
        if performer and performer.IsPlaying then performer:Pause() end
        -- Only the majority-vote path can trigger boos. No cheering layer there.
        local layer=({"Roar","Cheers","Laugh","Roar","Cheers"})[i]
        local hasRoom=layer and self:roomSound(layer,({1.1,1.15,.99,.94,1.05})[i],.91)
        self:cue(i==6 and "scratch" or "crowd",.19)
        v.Volume=if hasRoom then (i==3 and .14 or .41) else .94
        v.PlaybackSpeed=({.88,1.08,1.07,1.01,1.06,.77})[i]
        v.TimePosition=0
        v:Play()
    end
    if not performer or not performer.IsPlaying then answer() return end
    local cutoff=os.clock()+.26
    task.spawn(function()
        repeat task.wait() until self.chantEpoch~=epoch or not performer.IsPlaying or os.clock()>=cutoff
        answer()
    end)
end
function A:cancel(keepCrowd)
    self.token+=1
    self.murmur=nil
    if not keepCrowd then
        self.chantEpoch=(self.chantEpoch or 0)+1
        for _,o in pairs(self.audience) do if o.IsPlaying then o:Stop() end end
        for _,v in ipairs(self.chants) do if v.IsPlaying then v:Pause() end end
    end
    for _,v in ipairs(self.hosts) do if v.IsPlaying then v:Pause() end end
    self.hostReady=nil
    for _,v in ipairs(self.voices) do if v.IsPlaying then v:Pause() end end
    for _,o in ipairs(self.pool) do o:Stop() end
    for _,o in pairs(self.hits) do o:Stop() end
    self.emphasis=1
    self.plan=nil
    self.ready=false
    self.spoken=false
    self.pulse=0
end
function A:prepare(d)
    self:cancel()
    local voice=self.voices[d.side]
    self.voice=voice
    local token=self.token
    self.limit=d.spec.durationMs/1000
    self.plan=d.direction
    self.take=d.take
    -- Only request chants the audience actually triggers. Preserve headroom for lead speech.
    self.fit=1
    local mood=D.moods[self.plan.mood]
    local words=0
    for _ in string.gmatch(d.spec.text,"%S+") do words+=1 end
    self.question=string.sub(d.spec.text,-1)=="?"
    self.emphasis=1
    if #d.spec.beats>1 and self.limit>3.45 and (self.plan.mood==5 or d.spec.intensityTier>=3) then
        self.murmur=math.min(self.limit-.98,d.spec.beats[1].durationMs/1000-.14)
    end
    self.voiceLine=D.reading(d.spec,self.plan.mood)
    self.adLib=false
    voice.Speed=math.clamp(math.max(mood[3]-.11,words/(self.limit*3.05)),.96,1.23)
    voice.PlaybackSpeed=1
    self.pitch.Pitch=2^((.48*mood[2]-.65)/12)
    task.spawn(function()
        local ok,status=pcall(function()
            voice.Text=self.voiceLine
            return voice:LoadAsync()
        end)
        -- If synthesis rejects a line, use a clean call to the room instead
        -- of resubmitting the same words. Never start audio for a stale bar.
        if token==self.token and not self.spoken and (not ok or status~=Enum.AssetFetchStatus.Success) then
            self.adLib=true
            self.voiceLine=({"One time for the front row!","Let me hear the whole room!"})[d.side]
            ok,status=pcall(function()
                voice.Text=self.voiceLine
                return voice:LoadAsync()
            end)
        end
        if token==self.token then
            self.ready=ok and status==Enum.AssetFetchStatus.Success
            if self.ready then
                self.fit=math.clamp(voice.TimeLength/math.max(.1,self.limit-.19),.95,1.31)
            end
        end
    end)
end
-- PDF order. Semitones, time scale, stress and the amount of space before the hit.
local inflections={
    {-.7,.98,.12,.07},{.32,1.045,.14,.02},{-1,.99,.13,.04},{-.41,1,.06,.03},
    {1.16,1.01,.19,.03},{-.28,1,.27,.06},{.73,.99,.19,.03},{-.61,1.01,.31,.04},
    {.42,1.03,.22,.03},{-.6,.99,.12,.08},{.17,1.045,.23,.03},{.97,1,.24,.05},
}
function A:expression(beat,fraction,progress)
    if not self.plan then return end
    local m=D.moods[self.plan.mood]
    -- Attack, hang back before the payoff, then stress the closing syllable.
    local u=math.clamp(fraction,0,1)
    local attack=math.sin(math.pi*math.min(1,u/.38))
    local stress=math.sin(math.pi*math.clamp((u-.47)/.53,0,1))
    local level=math.clamp(beat.accent*.20,.3,1)
    local finish=({-1.6,1.9,-2.1,-.8,2.65,-1.7})[self.plan.mood]
    local tail=self.question and 2.3 or finish
    local arc=(attack*.47+stress*.8)*level+tail*u*u*.54
    self.emphasis=.91+level*(.13*attack+.24*stress)
    local inflection=self.take and inflections[self.take.voice]
    local pace=1
    if inflection and progress then
        local distance=progress-self.take.accent
        local accent=math.exp(-(distance*10)^2)
        local before=math.exp(-((distance+.126)*14)^2)
        arc+=inflection[1]*(.45+accent)+.73*accent-.38*before
        pace=inflection[2]-inflection[4]*before
        self.emphasis=math.min(1.39,self.emphasis*(1+inflection[3]*accent-.12*before))
    end
    -- Use the player's actual position. A slow inflection or a late synthesis
    -- can otherwise leave the punchline playing underneath the crowd reply.
    local rate=self.fit*math.clamp(pace*(1.012+(m[3]-1.13)*.22+.068*attack-.061*stress),.91,1.13)
    local correction=1
    if self.ready and self.spoken and self.voice.IsPlaying and progress then
        local left=self.limit*(1-progress)
        local audioLeft=self.voice.TimeLength-self.voice.TimePosition
        local floorRate=audioLeft/math.max(.08,left-.08)
        if floorRate>rate then
            local adjusted=math.min(1.5,floorRate)
            correction=adjusted/rate
            rate=adjusted
        end
    end
    self.pitch.Pitch=2^((m[2]*.48-.65+arc)/12)/(self.fit*correction)
    self.voice.PlaybackSpeed=rate
end
function A:speak(t)
    if self.murmur and t>=self.murmur then
        self.murmur=nil
        self:roomSound("Murmur",1.06,.6)
    end
    if self.spoken or t<0 then return end
    if self.ready then
        self.spoken=true
        if t<self.limit-.25 then
            -- Keep the opening when it fits. Late spectators join the phrase
            -- in progress instead of seeking to the end of a short clip.
            local length=self.voice.TimeLength
            local seek=math.max(0,length-(self.limit-t-.08)*1.46)
            if t>.5 then seek=math.max(seek,length*t/self.limit) end
            self.voice.TimePosition=seek
            self.voice:Play()
        end
    elseif not self.fallbackAt or t>=self.fallbackAt then
        self.fallbackAt=self.limit -- visual captions stay live without repeated placeholder SFX
    end
end
function A:hit(id,tier)
    if tier>=3 then self.duck=.22 end
    self.pulse=.52
    self:cue(id,.54*10^((R.tiers[tier][5]+8)/20))
    if id=="tick" or id=="coin" or id=="modem" or id=="brass" then self:cue("thud",.18) end
end
local bass={[0]=49,[3]=49,[6]=73.42,[10]=58.27,[14]=65.41,[16]=49,[19]=98,[23]=58.27,[26]=55,[30]=43.65}
local lead={[2]=392,[7]=466.16,[8]=587.33,[13]=349.23,[18]=392,[22]=293.66,[25]=349.23,[29]=261.63}
local function approach(a,b,dt,rate)
    return a+(b-a)*(1-math.exp(-dt*rate))
end
function A:musicStep(dt,clock,talking,live,venue,ambient)
    local desired=self.songs[live and R.stageMusic[venue] or "RoundhouseMenu"]
    if not desired or not desired.IsReady then desired=self.songs.RoundhouseMenu end
    if not desired or not desired.IsReady then desired=nil end
    local goal=if talking then .158 elseif live then .39 else .48
    if self.duck>0 then goal*=.78 end
    if live then goal*=ambient end
    self.gain=approach(self.gain,goal,dt,if goal<self.gain then 13 else 4)
    -- Mute immediately at the hard radius. Let the loop run so stepping back in stays on beat.
    self.score.Volume=if self.quiet or (live and ambient<=0) then 0 else self.gain
    if desired and not desired.IsPlaying then
        -- Phase lock on entry only. Never seek on a bar, cheer or menu change.
        desired.TimePosition=if live and desired.TimeLength>0 then clock%desired.TimeLength else 0
        desired:Play()
    end
    local audible=desired and desired.IsPlaying
    for _,song in pairs(self.songs) do
        local active=song==desired
        local target=active and 1 or 0
        if math.abs(song.Volume-target)>.001 then
            song.Volume=approach(song.Volume,target,dt,6)
        elseif not active and song.IsPlaying then
            song:Stop()
            song.Volume=0
        end
    end
    return audible
end
function A:step(dt,clock,voice,ambient,far,live,venue)
    self.filter.Bypass=not far
    local talking=not self.silentVoice and (self.hosts[1].IsPlaying or self.hosts[2].IsPlaying or (self.voice and self.voice.IsPlaying))
    self.hostBus.Volume=self.silentVoice and 0 or voice*1.18
    self.chantBus.Volume=self.silentFX and 0 or voice*(talking and .34 or .71)
    self.fx.Volume=self.silentFX and 0 or ambient*(talking and .36 or .73)
    for _,v in ipairs(self.voices) do
        v.Volume=self.silentVoice and 0 or voice*(self.plan and D.moods[self.plan.mood][4] or .94)*(self.emphasis or 1)
    end
    self.bed.Volume=(self.silentFX or self.quiet) and 0 or ambient
    local mouth=math.clamp((self.level.RmsLevel-.006)*8,0,1)
    self.mouth=approach(self.mouth or 0,mouth,dt,mouth>(self.mouth or 0) and 49 or 19)
    local hasSong=self:musicStep(dt,clock,talking,live,venue,ambient)
    self.duck=math.max(0,self.duck-dt)
    self.pulse=math.max(0,self.pulse-dt)
    self.noise.PlaybackSpeed=.73+self.pulse
    self.crowd.Volume=self.pulse*(talking and .038 or .095)
    local tick=math.floor(clock*R.bpm/15)
    if tick~=self.last and not hasSong then
        local n=tick%32
        if n%8==0 or n==3 or n==14 or n==23 or n==26 then play(self.kick,.58,.72)
        elseif n%8==4 then play(self.snare,1.32,.32) end
        if n%2==0 then play(self.hat,3.6,n%4==0 and .084 or .13) end
        if bass[n] then play(self.bass,bass[n]/391,.6) end
        if lead[n] then play(self.lead,lead[n]/391,.21) end
        if n==15 or n>=29 then play(self.roll,2.2+.15*(n%4),.15) end
    end
    self.last=tick
end
return A
