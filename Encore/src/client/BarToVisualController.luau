local R=require(game.ReplicatedStorage.BarBreak.Rules)
local S=require(game.ReplicatedStorage.BarBreak.Season)
local D=require(game.ReplicatedStorage.BarBreak.Delivery)
local Room=require(script.Parent.Room)
local Art=require(script.Parent.Illustrate)
local Story=require(game.ReplicatedStorage.BarBreak.Story)
local Rig=require(script.Parent.ShowRig)
local E=require(script.Parent.Effects)
local Audio=require(script.Parent.AudioBed)
local Sheet=require(game.ReplicatedStorage.BarBreak.ShotList)
local Film=require(script.Parent.Cinema)
local P=game.Players.LocalPlayer
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local B={}
local function ease(x) return math.clamp(x,0,1) end
local function clock() return workspace:GetServerTimeNow() end
function B.new(gui)
    local self=setmetatable({gui=gui,venue=1,moveAt=0,tagAt=0,low=false,world={},markers={}}, {__index=B})
    local parent=Instance.new("Folder")
    parent.Name="LocalShow"
    parent.Parent=workspace
    self.show=parent
    self.rigs={Rig.new(1,parent),Rig.new(2,parent)}
    self.room=Room.new(parent,gui)
    self.fx=E.new(parent)
    self.audio=Audio.new()
    self.ink=Instance.new("ColorCorrectionEffect")
    self.ink.Parent=game.Lighting
    local hub=workspace:WaitForChild("BarbreakHub")
    for i,v in ipairs(R.venues) do
        local stage=hub:WaitForChild("S"..i)
        local group={}
        for _,part in ipairs(stage:GetChildren()) do
            if part.Name=="Cone" or part.Name=="Truss" or part.Name=="Bill" or part.Name=="Tile"
                or part.Name=="Wand" or part.Name=="EQ" or part.Name=="Wood" then
                table.insert(group,{part,part.CFrame,part.Size})
            end
        end
        self.world[i]=group
    end
    return self
end
function B:select(i)
    if self.venue~=i then
        self:deform(0,0,0)
        self.venue=i
    end
end
function B:state(s)
    self:select(s.i)
    self.s=s
    self.room:seat(s.row)
    for j,rig in ipairs(self.rigs) do
        local f=s.fighters[j]
        local avatar=f and f.avatar or j
        if rig.avatar~=avatar then
            rig:destroy()
            rig=Rig.new(j,self.show,avatar)
            self.rigs[j]=rig
        end
        rig.mic.Color=Color3.fromHex(S.looks[f and f.look or 1][2])
    end
    if s.phase~="Drop" then
        self.drop=nil
        -- A late reply may ring into the choice screen, never the next line.
        self.audio:cancel(s.phase=="Pick" or s.phase=="Vote")
    end
    if s.phase=="Coin" or s.phase=="Result" then self.audio:cue("coin") end
    if s.phase=="Walkout" then self.audio:cue("crowd") self.audio:intro(s.fighters,clock()-s.started) end
    if s.fighters[2] then
        local sign=workspace.BarbreakHub["S"..s.i].Bill.SurfaceGui.Title
        sign.TextWrapped=true
        sign.Text=s.fighters[1].name.."   VS   "..s.fighters[2].name
        sign.Size=UDim2.fromScale(.96,.54)
        sign.Position=UDim2.fromScale(.02,.045)
    end
end
function B:exit()
    self.audio:cancel()
    self.drop,self.s=nil,nil
    self.room:reset()
    local title=workspace.BarbreakHub["S"..self.venue].Bill.SurfaceGui.Title
    title.Text="BARBREAK"
    title.Size=UDim2.fromScale(.98,.9)
    title.Position=UDim2.fromScale(.01,.05)
    self:deform(0,0,0)
end
function B:direct(direction)
    if self.drop and self.drop.spec.barId==direction.id then
        self.drop.direction=direction
        self.audio.plan=direction
        if self.gui.s and self.gui.s.phase=="Drop" and self.gui.page~="invite" then self.gui:render() end
    end
end
function B:reaction(data)
    if not self.drop or self.drop.spec.barId~=data.id then return end
    self.room:react(data.index,clock(),self.drop.take and self.drop.take.room)
    self.audio:chant(data.index)
end
function B:bar(d)
    d.direction=d.direction or D.plan(d.spec)
    self.drop=d
    d.pages=Story.plan(d.spec,d.culture)
    d.take=Sheet.get(d.spec,d.culture)
    if d.take then d.take.sofa=Story.inLounge(d.spec) end
    self.show:SetAttribute("GuideId",d.take and d.take.code)
    self.show:SetAttribute("SetName",d.take and d.take.name)
    self.show:SetAttribute("Signature",d.take and d.take.signature or false)
    self.shot=nil
    self.hit,self.prelap,self.tagAt=0,0,0
    self.audio.fallbackAt=nil
    self.audio:prepare(d)
    if d.reaction then self:reaction({id=d.spec.barId,index=d.reaction}) end
end
function B:move(d)
    self.moveAt=clock()
    self.action=d
    self.audio:cue("wave")
end
function B:deform(t,force,wave,fracture)
    local i=self.venue
    local still=force==0 and wave==0 and (not fracture or fracture<=.01)
    local skip=still and self.stillStage==i
    self.stillStage=if still then i else nil
    for k,item in ipairs(self.world[i]) do
        local p,cf=item[1],item[2]
        if skip and p.Name~="EQ" then continue end
        if p.Name=="Cone" then p.CFrame=cf+V(0,0,force*.38*sin(t*56))
        elseif p.Name=="Tile" then
            if fracture and fracture>.01 then
                local side=k%2==0 and 1 or -1
                p.CFrame=cf*C(side*fracture*.78,fracture*(k%3)*.25,0)*A(side*.29*fracture,0,side*.082*fracture)
            elseif i==3 then p.CFrame=cf-V(0,force*.8,0)
            elseif i==4 then p.CFrame=cf+V(0,force*.54*sin(t*18+k),0)
            elseif i==2 then p.CFrame=cf*A(force*.11*sin(k),0,force*.13*cos(k))
            else p.CFrame=cf*A(0,0,force*.04*sin(k)) end
        elseif p.Name=="Truss" and i==3 then p.CFrame=cf*A(0,0,.08*sin(t*28)*force)
        elseif p.Name=="Wood" and i==4 then p.CFrame=cf*A(0,0,force*sin(k)*.1)
        elseif p.Name=="Bill" and i==2 then p.CFrame=cf*A(0,0,.04*sin(t*45)*force)
        elseif p.Name=="Wand" then p.CFrame=cf*A(0,0,wave*sin(t*7+k)*.9)
        elseif p.Name=="EQ" then p.Size=item[3]*V(1,1+.23*sin(k+t*9)+.38*force,1) end
    end
end
local calls={smell="FUNK!",cry="BOOHOO!",heavy="HEAVY!",food="FRIED!",fudge="FUDGE!",lag="999 MS",pixel="DIAL-UP",
    board="KING!",chess="CHECKMATE!",ghost="GAME OVER",room="24 / 7",cooked="COOKED!",broke="BROKE!",strike="POW!"}
function B:step(dt)
    local cam=workspace.CurrentCamera
    if not cam then return end
    local t=clock()
    local s,d=self.s,self.drop
    local gui=self.gui
    local v=R.venues[self.venue]
    local base=R.frame(self.venue,.72)
    local root=P.Character and P.Character:FindFirstChild("HumanoidRootPart")
    local distance=root and (root.Position-V(v.x,4,v.z)).Magnitude or 1000
    local voice,ambient,far=R.gate(self.venue,distance)
    local full=not self.low and (not s or distance<=45)
    local crossing=gui.preview and distance>=44
    if not s or crossing then voice,ambient,far=0,.65,false end
    if crossing and self.drop then
        self.audio:cancel()
        self.drop=nil
        d=nil
    end
    self.audio:step(dt,t-(s and s.tempo or 0),voice,ambient,far,s~=nil and not crossing and s.phase~="Queue",self.venue)
    local roam=gui.roam or (s and s.side==0 and gui.free)
    -- A nearby preview joins at server time. Respect an enrolled viewer's Walk toggle.
    local viewing=d and d.take and s and s.phase=="Drop" and ambient>0 and not crossing
        and (not roam or gui.preview~=nil) and t>=d.at and (t-d.at)*1000<d.spec.durationMs
    if viewing then roam=false end
    self.room.block=nil
    if gui.slate then
        gui.slate.Visible=not not viewing
        if viewing then
            local take=d.take
            local title=({take.name,"LIVE ON STAGE","FRONT ROW","OUTTAKE","★  "..take.name})[take.mode]
            if gui.slate.Text~=title then gui.slate.Text=title end
        end
    end
    self.room:walk(roam,t)
    if gui.roam and (not gui.preview or crossing) then
        if self.show.Parent then self.show.Parent=nil end
        self.ink.Enabled=false
        gui.bubble.Visible=false
        gui:impact(nil,false,0,t)
        self.shot=nil
        if cam.CameraType~=Enum.CameraType.Custom then cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 end
        return
    elseif not self.show.Parent then self.show.Parent=workspace end
    local elapsed=s and t-s.started or 0
    local origin={base*C(-4,0,0),base*C(4,0,0)}
    local host,hostTime,rise,fracture=nil,nil,0,0
    local poses={{},{}}
    local times={t,t}
    local eye,look=V(0,5.5,18),V(0,1.7,0)
    local zoom,shake,roll,flash,force,wave=0,0,0,0,0,0
    local caption,comic,cut=nil,nil,false
    local speechPos
    local location=base
    local fx=self.fx
    fx:begin()
    if s and s.phase=="Walkout" then
        local side=elapsed<R.intro and 1 or 2
        local e=s.fighters[side].entry
        local age=elapsed%R.intro
        host,hostTime=side,age
        self.audio:announce(side,age)
        local u=ease(age/1.46)
        local f=1-u
        local x=side==1 and -4 or 4
        local dx,dy,dz,tilt=0,0,0,0
        if e==1 or e==7 or e==11 then
            dy=(e==7 and 19 or 12)*math.max(0,1-(u*1.5)^2)
            tilt=e==7 and pi*2*f or 0
            force=math.max(0,1-math.abs(u-.67)*7)
        elseif e==2 or e==8 then dz=-10*f poses[side].step=.53*sin(14*age)
        elseif e==3 then dx=x*math.floor(f*4) dz=-4*f
        elseif e==4 then dx=x*3*f*f tilt=.46*f poses[side].step=sin(23*age)*f
        elseif e==5 then dy=f*4+sin(u*pi)*1.2
        elseif e==6 or e==10 then dy=u<.19 and 28 or 0
        elseif e==9 then poses[side].arm=2.5*f
        else dx=x*3*f dy=1.2*f tilt=-.42*f end
        origin[side]*=C(dx,dy,dz)*A(0,tilt,tilt)
        origin[3-side]*=C(0,-75,0)
        if age>1.6 then poses[side].gesture=6 poses[side].power=.61+.25*sin(t*6) end
        if age<1.8 then fx:entrance(origin[side],e,age) end
        poses[side].bend=force
        if force>0 then poses[side].arm=.48+force*.91 end
        eye=V(x*.62+2*sin(pi*u),1.7+u*2,12.5+f*3+dz*.36)
        look=V(x*.71+dx*.4,2.15+math.min(dy,16)*.88,dz*.78)
        roll=full and -.06*f*x/4 or 0
        if age>1.22 then
            eye=V(0,4.88,16.8)
            look=V(0,2.64,0)
        end
    elseif s and s.phase=="Coin" then
        fx:coin(base,ease(elapsed/1.8))
        eye=V(0,19,3)
        look=V(0,3,0)
    elseif s and s.phase=="Pick" and t-self.moveAt<1 then
        local m=self.action
        poses[m.side].arm=m.id==3 and 1.2 or 2.36
        poses[m.side].lean=.22*sin(t*14)
        wave=m.id==2 and 1 or 0
    elseif s and d and ambient>0 then
        local ms=(t-d.at)*1000
        local spec=d.spec
        local tier=spec.intensityTier
        if ms>=0 and ms<spec.durationMs then
            caption=spec.text
            self.audio:speak(ms/1000)
            for k,b in ipairs(spec.beats) do
                local age=ms-b.startMs
                if age<0 or age>=b.durationMs then continue end
                local page=d.pages[k]
                local motion=d.direction.beats[k]
                local mood=D.moods[d.direction.mood]
                local u0=age/b.durationMs
                self.audio:expression(motion,u0,ms/spec.durationMs)
                local hit=age-240
                local stopped=math.clamp(hit,0,b.hitstopMs)
                local a=math.max(0,hit-stopped)/1000
                local u=ease(a/((b.durationMs-240-b.hitstopMs)/1000))
                local side=d.side
                local victim=3-side
                local g=b.vfxPresets[1]
                local key=spec.cameraTrack[k]
                local x=side==1 and 4 or -4
                if d.take and not roam then
                    local take=d.take
                    cut=Film.isSet(take)
                    local progress=ms/spec.durationMs
                    if cut then location=base*C(0,180,0) end
                    if hit>=0 and k>self.hit then
                        self.hit=k
                        self.audio:hit(b.audioBedOverride,tier)
                    end
                    if not d.accented and progress>=take.accent then
                        d.accented=true
                        if progress-take.accent<.13 then self.audio:cue(take.sfx,.46) end
                    end
                    eye,look,roll,rise,fracture=Film.frame(fx,location,take,page,k,#spec.beats,
                        progress,u0,side,origin,poses,times,self.low)
                    if take.mode==3 and k>1 then self.room.block={id=take.action,u=u0} end
                    if not cut then
                        force=hit>=0 and ease(1-a*2.8) or 0
                        wave=sin(pi*u0)
                        if hit>=0 and take.mode==2 then fx:venue(origin[victim],self.venue,1-force) end
                    end
                    if not self.low then
                        local pop=ease(1-math.abs(progress-take.accent)*19)
                        shake=pop*key.shakeAmp*(d.block and .36 or .46)
                        zoom=pop*(take.signature and 3 or 1.41)
                    end
                    comic=page.label~="" and page.label or nil
                else
                    if hit<0 then
                        local wind=math.sin(age/240*pi*.5)
                        poses[side].lean=.25*x/4*wind
                        poses[side].bend=wind
                        zoom=3*age/240
                        poses[side].arm=.88
                    else
                        if k>self.hit then self.hit=k self.audio:hit(b.audioBedOverride,tier) end
                        if b.cutawayScene and age>=380 and k>self.prelap then
                            self.prelap=k
                            self.audio:cue(g=="room" and "tick" or "crowd",.25)
                        end
                        force=ease(1-a*2)
                        wave=.55+.45*u
                        local dst=if b.reverse then side else victim
                        local target=origin[victim]
                        if b.reverse then
                            target=target:Lerp(origin[side],ease(a*3.8))
                            x=-x
                        end
                        if hit<b.hitstopMs then times={t-hit/1000,t-hit/1000} end
                        if g=="lag" or g=="pixel" then
                            times[dst]=math.floor(t*4)/4
                            origin[dst]*=C(.7*sin(times[dst]*22),0,0)
                        end
                        cut=full and not roam and b.cutawayScene~=nil and age>=490 and age<490+b.cutMs
                        if cut and g=="room" then
                            location=base*C(0,110,0)
                            origin[dst]=location*C(x,0,0)
                            target=origin[dst]
                        end
                        if g=="room" and not cut then
                            fx:burst(target,u,"FFD340",8)
                        elseif distance<=45 or not b.cutawayScene then
                            fx:gag(g,target,a,u,poses[dst],spec.parodyMappings[1])
                        else
                            comic=calls[g] or "HIT!"
                        end
                        fx:venue(target,self.venue,1-force)
                        poses[dst].lean=-x*.085*force+ (g=="cry" and sin(t*30)*.12 or 0)
                        local recoil=math.sin(math.min(1,a*2.4)*pi)*math.exp(-a*2.4)
                        if not cut then
                            origin[dst]*=C(x*.36*recoil,.42*recoil,0)
                            poses[dst].bend=.76*force
                            poses[dst].arm=.53*force
                        end
                        if side~=dst then
                            poses[side].arm=1.31*force+.22*u
                            poses[side].lean=-x*.047*force
                        end
                        if full and (force>.1 or cut or tier==2) then
                            comic=b.reverse and "REVERSE!" or calls[g] or (spec.parodyMappings[1] and spec.parodyMappings[1].parodyName) or "HIT!"
                        end
                        if full then
                            zoom=(50-key.fov)*force
                            shake=key.shakeAmp*force*(d.block and .85 or 1)
                            roll=math.rad(key.dutchDeg)*force
                            flash=hit<b.impactFrames*1000/60 and tier or 0
                            if cut then
                                eye=V(x*.77,5.6,g=="room" and 15 or 13)
                                look=V(x,3,0)
                            else look=V(x*.64*force,1.8+force,0) end
                        end
                        if u>.82 and self.tagAt<k then self.tagAt=k self.audio:cue("crowd",.31) end
                    end
                    -- Hold both performers, the floor and the living illustration in the same shot.
                    if g~="room" or not cut then
                        eye=V(0,5.4,17.7)
                        look=V(0,2.53,0)
                        zoom=math.min(zoom,3.4)
                        roll=roll*.47
                        if hit>=0 and page.object=="door" then
                            origin[victim]*=C(-x*math.sin(math.pi*u),-8*math.sin(math.pi*u)^4,0)*A(0,math.pi*2*u,0)
                        end
                        if page.object=="bin" and u0>.53 then
                            local bounce=sin(pi*(u0-.53)/.47)
                            origin[victim]*=C(.31*x*bounce,1.13*bounce,0)*A(0,0,-.36*bounce)
                        end
                        Art.draw(fx,base,page,u0,side,self.low)
                        if page.object=="crowd" then rise=sin(u0*pi) end
                        if (page.action=="slam" or page.action=="split" or (k==#spec.beats and tier>=4)) and hit>=0 then
                            fracture=sin(pi*u)*(full and 1 or .24)
                            if full then Art.fracture(fx,base,page,u,tier/5) end
                        end
                        comic=not roam and page.label~="" and page.label.."!" or nil
                        if not roam then cut=false end
                    end
                end
                if k~=self.drawn or self.artId~=spec.barId then
                    self.drawn=k
                    self.artId=spec.barId
                    self.show:SetAttribute("BarId",spec.barId)
                    self.show:SetAttribute("Clause",k)
                    self.show:SetAttribute("Scene",page.object.."."..page.action)
                end
                local pose=poses[side]
                local phase=if hit<0 then age/240*pi*.5 else pi*.5+math.min(1,a*1.24)*pi*.5
                local kick=math.sin(phase)*motion.energy*mood[5]
                pose.feeling=d.direction.mood
                pose.gesture=motion.move
                pose.power=kick
                pose.swing=pose.swing or .18*math.sin(2*pi*u0+motion.accent)
                pose.bend=(pose.bend or 0)+.22*kick
                break
            end
        end
    end
    for i,rig in ipairs(self.rigs) do
        local performing=d and d.side==i and s and s.phase=="Drop"
        if performing and self.audio.ready and not self.audio.silentVoice then poses[i].mouth=self.audio.mouth end
        local head=rig:pose(origin[i],times[i],performing,poses[i])
        if d and d.side==i and caption then speechPos=head+V(0,1.72,0) end
    end
    self.room:step(base,t,s~=nil,host,hostTime,rise,self.audio.mouth)
    self:deform(t,force,wave,fracture)
    fx:finish()
    gui:impact(comic,cut,full and not roam and force or 0,t)
    if roam then gui.comic.Text="" flash=0 end
    self.ink.Enabled=flash>0
    if flash>0 then
        self.ink.Contrast=if flash==2 then .23 elseif flash==3 or flash==5 then -1 else .82
        self.ink.Saturation=flash==2 and 0 or -1
        self.ink.Brightness=if flash==2 then .26 elseif flash==3 or flash==5 then .14 else -.16
        self.ink.TintColor=flash>=4 and Color3.fromRGB(255,93,106) or Color3.fromRGB(210,248,255)
    end
    if roam then
        self.shot=nil
        if cam.CameraType~=Enum.CameraType.Custom then cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 end
    else
        cam.CameraType=Enum.CameraType.Scriptable
        local ratio=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)
        if ratio<1.5 and not viewing then look+=V(0,(1.5-ratio)*1.7,0) end
        if ratio<1.22 then eye=V(eye.X,eye.Y,eye.Z*1.22/ratio) end
        -- Smooth motion within a shot only. Never interpolate through a cutaway or another stage.
        local target=location*CFrame.lookAt(eye,look)*A(0,0,roll)
        local weight=1-math.exp(-math.min(dt,.12)*(full and 17 or 13))
        if viewing and d.take.camera==10 and not d.snap and t-d.at>=d.spec.durationMs*.00045 then
            self.shot=nil
            d.snap=true
        end
        if self.shot and (self.shot.Position-target.Position).Magnitude<9 and self.wasCut==cut then
            target=self.shot:Lerp(target,weight)
            zoom=self.lens+(zoom-self.lens)*weight
        end
        self.shot,self.lens,self.wasCut=target,zoom,cut
        cam.FieldOfView=50-zoom
        cam.CFrame=target*C(shake*.13*sin(t*46),shake*.10*cos(t*37),0)
        if viewing and cut then
            local offset=V(0,.45,0)
            fx:clearFaces(cam.CFrame.Position,self.rigs[1].mouth.CFrame.Position+offset,self.rigs[2].mouth.CFrame.Position+offset)
        end
    end
    gui:overhead(speechPos,if cut or not roam then nil else caption)
    if gui.preview and host then caption=R.announce(s.fighters[host]) end
    if gui.preview and caption then
        gui.words.Text=caption
        gui.bubble.Position=UDim2.fromOffset(330,378)
        gui.bubble.Visible=true
    end
end
return B
