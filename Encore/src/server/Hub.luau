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
    light.ClockTime=19.6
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
    part(hub,"Floor",V(360,2,360),C(0,-1,0),"4A465F").Material=Enum.Material.Concrete
    local spawn=Instance.new("SpawnLocation")
    spawn.Anchored=true
    spawn.Neutral=true
    spawn.Duration=0
    spawn.Size=V(6,.2,6)
    spawn.CFrame=C(0,.31,15)
    spawn.Transparency=1
    spawn.Color=Color3.fromHex(steel)
    spawn.Parent=hub
    -- Concentric curb, road, record plaza and a four-sided wayfinding marquee.
    local pi=math.pi
    local function ring(n,d,y,h,c,glow)
        return part(hub,n,V(h,d,d),C(0,y,0)*A(0,0,pi/2),c,glow,Enum.PartType.Cylinder)
    end
    ring("Floor",108,.04,.1,"726E84").Material=Enum.Material.Concrete
    ring("Floor",85,.1,.1,"28293D").Material=Enum.Material.Asphalt
    ring("Floor",58,.18,.15,"9C93A0")
    ring("Floor",56,.22,.14,"45435B").Material=Enum.Material.Pavement
    ring("Deck",34,.3,.05,"27263D")
    ring("Groove",20,.36,.11,"161321")
    ring("Floor",15,.54,.68,"36304D")
    ring("Light",14.4,.9,.12,"FFBF28",true)
    ring("Floor",13,1.19,.52,"100F21")
    ring("Light",11,1.54,.21,"4FE4FF",true)
    ring("Floor",8,3.85,4.65,"292338")
    for j=1,6 do ring("Grooves",8.31,1.7+j*.72,.08,steel) end
    ring("Light",9,6.35,.32,"FF458D",true)
    ring("Crown",10,6.66,.4,ink)
    -- The tilted microphone is a landmark from all four directions.
    local axis=C(0,10.05,0)*A(0,0,-.50)
    for _,v in ipairs({{0,7.9,2.35,ink},{1.1,.32,2.5,"58E4FF"},{2.84,.5,2.45,"FFCE2C"},{-2.2,.34,2.43,"FE4365"}}) do
        part(hub,"Mic",V(v[2],v[3],v[3]),axis*C(0,v[1],0)*A(0,0,pi/2),v[4],v[1]~=0,Enum.PartType.Cylinder)
    end
    part(hub,"Capsule",V(5.2,5.9,5.2),axis*C(0,5.23,0),"D9B65D",false,Enum.PartType.Ball).Material=Enum.Material.DiamondPlate
    for _,y in ipairs({4.85,5.41}) do part(hub,"Band",V(.26,5.34,5.34),axis*C(0,y,0)*A(0,0,pi/2),ink,false,Enum.PartType.Cylinder) end
    for j=0,71 do
        local a=A(0,j*pi/36,0)
        if j%2==0 then part(hub,"Dash",V(2.7,.04,.23),a*C(0,.17,36),"FCDA87") end
        local col=R.venues[math.floor(j/18)+1].color
        part(hub,"Light",V(1.25,.08,.27),a*C(0,.32,16.4),col,j%2==0)
        if j%3~=0 then part(hub,"Kerb",V(2.48,.16,.63),a*C(0,.26,28.6),j%2==0 and "D8C7AF" or steel) end
    end
    local function streetlamp(cf)
        part(hub,"Lamp",V(.41,11,.41),cf*C(0,5.5,0),ink)
        part(hub,"Foot",V(.9,1.75,.9),cf*C(0,.875,0),steel)
        part(hub,"Arm",V(.29,.3,3.69),cf*C(0,11,-1.62),steel)
        local bulb=part(hub,"Lamp",V(1.11,.36,2.42),cf*C(0,10.81,-3.1),"FFDA92",true)
        local p=Instance.new("PointLight")
        p.Color=Color3.fromHex("FFD990") p.Range=19 p.Brightness=1.72 p.Shadows=false p.Parent=bulb
    end
    for j=0,7 do
        local a=A(0,j*pi/4,0)
        if j%2==1 then
            local angle=((j-1)/2)+1
            local col=R.venues[angle].color
            local booth=a*C(0,0,53)
            part(hub,"Floor",V(20,3,15),booth*C(0,1.5,0),"443954").Material=Enum.Material.Brick
            part(hub,"Planter",V(20.6,.31,15.3),booth*C(0,3.04,0),"434557")
            part(hub,"Trim",V(20.45,.18,.26),booth*C(0,2.98,-7.61),col,true)
            -- Corner shops frame the paths between arenas.
            local function shop(x,y,z,w,h,d,c,lit)
                return part(hub,"Storefront",V(w,h,d),a*C(x,y,z)*A(0,pi,0),c,lit)
            end
            local shops={"TAPE EXCHANGE","MIDNIGHT BITES","VINYL VAULT","CITY ARCADE"}
            local icon=shops[angle]
            for x=-1,1 do
                local left=x*16.1
                local top=({18,25,21})[x+2]+j*.45
                local wall=shop(left,top/2,74,16,top,13,x==0 and "473857" or "3D354E")
                wall.Material=Enum.Material.Brick
                wall.CanCollide=true wall.CanQuery=true
                shop(left,top,74,16.2,.49,13.64,steel)
                shop(left,top-.46,67.25,16,.12,.24,col,true)
                shop(left,4.15,67.32,14,7.7,.44,ink)
                for u=-2,2 do
                    local row=left+2.68*u
                    shop(row,4.16,67.01,2.48,6.78,.12,u==0 and "443160" or "3D7182")
                    shop(row,5.76,66.83,2.4,.09,.16,white,true)
                    shop(row,1.4,66.81,2.57,.88,.22,ink)
                    for height=13,top-2,5.7 do
                        shop(row,height,67.3,1.94,3.45,.44,ink)
                        shop(row,height,66.97,1.64,3.18,.26,rng:NextInteger(0,2)>0 and "927A74" or "302C41")
                        shop(row,height+.84,66.79,1.65,.11,.18,col,rng:NextInteger(0,4)==1)
                    end
                end
                for r=-4,4 do
                    shop(left+r*1.7,8.46,65.9,1.73,.43,3.6,r%2==0 and col or ink)
                    shop(left+r*1.7,8,64.22,1.73,.76,.31,r%2==0 and col or ink)
                end
                if x==0 then
                    shop(left,10.5,66.86,22.6,3.58,.68,col,true)
                    sign(shop(left,10.5,66.44,22.22,3.22,.43,ink),icon,col)
                else
                    sign(shop(left,10.3,66.94,8.9,2.1,.77,ink),x<0 and "24  /  7" or "OPEN",white)
                    streetlamp(a*C(left,0,58))
                    for n=0,2 do
                        local px=left+2.7*(n-1)
                        shop(px,.6,56,2.16,1.19,1.3,steel)
                        shop(px,1.27,56,2.24,.22,1.41,col)
                    end
                end
            end
            for x=-1,1 do
                local trunk=booth*C(x*6.2,3,0)
                part(hub,"Tree",V(1.35,9,1.35),trunk*C(0,4.5,0),"51323E").Material=Enum.Material.Wood
                for m=1,4 do
                    local leaf=part(hub,"Canopy",V(5.6,5.63,5.65),trunk*C(0,8+(m%2)*2,0)*A(.16,1.57*m,.38)*C(1.52,0,0),m%2==0 and "276758" or "318572")
                    leaf.Material=Enum.Material.Grass
                end
            end
            for x=-1,1,2 do
                local bench=a*C(x*11,0,25)
                part(hub,"Floor",V(7,1.2,2),bench*C(0,.9,0),steel)
                part(hub,"Seat",V(7,.2,2),bench*C(0,1.56,0),"D49155")
                part(hub,"Back",V(7,1.6,.42),bench*C(0,2.18,.93),"A46747")
            end
            streetlamp(a*C(0,0,26))
        else
            for k=-3,3 do part(hub,"Crosswalk",V(.87,.044,12.5),a*C(k*1.54,.18,35.5),"ECE3DA") end
            for x=-1,1,2 do streetlamp(a*C(x*11,0,43)) end
            local title=part(hub,"Welcome",V(8.2,2.92,.36),a*C(0,4.02,4.19),ink)
            sign(title,"BARBREAK","FFE336")
            for x=-4,4 do
                local h=1.1+math.cos(x*3+j)*.64
                part(hub,"VU",V(.43,h,.27),a*C(x*.76,2.25,4.31),x%2==0 and "FF557E" or "63E5FF",true)
            end
        end
    end
    -- A continuous skyline with four pedestrian streets.
    for j=0,39 do
        local a=A(0,j*pi/20,0)
        local h=18+rng:NextInteger(2,40)
        local z=j%10==0 and 135 or 112
        local tint=({"FF6487","FFD7A1","64C7EA","C68CFF"})[j%4+1]
        part(hub,"Floor",V(17.1,h,18),a*C(0,h/2,z),"211F39")
        part(hub,"Eave",V(17.2,.32,18.35),a*C(0,h,z),tint,true)
        for y=6,h-2,5 do
            part(hub,"Window",V(j%3==1 and 12 or 7.6,1.53,.18),a*C(0,y,z-9.13),tint,y%3==1)
        end
    end
    for i,v in ipairs(R.venues) do
        local folder=Instance.new("Model")
        folder.Name="S"..i
        folder.Parent=hub
        local base=R.frame(i)
        local tint=v.color
        local function block(n,x,y,z,w,h,d,col,lit,rot,shape)
            return part(folder,n,V(w,h,d),base*C(x,y,z)*(rot or C()),col,lit,shape)
        end
        local function disk(n,x,y,z,r,h,col,lit,flat)
            return block(n,x,y,z,h,r,r,col,lit,flat and A(0,0,math.pi/2) or A(0,math.pi/2,0),Enum.PartType.Cylinder)
        end
        -- Street-facing open stage. Its rear wall doubles as a low city retaining wall.
        block("Backdrop",0,2,-15.8,48,4,1.3,steel).Material=Enum.Material.Brick
        block("Coping",0,4.1,-15.8,48,.32,1.46,tint,true)
        sign(block("Gate",0,14.78,-9,26,2.75,.68,ink),"0"..i.."    /    "..v.name:upper(),tint)
        for side=-1,1,2 do
            local curb=block("Wall",side*27,2.39,-4,1.45,4.8,24,"554258",false,A(0,-side*.35,0))
            curb.Material=Enum.Material.Brick
            block("Coping",side*27,4.9,-4,1.7,.21,24.3,steel,false,A(0,-side*.35,0))
            for k=0,6 do block("Step",side*(11.7+k),.54-.06*k,1,1,.48,7,"835533").Material=Enum.Material.WoodPlanks end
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
        -- Raised booth and a resident DJ. The center channel stays clear of the fighters.
        local deck=({ "4A2337","143A56","283048","562438" })[i]
        block("Riser",0,.75,-6,8,1.1,3,deck)
        block("Booth",0,1.69,-5.25,7,2.21,1.64,ink)
        block("Console",0,2.85,-5.25,7.5,.22,1.8,steel)
        block("Lip",0,2.73,-4.3,7.5,.11,.1,tint,true)
        sign(block("DJ",0,1.8,-4.39,3.82,1.23,.15,deck),"ON AIR",white)
        for side=-1,1,2 do
            local x=side*2.36
            disk("Vinyl",x,3,-5.3,1.58,.1,ink,false,true)
            disk("Label",x,3.08,-5.3,.58,.08,tint,true,true)
            block("Tonearm",x+side*.61,3.16,-5.32,.08,.08,.88,white,false,A(0,side*.36,0))
            for j=1,4 do
                block("Meter",side*(2+.33*j),1.61,-4.37,.18,.58+j*.17,.12,j==3 and white or tint,true)
                block("Slider",side*j*.24,3,-5.21,.15,.18,.9,ink)
                block("Level",side*j*.24,3.12,-5-.23*(j%3),.18,.12,.12,tint,true)
            end
            block("Headphones",side*.87,4.59,-6.56,.36,.82,.7,ink)
            block("Cans",side*1.08,4.59,-6.56,.12,.51,.44,tint,true)
            block("Sleeve",side*.96,3.34,-6.01,.68,.7,1.22,deck,false,A(.44,0,0))
            block("Glove",side*1.13,3.22,-5.45,.45,.45,.42,white)
        end
        block("Jacket",0,3.17,-6.55,1.68,1.83,1,deck)
        block("Head",0,4.55,-6.56,1.58,1.5,1.42,"AA6343")
        block("Visor",0,4.64,-5.81,1.63,.4,.12,ink)
        block("Flare",0,4.67,-5.73,1.31,.1,.05,tint,true)
        block("Hat",0,5.31,-6.56,1.86,.55,1.72,ink)
        block("Rim",0,5.09,-5.89,1.99,.13,1.1,tint,false,A(0,0,.08))
        for side=-1,1,2 do
            -- Audience rails and stage access stairs.
            for k=0,5 do
                block("Post",side*13,1.5,3+k*3,.23,2.8,.23,steel)
                block("Foot",side*13,.36,3+k*3,.83,.2,.8,ink)
            end
            for _,y in ipairs({1.05,2.67}) do
                block("Rail",side*13,y,10.5,.25,.21,15,steel)
            end
            block("Guide",side*13,2.81,10.5,.19,.05,15,tint,true)
            for k=1,3 do
                block("Step",side*7,.12*k,16-k*.95,4,.24*k,.92,steel)
                block("Trim",side*7,.24*k,16.44-k*.95,4,.08,.07,tint,true)
            end
            local x=side*21
            local col=side==1 and "67E1FD" or "FF6559"
            block("Cart",x,1.51,7,6,2.7,3,deck)
            block("Counter",x,2.95,7,6.5,.3,3.3,steel)
            for j=-1,1,2 do
                block("Pole",x+j*2.88,4.68,7,.18,4,.2,ink)
                disk("Wheel",x+2*j,.74,8.53,1.4,.25,ink)
                disk("Axle",x+2*j,.74,8.7,.7,.16,white)
            end
            for j=-3,3 do
                block("Canopy",x+j*.96,6.1,7,.97,.37,4,j%2==0 and col or white,false,A(.14,0,0))
                local a=x+j*.72
                block("Prop",a,3.48,7,.8,.76,.79,side==1 and white or "F22C36",false,nil,Enum.PartType.Ball)
                if side<0 then block("Stem",a,3.92,7,.23,.32,.14,"71D844") end
            end
            sign(block("Stall",x,1.81,8.56,5.68,1.44,.2,ink),side==1 and "SNOWBALLS" or "TOMATOES",col)
            -- Live placards, updated by the authoritative phase transition.
            block("ScoreOutline",side*20,8,-8.4,7,5,.48,tint,true)
            sign(block(side==1 and "RedScore" or "BlueScore",side*20,8,-8,6.72,4.72,.42,ink),"STAGE 0"..i,side==1 and "FF6371" or "65EAFF")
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
            sign(block("SkySign",-18,16,-33,16,4,1,ink,false,A(0,.22,.12)),"NIGHT SHIFT","FF58AC")
            for j=-4,4 do
                block("SkyRail",j*7,2,-23,.19,4,.19,"57CDDE")
                block("Skylight",j*7,2,-23.1,6.9,3.9,.12,"6BAFD7").Transparency=.68
            end
        elseif i==3 then
            for j=1,25 do
                local a=(j-13)*.148
                block("Crown",math.sin(a)*27,18,-math.cos(a)*27,3.89,1.4,.43,j%3==0 and white or tint,true,A(0,-a,0))
                if j%3==0 then block("Cable",math.sin(a)*27,12,-math.cos(a)*27,.15,12,.15,steel) end
            end
            for n=1,7 do
                block("Bleacher",0,n*2,-15-n*2,80,2,2,steel)
                block("Ribbon",0,n*2+.7,-13.9-n*2,80,.25,.1,tint,true)
            end
        else
            for j=-1,1,2 do
                block("Pillar",12*j,8,-15,1.28,17,1.28,"AC3042")
                block("Base",12*j,1,-15,1.7,2,1.7,ink)
                block("Cap",12*j,16,-15,2,1,2,ink)
            end
            block("Lintel",0,15.25,-15,30,.87,1.7,"B83D43")
            block("Roof",0,16.6,-15,34,.74,2.2,ink)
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
            if math.abs(x)<4.5 then x+=math.sign(x)*18 end
            block("Fan",x,y-1,z,1.56,2,1,ink)
            block("Head",x,y+.47,z,1.22,1.14,1,steel)
            block("Wand",x+.8,y+.6,z+.35,.12,1.6,.15,n%2==0 and tint or white,true,A(0,0,rng:NextNumber(-.65,.65)))
        end
    end
    hub.Parent=workspace
end
return Hub
