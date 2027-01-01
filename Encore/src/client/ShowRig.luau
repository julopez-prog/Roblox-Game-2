-- Two client-side articulated stage personas. No edits to player physics or avatar joints.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
local Rig={}
local dark="18142B"
local cream="FFF4CF"
function Rig.new(side,parent,avatar)
    local self=setmetatable({side=side,parts={},scale=1},{__index=Rig})
    side=avatar or side
    self.avatar=side
    local s=side==1 and 1 or -1
    local tint=side==3 and "FFCE29" or side==1 and "37DFFF" or "FF4663"
    local shade=side==3 and "672294" or side==1 and "1562A3" or "9B2045"
    local skin=side==1 and "B36B49" or "F9BE83"
    local hair=side==3 and "221836" or side==1 and "212341" or "602B60"
    local function add(group,size,cf,col,glow,ball)
        local p=Instance.new("Part")
        p.Name=group
        p.Size=size
        p.Anchored=true
        p.CanCollide=false
        p.CanQuery=false
        p.CanTouch=false
        p.Color=Color3.fromHex(col)
        p.Material=glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
        if ball then p.Shape=Enum.PartType.Ball end
        p.Parent=parent
        table.insert(self.parts,{p,group,cf,size,p.Color})
        return p
    end
    for j=-1,1,2 do
        local leg=j==1 and "L" or "R"
        add(leg,V(.81,1.6,.84),C(0,-.65,0),dark)
        add(leg,V(.84,.22,.87),C(0,-1.26,0),shade)
        add(leg,V(.96,.54,1.35),C(0,-1.66,.2),cream)
        add(leg,V(1,.16,1.39),C(0,-1.9,.2),tint)
        add(leg,V(.65,.2,.06),C(0,-1.58,.9),shade)
        local arm=j==1 and "Mic" or "Free"
        add(arm,V(.8,1.23,.88),C(0,-.4,0),shade)
        add(arm,V(.83,.35,.92),C(0,-.81,0),tint)
        add(arm.."Hand",V(.65,1.02,.7),C(0,-.45,0),skin)
        add(arm.."Hand",V(.74,.22,.77),C(0,-.44,0),dark)
        add("Head",V(.48,.89,.85),C(j*1.07,.05,0),dark,true,false)
        add("Head",V(.32,.72,.72),C(j*1.26,.05,0),tint,true,true)
        add("Head",V(.41,.16,.09),C(j*.44,.07,.933)*A(0,0,j*.22),cream,true)
        add("Head",V(.15,.21,.11),C(j*.38,.09,.94),dark)
        add("Head",V(.6,.14,.12),C(j*.46,.29,.96)*A(0,0,j*.3),hair)
    end
    add("Handle",V(.24,1.12,.24),C(),dark)
    self.mic=add("Handle",V(.57,.57,.57),C(0,.68,0),dark,false,true)
    add("Handle",V(.31,.13,.31),C(0,.38,0),tint,true)
    add("Body",V(2.04,2.12,1.16),C(),tint)
    add("Body",V(1.18,2.14,1.22),C(),dark)
    add("Body",V(2.22,.48,1.42),C(0,.94,-.03),shade)
    add("Body",V(2.13,.23,1.29),C(0,-.94,0),shade)
    add("Body",V(.57,.57,.11),C(0,.05,.68)*A(0,0,.78),"FFCC48",true)
    for j=-1,1,2 do add("Body",V(.07,.84,.07),C(.21*j,.59,.68)*A(0,0,-j*.45),cream) end
    add("Head",V(2.05,1.87,1.82),C(),skin)
    self.mouth=add("Head",V(.56,.11,.09),C(0,-.42,.95)*A(0,0,.13*s),dark)
    add("Head",V(2.18,.6,1.96),C(0,.86,0),hair)
    if side==3 then
        add("Head",V(2.72,.15,2.36),C(0,1,0),tint)
        add("Head",V(2.1,.8,1.77),C(0,1.32,0),dark)
        add("Head",V(2.17,.2,1.82),C(0,1.2,0),tint)
        add("Head",V(2.28,.48,.24),C(0,.06,1),dark)
        for j=-1,1,2 do add("Head",V(.62,.09,.11),C(j*.55,.1,1.16)*A(0,0,.22),tint,true) end
    elseif s==1 then
        add("Head",V(2.36,.65,2.12),C(0,1,0)*A(0,0,-.12),shade)
        add("Head",V(2.36,.17,1.18),C(.16,.74,1)*A(0,.18,-.12),tint)
        add("Head",V(.5,.38,.08),C(0,1,1.1),cream)
        for j=-2,2 do add("Head",V(.45,.8,.45),C(j*.44,.38,-.92)*A(.2,0,.15*j),hair) end
    else
        for j=-2,2 do add("Head",V(.72,1.32,.93),C(j*.44,1.09,.08)*A(-.35,0,-.32*j+.32),hair) end
        add("Head",V(2.3,.28,2.01),C(0,.55,0),tint)
        add("Head",V(1.04,1.04,1.04),C(-1.12,1.12,-.36),shade,false,true)
    end
    return self
end
function Rig:destroy()
    for _,row in ipairs(self.parts) do row[1]:Destroy() end
end
function Rig:pose(origin,time,perform,pose)
    local s=self.side==1 and 1 or -1
    local beat=sin(time*math.pi*10/3)
    local sway=cos(time*math.pi*5/3)
    local bob=(beat+1)*.09
    local bend=pose.bend or 0
    local swing=pose.arm or 0
    local power=pose.power or 0
    local g=pose.gesture or 1
    local arc=({1.4,.7,2.6,.55,1.03,2.23})[g]
    local lift=({-.55,-1.26,.05,-.3,-.22,.03})[g]
    if pose.hold then power=math.max(power,pose.hold) end
    if power>0 then swing=arc*power end
    if g==5 then bob+=power*.18 end
    local shrug,fold,inspect=pose.shrug or 0,pose.fold or 0,pose.inspect or 0
    local body=origin*C(s*.09*sway,2.96+bob-.32*bend,0)*A(.04*beat+.14*bend,pose.street and .08*sway or s*(.48+.1*sway+.11*swing),pose.lean or -.04*sway)
    local expression=pose.feeling or 1
    local tilt=({-.06,.04,.16,-.1,-.17,.08})[expression]
    local head=body*C(0,1.92,0)*A(.05*beat+tilt*power+(pose.nod or 0)+inspect*.27,pose.street and 0 or s*.19,sway*.06+(pose.swing or 0))
    local voice=perform and (pose.mouth or math.abs(sin(time*18)*cos(time*7))) or 0
    self.mouth.Size=V(.56+.08*power,.11+(.26+.09*power)*voice,.09)
    local joints={Body=body,Head=head,L=origin*C(.61,2,0)*A(pose.seated and -1.36 or (pose.step or 0),0,.126),
        R=origin*C(-.61,2,0)*A(pose.seated and -1.36 or -(pose.step or 0),0,-.126),
        Mic=body*C(s*1.38,.7,0)*A(pose.street and (pose.step or 0) or perform and -1.18+.08*beat or -.35+.12*beat,s*.15,s*.1),
        Free=body*C(-s*1.31,.67,0)*A(pose.street and -(pose.step or 0) or -.35+.18*sway+lift*power,s*(pose.swing or 0),-s*(.28+swing))}
    if shrug>0 then joints.Free*=C(0,shrug*.35,0)*A(0,0,-s*1.13*shrug) end
    if inspect>0 then joints.Mic*=A(-.79*inspect,0,0) end
    if fold>0 then
        joints.Free*=A(-.62*fold,0,s*.68*fold)
        joints.Mic*=A(-.62*fold,0,-s*.68*fold)
    end
    local elbow=joints.Mic*C(0,-.95,0)
    local grip=perform and body*C(s*.81,1.07+.06*beat,1.48) or elbow*C(-s*.12,-.74,.58)
    local function between(a,b)
        local dy=(a-b).Unit
        local dx=dy:Cross(Vector3.zAxis)
        if dx.Magnitude<.05 then dx=dy:Cross(Vector3.xAxis) end
        return CFrame.fromMatrix(a,dx.Unit,dy)
    end
    local tip=perform and head*C(s*.26,-.48,1.32) or grip*C(0,.54,.33)
    joints.Handle=between(grip.Position,2*grip.Position-tip.Position)
    joints.MicHand=between(elbow.Position,grip.Position)
    joints.FreeHand=joints.Free*C(0,-.94,0)*A(-.42-.26*beat-.78*power*(g==4 and 1 or 0),0,-s*(.06+.21*swing-(g==6 and 1.3*power or 0)))
    for _,row in ipairs(self.parts) do
        local p,k,offset=row[1],row[2],row[3]
        p.CFrame=joints[k]*offset
        local scale=k=="Body" and (pose.heavy or 1) or 1
        if scale~=self.scale and k=="Body" then p.Size=row[4]*scale end
        if k=="Head" and math.abs(row[4].X-2.05)<.001 then p.Color=pose.tint or row[5] end
        if k=="Head" and (math.abs(row[4].X-.15)<.001 or math.abs(row[4].X-.41)<.001) then
            p.Size=row[4]*V(1,1-.89*(pose.blink or 0),1)
        end
    end
    self.scale=pose.heavy or 1
    return head.Position
end
return Rig
