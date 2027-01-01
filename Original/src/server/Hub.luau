local R=require(game.ReplicatedStorage.BarBreak.Rules)
local Hub={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local ink,steel,white="16142B","35304B","FFF4CE"
local function part(parent,name,size,cf,color,neon,shape)
    local p=Instance.new("Part")
    p.Name=name
    p.Anchored=true
    p.CanCollide=name=="Floor"
    p.CanQuery=p.CanCollide
    p.CanTouch=false
    p.CastShadow=not neon
    p.Size=size
    p.CFrame=cf
    p.Color=Color3.fromHex(color)
    p.Material=neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
    if shape then p.Shape=shape end
    p.Parent=parent
    return p
end
local function sign(p,text,color)
    local g=Instance.new("SurfaceGui")
    g.Face=Enum.NormalId.Back
    g.CanvasSize=Vector2.new(1280,math.floor(1280*p.Size.Y/p.Size.X))
    g.LightInfluence=0
    g.Parent=p
    local l=Instance.new("TextLabel")
    l.Name="Title"
    l.BackgroundTransparency=1
    l.Size=UDim2.fromScale(.98,.9)
    l.Position=UDim2.fromScale(.01,.05)
    l.TextColor3=Color3.fromHex(color)
    l.Font=Enum.Font.GothamBlack
    l.TextScaled=true
    l.Text=text
    l.Parent=g
end
function Hub.build()
    if workspace:FindFirstChild("BarbreakHub") then return end
    local light=game:GetService("Lighting")
    light.ClockTime=0
    light.Brightness=1.6
    light.Ambient=Color3.fromRGB(128,123,158)
    light.OutdoorAmbient=Color3.fromRGB(132,128,162)
    local glow=Instance.new("BloomEffect")
    glow.Intensity=.19
    glow.Threshold=.94
    glow.Size=20
    glow.Parent=light
    local hub=Instance.new("Folder")
    hub.Name="BarbreakHub"
    local rng=Random.new(755)
    part(hub,"Floor",V(540,2,540),C(0,-1,0),"101120")
    local spawn=Instance.new("SpawnLocation")
    spawn.Anchored=true
    spawn.Neutral=true
    spawn.Duration=0
    spawn.Size=V(18,1,18)
    spawn.Color=Color3.fromHex(steel)
    spawn.Parent=hub
    sign(part(hub,"Welcome",V(34,6,1),C(0,7,-18),ink),"BARBREAK   /   01 — 04","DAFF55")
    for i,v in ipairs(R.venues) do
        local folder=Instance.new("Model")
        folder.Name="S"..i
        folder.Parent=hub
        local base=C(v.x,0,v.z)
        local tint=v.color
        local function block(n,x,y,z,w,h,d,col,lit,rot,shape)
            return part(folder,n,V(w,h,d),base*C(x,y,z)*(rot or C()),col,lit,shape)
        end
        local function disk(n,x,y,z,r,h,col,lit,flat)
            return block(n,x,y,z,h,r,r,col,lit,flat and A(0,0,math.pi/2) or A(0,math.pi/2,0),Enum.PartType.Cylinder)
        end
        local path=CFrame.lookAt(V(0,0,0),V(v.x,0,v.z))
        for _,x in ipairs({-6,6}) do part(folder,"Lane",V(.2,.06,138),path*C(x,.04,-83),tint,true) end
        for _,z in ipairs({-1,1}) do
            local post=block("Gate",0,6,34*z,31,4,.6,ink,false,z==-1 and A(0,math.pi,0) or C())
            sign(post,"0"..i.."   /   "..v.name:upper(),tint)
        end
        disk("Floor",0,.16,0,56,.32,ink,false,true)
        disk("Trim",0,.34,0,32,.12,tint,true,true)
        disk("Floor",0,.45,0,31.3,.18,steel,false,true)
        for n=-7,7 do
            local mat=block("Tile",0,.57,n*1.45,21,.1,1.41,({n%2==0 and "6B413D" or "523335","2C435A","3F3D59",n%2==0 and "A88761" or "8B7152"})[i])
            mat.Material=({Enum.Material.WoodPlanks,Enum.Material.Glass,Enum.Material.Metal,Enum.Material.Fabric})[i]
        end
        for _,x in ipairs({-4,4}) do
            disk("Circle",x,.64,0,6.6,.05,x<0 and "55DCFF" or "FF6574",true,true)
            disk("Mat",x,.68,0,6.3,.05,ink,false,true)
        end
        for _,x in ipairs({-10,10}) do
            block("Stack",x,4,-5,4,8,3,ink)
            for _,y in ipairs({2,5.9}) do
                disk("Rim",x,y,-3.42,3.45,.25,tint,true)
                disk("Cone",x,y,-3.24,3.2,.24,steel)
                disk("Hub",x,y,-3.06,1.65,.26,ink)
            end
            for k=0,5 do
                block("Strut",x*1.45,k*2.7,-10,.42,3.9,.4,steel,false,A(0,0,k%2==1 and .77 or -.77))
            end
            for side=-1,1,2 do block("Light",x*1.45+side*1.3,7,-10,.22,17,.25,tint,true) end
            for k=1,3 do
                local p=block("Lamp",x*.9+(k-2)*1.2,12,-8,.82,.52,1.1,white,true,A(-.6,0,0))
                if k==2 then
                    local l=Instance.new("PointLight")
                    l.Color=Color3.fromHex(x<0 and "54D5FF" or "FF5669")
                    l.Range=22
                    l.Brightness=2.7
                    l.Parent=p
                end
            end
        end
        block("Truss",0,13,-9,32,.6,1,steel)
        block("Strip",0,12.6,-8.5,31,.14,.2,tint,true)
        block("PanelEdge",0,8,-11.3,19.5,5.5,.5,tint,true)
        sign(block("Bill",0,8,-11,19.1,5.1,.6,ink),"BARBREAK",white)
        sign(block("Ticker",0,4.38,-10.6,18.5,1.4,.4,ink),"0"..i.."   /   "..v.name:upper(),tint)
        for x=-16,16 do
            block("EQ",x*.52,1,-10,.36,1+rng:NextNumber()*4,.1,tint,true)
        end
        if i==1 then
            block("Brick",0,9,-21,76,25,2,"3D2434").Material=Enum.Material.Brick
            for n=-3,3 do block("Tube",n*8,8,-19.6,.24,25,.32,tint,true,nil) end
            for n=-2,2 do block("Pipe",0,16+n,-18,.66,.66,70,steel,false,A(0,math.pi/2,0)) end
        elseif i==2 then
            for n=-9,9 do
                local h=rng:NextInteger(10,45)
                block("Tower",n*8,h/2,-52,7,h,8,"242844")
                for y=3,h,4 do block("Window",n*8,y,-47.8,5,.4,.2,n%2==0 and tint or "9872FF",true) end
            end
            disk("Moon",16,21,-40,10,.5,white,true)
        elseif i==3 then
            for n=1,7 do
                block("Bleacher",0,n*2,-15-n*2,80,2,2,steel)
                block("Ribbon",0,n*2+.7,-13.9-n*2,80,.25,.1,tint,true)
            end
        else
            for x=-6,6 do
                block("Paper",x*4,8,-18,3.95,18,.5,"9F5860")
                block("Beam",x*4+2,8,-17.5,.4,20,1,"4F2632")
            end
            for y=1,18,3 do block("Wood",0,y,-17,58,.23,.4,"4F2632") end
            for x=-3,3 do block("Lantern",x*6,12,-14,1.6,2.6,1.6,tint,true,nil,Enum.PartType.Ball) end
        end
        for n=1,(i==4 and 4 or i==3 and 60 or 26) do
            local row=math.floor((n-1)/16)
            local x=((n-1)%16-7.5)*2.3
            if i==4 then x=(n-2.5)*5 end
            local y=1.8+row*1.6+rng:NextNumber()*.6
            local z=-7-row*2
            block("Fan",x,y-1,z,1.56,2,1,ink)
            block("Head",x,y+.47,z,1.22,1.14,1,steel)
            block("Wand",x+.8,y+.6,z+.35,.12,1.6,.15,n%2==0 and tint or white,true,A(0,0,rng:NextNumber(-.65,.65)))
        end
    end
    hub.Parent=workspace
end
return Hub
