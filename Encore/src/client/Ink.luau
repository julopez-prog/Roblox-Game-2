-- Small, asset-free comic UI kit. All geometry uses a shared logical canvas.
local I={}
local K,Y,W="0B0912","FFE218","FFF9E9"
local rgb=Color3.fromHex
local Tween=game:GetService("TweenService")
local function make(class,p,props)
    local v=Instance.new(class)
    for k,val in pairs(props) do v[k]=val end
    v.Parent=p
    return v
end
I.make=make
function I.box(p,x,y,w,h,c,r,angle)
    local v=make("Frame",p,{BackgroundColor3=rgb(c or K),BorderSizePixel=0,BackgroundTransparency=c and 0 or 1,
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Rotation=angle or 0})
    if r then make("UICorner",v,{CornerRadius=UDim.new(0,r)}) end
    return v
end
local box=I.box
function I.edge(v,w,c)
    return make("UIStroke",v,{Color=rgb(c or K),Thickness=w,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
function I.gradient(v,a,b,angle)
    v.BackgroundColor3=Color3.new(1,1,1)
    return make("UIGradient",v,{Color=ColorSequence.new(rgb(a),rgb(b)),Rotation=angle or 90})
end
function I.label(p,s,x,y,w,h,sz,c,align)
    return make("TextLabel",p,{Text=s,Font=Enum.Font.FredokaOne,TextSize=sz,TextColor3=rgb(c or W),BackgroundTransparency=1,
        TextXAlignment=align or Enum.TextXAlignment.Center,TextWrapped=true,Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y)})
end
local label=I.label
function I.display(p,s,x,y,w,h,sz,c,rot,stroke)
    local v=label(p,s,x,y,w,h,sz,c)
    v.Font=Enum.Font.Bangers
    v.Rotation=rot or 0
    if stroke then make("UIStroke",v,{Thickness=stroke,Color=rgb(K)}) end
    return v
end
function I.dots(p,x,y,n,m,step,col,alpha)
    for row=1,m do
        for j=1,n do
            local d=math.max(2,(n-j+1)/n*step*.66)
            local v=box(p,x+(j-1)*step+(row%2)*step*.5,y+(row-1)*step,d,d,col,8)
            v.BackgroundTransparency=alpha or .76
        end
    end
end
function I.touch(p,name,x,y,w,h,click,bg,r)
    local b=make("TextButton",p,{Text="",Name=name,BorderSizePixel=0,AutoButtonColor=false,
        BackgroundColor3=rgb(bg or K),Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y)})
    make("UICorner",b,{CornerRadius=UDim.new(0,r or 8)})
    local scale=make("UIScale",b,{})
    b.AnchorPoint=Vector2.new(.5,.5)
    b.Position=UDim2.fromOffset(x+w/2,y+h/2)
    local function change(s)
        Tween:Create(scale,TweenInfo.new(.105,Enum.EasingStyle.Quad),{Scale=s}):Play()
    end
    b.MouseEnter:Connect(function() change(1.035) end)
    b.MouseLeave:Connect(function() change(1) end)
    b.MouseButton1Down:Connect(function() change(.96) end)
    b.MouseButton1Up:Connect(function() change(1) end)
    b.Activated:Connect(function() change(1) click() end)
    return b
end
function I.button(p,name,x,y,w,h,click,bg,fg,size)
    bg=bg or "302C42"
    box(p,x+1,y+3,w,h,K,7)
    local b=I.touch(p,name,x,y,w,h,click,bg,7)
    I.edge(b,2,K)
    if bg==Y then I.gradient(b,"FFF84A","FFAC09",78)
    elseif bg=="36E4FF" then I.gradient(b,"59F5FE","189CEB",85)
    elseif bg=="302C42" then I.gradient(b,"423956","252337",80) end
    box(b,6,2,w-12,2,W,2).BackgroundTransparency=.68
    local t=label(b,name,5,1,w-10,h-2,size or 17,fg or W)
    t.Name="Caption"
    return b
end
function I.icon(p,shape,x,y,c)
    local f=box(p,x,y,44,44)
    local function bar(a,b,w,h,r,ang) return box(f,a,b,w,h,c,r,ang) end
    local function ring(a,b,d,s)
        local v=box(f,a,b,d,d,nil,99)
        I.edge(v,s,c)
        return v
    end
    if shape=="cup" then
        for _,a in ipairs({5,25}) do ring(a,10,14,3) end
        bar(11,6,22,21,7) bar(9,5,26,5,2) bar(19,23,6,10) bar(12,32,20,5,2)
        label(f,"★",11,7,22,15,13,Y).Font=Enum.Font.GothamBlack
    elseif shape=="gear" then
        ring(11,11,22,5)
        for j=1,8 do local a=j*math.pi/4 bar(19+15*math.cos(a),18+15*math.sin(a),7,8,1,j*45) end
    elseif shape=="bag" then
        ring(15,5,14,4) bar(7,12,30,25,5)
        box(f,12,21,20,4,Y,2) box(f,19,19,6,9,Y,2)
    elseif shape=="close" then bar(20,4,5,36,2,45) bar(20,4,5,36,2,-45)
    elseif shape=="mic" then
        bar(19,4,18,18,10) bar(13,14,9,25,3,41) bar(6,31,5,8,2,41)
        box(f,14,18,16,2,Y,1,40)
    elseif shape=="map" then
        bar(4,10,11,26,2,-7) bar(17,7,10,26,2,-7) bar(29,11,10,26,2,-7)
        ring(15,4,12,3)
    else label(f,"?",0,-3,44,44,40,c) end
end
function I.orb(p,name,shape,x,y,fn)
    box(p,x+2,y+5,58,58,K,40)
    local b=I.touch(p,name,x,y,58,58,fn,Y,40)
    I.gradient(b,"FFF845","FFB500",66)
    I.edge(b,3)
    I.icon(b,shape,7,7,K)
    I.display(p,name,x-18,y+52,94,25,19,W,-4,2)
    return b
end
-- Original miniature venue illustrations, assembled entirely from flat GUI shapes.
function I.art(p,i,hue)
    local f=box(p,3,3,154,112,K,6)
    f.ClipsDescendants=true
    I.gradient(f,({"84133F","34147B","194F60","911542"})[i],hue,80)
    I.dots(f,5,4,8,5,10,W,.8)
    local function rect(x,y,w,h,c,r,rot) return box(f,x,y,w,h,c or K,r,rot) end
    if i==1 then
        for j=1,14 do
            local h=11+math.abs(math.sin(j*1.1))*42
            rect(3+10*j,97-h,6,h,"FBDE52",2)
        end
        for _,x in ipairs({13,100}) do
            local sp=rect(x,29,41,68,K,4,x==13 and -8 or 8)
            I.edge(sp,2,"FFB86C")
            for _,k in ipairs({{5,14},{30,29}}) do
                local d=k[2]
                local ring=box(sp,(41-d)/2,k[1],d,d,"40213C",19)
                I.edge(ring,2,hue)
                box(ring,d*.31,d*.31,d*.38,d*.38,hue,10)
            end
        end
        rect(56,69,43,25,K,3) rect(59,71,36,4,W)
        for j=1,5 do rect(55+j*7,80,3,10,hue) end
    elseif i==2 then
        rect(78,9,52,52,"FF9BDB",30)
        for j=1,9 do
            local h=24+(j*37)%58
            local tower=rect(j*19-22,108-h,18,h,"1E1542")
            for row=1,math.floor(h/10) do
                for col=0,1 do box(tower,3+col*7,5+(row-1)*9,4,4,(j+row)%3==1 and "FF62C3" or hue) end
            end
        end
        rect(0,84,154,5,"FF57CE") rect(0,91,154,18,K)
    elseif i==3 then
        for j=-2,2 do
            local light=rect(71+j*30,10,10,105,"ECFF9E",4,22*j)
            light.BackgroundTransparency=.36
        end
        for _,x in ipairs({9,114}) do
            rect(x+12,24,6,67)
            local rig=rect(x,12,33,25,K,3)
            for j=1,6 do box(rig,3+(j-1)%3*10,3+math.floor((j-1)/3)*10,7,7,W,5) end
        end
        rect(32,49,90,41,K,6) I.display(f,"VS",45,40,64,52,47,hue,-9,2)
        for j=1,14 do rect(j*12-12,82+(j%3)*4,13,19,K,8) end
    else
        rect(55,8,64,64,"FFE6A7",40)
        for j=0,4 do rect(j*33-11,85,48,48,"93355A",1,45) end
        for _,x in ipairs({37,104}) do
            rect(x,32,11,71) rect(x-4,85,19,17)
            rect(x-14,36,3,15) rect(x-19,46,13,20,"FFDC67",7)
        end
        rect(13,24,128,11) rect(24,38,106,6) rect(68,32,17,22)
        rect(6,21,28,9,K,1,14) rect(120,21,28,9,K,1,-14)
        for j=1,4 do rect(63-7*j,65+j*8,28+14*j,5,K) end
    end
    rect(0,99,154,13,K)
    rect(0,102,154,3,hue)
end
return I
