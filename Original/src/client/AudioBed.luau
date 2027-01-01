-- One listener-local mixer. Never send a stage stream to the world mix.
local S=game:GetService("SoundService")
local R=require(game.ReplicatedStorage.BarBreak.Rules)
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
    self.noise.Volume=.19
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
    self.pool={}
    for k=1,2 do
        for i=1,#clips do table.insert(self.pool,player(i,self.fx,"Cue"..i)) end
    end
    self.flip={}
    self.voices={}
    for side=1,2 do
        local voice=node("AudioTextToSpeech","MC"..side)
        voice.VoiceId=side==1 and "3" or "4"
        voice.Speed=1.18
        wire(voice,filter)
        self.voices[side]=voice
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
function A:cancel()
    self.token+=1
    for _,v in ipairs(self.voices) do v:Pause() v.TimePosition=0 end
    for _,o in ipairs(self.pool) do o:Stop() end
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
    task.spawn(function()
        local ok,status=pcall(function()
            voice.Text=d.spec.text
            return voice:LoadAsync()
        end)
        if token==self.token then
            self.ready=ok and status==Enum.AssetFetchStatus.Success
            if self.ready then voice.Speed=math.clamp(voice.TimeLength/self.limit*1.18,1.05,1.65) end
        end
    end)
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
function A:step(dt,clock,voice,ambient,far)
    self.filter.Bypass=not far
    self.fx.Volume=ambient
    for _,v in ipairs(self.voices) do v.Volume=voice*.94 end
    self.bed.Volume=ambient*(self.duck>0 and 10^(-6/20) or 1)
    self.duck=math.max(0,self.duck-dt)
    self.pulse=math.max(0,self.pulse-dt)
    self.noise.PlaybackSpeed=.73+self.pulse
    self.crowd.Volume=.045+self.pulse*.36
    local tick=math.floor(clock*R.bpm/30)
    if tick~=self.last and not (self.music and self.music.IsReady) then
        if tick%4==0 or tick%8==5 then play(self.kick,.58,.72)
        elseif tick%4==2 then play(self.snare,1.32,.29) end
        if tick%2==1 then play(self.hat,3.6,.08) else self.hat:Stop() end
    end
    self.last=tick
end
return A
