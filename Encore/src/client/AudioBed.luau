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
    self.noise.Volume=.12
    self.noise.PlaybackSpeed=.75
    self.noise:Play()
    self.crowd=player(4,self.bed,"Gallery",true)
    self.crowd.Volume=.045
    self.crowd.PlaybackSpeed=.48
    self.crowd:Play()
    if R.music~="" then
        self.music=player(R.music,self.bed,"AfterHours",true)
        self.music.Volume=.48
        self.music:Play()
    end
    self.kick=player(1,self.bed,"Kick")
    self.hat=player(7,self.bed,"Hat")
    self.snare=player(2,self.bed,"Clap")
    -- Pitched local chime and percussion. Sixteenth-note clock follows the stage epoch.
    self.bass=player(5,self.bed,"808")
    self.lead=player(5,self.bed,"Stab")
    self.roll=player(7,self.bed,"Roll")
    self.pool={}
    for k=1,2 do
        for i=1,#clips do table.insert(self.pool,player(i,self.fx,"Cue"..i)) end
    end
    self.flip={}
    self.voices={}
    self.pitch=node("AudioPitchShifter","DeliveryPitch")
    self.pitch.Pitch=1
    wire(self.pitch,filter)
    for side=1,2 do
        local voice=node("AudioTextToSpeech","MC"..side)
        voice.VoiceId=side==1 and "3" or "4"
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
    local row=presets[id]
    local i=row and row[1] or 1
    self.flip[i]=not self.flip[i]
    local o=self.pool[i+(self.flip[i] and 0 or #clips)]
    if row and o.IsReady then play(o,row[2],volume or .38)
    else
        -- Procedural granular fallback using local transients and a rising noise envelope.
        self.pulse=.42
        play(self.pool[1],.55,volume or .5)
        play(self.pool[2],1.75,.21)
    end
end
local voices={"3","4","1","2"}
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
            obj.Speed=({1.22,1.08,1.4,1.16})[tone]
            obj.PlaybackSpeed=({1.04,.94,1.08,.91})[tone]
            obj.Text=R.announce(f)
            local ok,status=pcall(function() return obj:LoadAsync() end)
            if current~=self.token then return end
            if not ok or status~=Enum.AssetFetchStatus.Success then
                task.wait(.52)
                if self.token~=current then return end
                obj.Text="Make some noise for the "..R.styles[f.style][1].." from "..f.city.."!"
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
        local amount=({.12,.046,.074,.087})[curve.tone]*(.62+.11*curve.hype)
        local pitch=math.sin(u*math.pi*4-.4)*.54+math.max(0,u-.64)*2.15
        obj.PlaybackSpeed=curve.speed*(1+amount*pitch)
        obj.Volume=math.clamp(.94+amount*math.sin(u*11),.78,1.12)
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
    self:cue(i==6 and "scratch" or "crowd",.29)
    v.PlaybackSpeed=i==6 and .72 or .94
    v.TimePosition=0
    v:Play()
end
function A:cancel()
    self.token+=1
    for _,v in ipairs(self.hosts) do if v.IsPlaying then v:Pause() end end
    for _,v in ipairs(self.chants) do if v.IsPlaying then v:Pause() end end
    self.hostReady=nil
    for _,v in ipairs(self.voices) do if v.IsPlaying then v:Pause() end end
    for _,o in ipairs(self.pool) do o:Stop() end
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
    -- Only request chants the audience actually triggers. Preserve headroom for lead speech.
    self.fit=1
    local mood=D.moods[self.plan.mood]
    local words=0
    for _ in string.gmatch(d.spec.text,"%S+") do words+=1 end
    voice.Speed=math.clamp(math.max(mood[3],words/(self.limit*2.9)),1,1.58)
    voice.PlaybackSpeed=1
    self.pitch.Pitch=2^(mood[2]/12)
    task.spawn(function()
        local ok,status=pcall(function()
            voice.Text=d.spec.text
            return voice:LoadAsync()
        end)
        if token==self.token then
            self.ready=ok and status==Enum.AssetFetchStatus.Success
            if self.ready then
                self.fit=math.clamp(voice.TimeLength/math.max(.1,self.limit-.22),1,1.36)
            end
        end
    end)
end
function A:expression(beat,fraction)
    if not self.plan then return end
    local m=D.moods[self.plan.mood]
    local lift=math.sin(fraction*math.pi)*((beat.accent-2.5)*.67)
    local bend=({-.86,1.26,-1.54,-.39,2.1,-1.11})[self.plan.mood]*fraction
    self.pitch.Pitch=2^((m[2]+lift+bend)/12)/self.fit
    self.voice.PlaybackSpeed=self.fit*math.clamp(.99+(m[3]-1.13)*.44+.033*math.sin(fraction*6.28),.92,1.09)
end
function A:speak(t)
    if self.spoken or t<0 then return end
    if self.ready then
        self.spoken=true
        if t<self.limit-.25 then
            self.voice.TimePosition=math.min(self.voice.TimeLength,t)
            self.voice:Play()
        end
    elseif not self.fallbackAt or t>=self.fallbackAt then
        self.fallbackAt=t+.34
        self:cue("wave",.12)
    end
end
function A:hit(id,tier)
    if tier>=3 then self.duck=.22 end
    self.pulse=.52
    self:cue(id,.54*10^((R.tiers[tier][5]+8)/20))
    if id~="thud" then self:cue("thud",.26) end
end
local bass={[0]=49,[3]=49,[6]=73.42,[10]=58.27,[14]=65.41,[16]=49,[19]=98,[23]=58.27,[26]=55,[30]=43.65}
local lead={[2]=392,[7]=466.16,[8]=587.33,[13]=349.23,[18]=392,[22]=293.66,[25]=349.23,[29]=261.63}
function A:step(dt,clock,voice,ambient,far,live)
    self.filter.Bypass=not far
    self.hostBus.Volume=self.silentVoice and 0 or voice
    self.chantBus.Volume=self.silentFX and 0 or voice*(talking and .43 or .68)
    local talking=self.hosts[1].IsPlaying or self.hosts[2].IsPlaying or (self.voice and self.voice.IsPlaying)
    self.fx.Volume=self.silentFX and 0 or ambient*(talking and .26 or .61)
    for _,v in ipairs(self.voices) do v.Volume=self.silentVoice and 0 or voice*(self.plan and D.moods[self.plan.mood][4] or .94) end
    self.bed.Volume=self.quiet and 0 or ambient*(self.duck>0 and 10^(-6/20) or 1)
    self.duck=math.max(0,self.duck-dt)
    self.pulse=math.max(0,self.pulse-dt)
    self.noise.PlaybackSpeed=.73+self.pulse
    self.crowd.Volume=.029+self.pulse*(talking and .12 or .25)
    local tick=math.floor(clock*R.bpm/15)
    if tick~=self.last and not (self.music and self.music.IsReady) then
        local n=tick%32
        if n%8==0 or n==3 or n==14 or n==23 or n==26 then play(self.kick,.58,talking and .46 or .66)
        elseif n%8==4 then play(self.snare,1.32,talking and .19 or .3) end
        if n%2==0 then play(self.hat,3.6,n%4==0 and .078 or .125) end
        if live then
            if bass[n] then play(self.bass,bass[n]/391,.49) end
            if lead[n] then play(self.lead,lead[n]/391,.17) end
            if n==15 or n>=29 then play(self.roll,2.2+.15*(n%4),.15) end
        else
            self.bass:Stop()
            self.lead:Stop()
        end
    end
    self.last=tick
end
return A
