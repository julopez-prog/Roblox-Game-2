-- Two client-side articulated stage personas. No edits to player physics or avatar joints.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
local Rig={}
local dark="18142B"
local cream="FFF4CF"
function Rig.new(side,parent)
    local self=setmetatable({side=side,parts={},scale=1},{__index=Rig})
    local s=side==1 and 1 or -1
    local tint=side==1 and "37DFFF" or "FF4663"
    local shade=side==1 and "1562A3" or "9B2045"
    local skin=side==1 and "B36B49" or "F9BE83"
    local hair=side==1 and "212341" or "602B60"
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
        add(arm,V(.65,.78,.7),C(0,-1.29,0),skin)
        add(arm,V(.74,.22,.77),C(0,-1.19,0),dark)
        add("Head",V(.48,.89,.85),C(j*1.07,.05,0),dark,true,false)
        add("Head",V(.32,.72,.72),C(j*1.26,.05,0),tint,true,true)
        add("Head",V(.41,.16,.09),C(j*.44,.07,.933)*A(0,0,j*.22),cream,true)
        add("Head",V(.15,.21,.11),C(j*.38,.09,.94),dark)
        add("Head",V(.6,.14,.12),C(j*.46,.29,.96)*A(0,0,j*.3),hair)
    end
    add("Mic",V(.24,1.03,.24),C(0,-1.54,.38)*A(1.32,0,0),dark)
    add("Mic",V(.54,.54,.54),C(0,-1.65,.92),dark,false,true)
    add("Mic",V(.31,.1,.31),C(0,-1.61,.66)*A(1.32,0,0),tint,true)
    add("Body",V(2.04,2.12,1.16),C(),tint)
    add("Body",V(1.18,2.14,1.22),C(),dark)
    add("Body",V(2.22,.48,1.42),C(0,.94,-.03),shade)
    add("Body",V(2.13,.23,1.29),C(0,-.94,0),shade)
    add("Body",V(.57,.57,.11),C(0,.05,.68)*A(0,0,.78),"FFCC48",true)
    for j=-1,1,2 do add("Body",V(.07,.84,.07),C(.21*j,.59,.68)*A(0,0,-j*.45),cream) end
    add("Head",V(2.05,1.87,1.82),C(),skin)
    add("Head",V(.56,.11,.09),C(0,-.42,.95)*A(0,0,.13*s),dark)
    add("Head",V(2.18,.6,1.96),C(0,.86,0),hair)
    if s==1 then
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
function Rig:pose(origin,time,perform,pose)
    local s=self.side==1 and 1 or -1
    local beat=sin(time*math.pi*10/3)
    local sway=cos(time*math.pi*5/3)
    local bob=(beat+1)*.09
    local body=origin*C(0,2.96+bob,0)*A(0,s*.48,pose.lean or 0)
    local head=body*C(0,1.92,0)*A(.05*beat,s*.19,sway*.06)
    local joints={Body=body,Head=head,L=origin*C(.61,2,0)*A(pose.step or 0,0,.126),
        R=origin*C(-.61,2,0)*A(-(pose.step or 0),0,-.126),
        Mic=body*C(s*1.35,.65,0)*A(perform and -1.77 or -.54+.15*beat,0,-s*.28),
        Free=body*C(-s*1.31,.67,0)*A(-.35+.18*sway,0,-s*(.28+(pose.arm or 0)))}
    for _,row in ipairs(self.parts) do
        local p,k,offset=row[1],row[2],row[3]
        p.CFrame=joints[k]*offset
        local scale=k=="Body" and (pose.heavy or 1) or 1
        if scale~=self.scale and k=="Body" then p.Size=row[4]*scale end
        if k=="Head" and row[4].X==2.05 then p.Color=pose.tint or row[5] end
    end
    self.scale=pose.heavy or 1
    return head.Position
end
return Rig
