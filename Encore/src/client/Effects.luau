local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local E={}
local white,gold,black,blue="FFF6D0","FFD340","141529","59E4FF"
local ball=Enum.PartType.Ball
local box=Enum.PartType.Block
function E.new(parent)
    local self=setmetatable({pool={},n=0,forms={},colors={},sizes={}}, {__index=E})
    for i=1,200 do
        local p=Instance.new("Part")
        p.Anchored=true
        p.Name="Ink"..i
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=false
        p.Transparency=1
        p.Parent=parent
        self.pool[i]=p
    end
    return self
end
function E:begin()
    self.before=self.n
    self.n=0
end
function E:draw(cf,x,y,z,c,shape,alpha)
    if self.n>=#self.pool then return end
    self.n+=1
    local p=self.pool[self.n]
    local size=V(math.max(x,.03),math.max(y,.03),math.max(z,.03))
    shape=shape or box
    if self.forms[self.n]~=shape then p.Shape=shape self.forms[self.n]=shape end
    if self.sizes[self.n]~=size then p.Size=size self.sizes[self.n]=size end
    if self.colors[self.n]~=c then
        p.Color=Color3.fromHex(c)
        p.Material=(c==gold or c==blue or c==white or c=="8EE43F") and Enum.Material.Neon or Enum.Material.SmoothPlastic
        self.colors[self.n]=c
    end
    p.Transparency=alpha or 0
    p.CFrame=cf
end
function E:finish()
    for i=self.n+1,self.before do self.pool[i].Transparency=1 end
end
-- Keep the performer readable when a large prop crosses a face. Reject parts
-- behind the face using a sphere first, then test the oriented box in local space.
-- E:draw resets the opacity on every frame, including the first frame after a cut.
local margin=V(.19,.18,.08)
local function crosses(cf,size,eye,delta,length2)
    local center=cf.Position
    local t=math.clamp((center-eye):Dot(delta)/length2,0,1)
    local r=size*.5+margin
    local gap=center-(eye+delta*t)
    if gap:Dot(gap)>r:Dot(r) then return false end
    local a=cf:PointToObjectSpace(eye)
    local d=cf:VectorToObjectSpace(delta)
    if math.abs(d.X)<.00001 or math.abs(d.Y)<.00001 or math.abs(d.Z)<.00001 then
        d=V(math.abs(d.X)<.00001 and .00001 or d.X,math.abs(d.Y)<.00001 and .00001 or d.Y,math.abs(d.Z)<.00001 and .00001 or d.Z)
    end
    local m,n=(-r-a)/d,(r-a)/d
    local lo,hi=m:Min(n),m:Max(n)
    return math.max(0,lo.X,lo.Y,lo.Z)<math.min(1,hi.X,hi.Y,hi.Z)
end
function E:clearFaces(eye,left,right)
    local a,b=left-eye,right-eye
    local al,bl=math.max(.01,a:Dot(a)),math.max(.01,b:Dot(b))
    for i=1,self.n do
        local part=self.pool[i]
        local size=part.Size
        if part.Transparency>.4 or size.Magnitude<.58 then continue end
        local cf=part.CFrame
        if crosses(cf,size,eye,a,al) or crosses(cf,size,eye,b,bl) then
            part.Transparency=.8
        end
    end
end
function E:burst(o,u,color,n)
    for i=1,n do
        local a=i*2.4
        local rad=(1.4+i%5)*u
        self:draw(o*C(cos(a)*rad,4*u*(1-u)*(i%5+1),sin(a)*rad)*A(a,u*9,a*u),
            .15+i%3*.1,.42,.16,i%2==0 and white or color,nil,u)
    end
end
function E:entrance(o,e,t)
    local u=math.clamp(t/1.6,0,1)
    local f=1-u
    if e==1 or e==7 or e==11 then
        local v=math.clamp((t-.96)*2.8,0,1)
        if v>0 and v<1 then
            for j=1,18 do
                self:draw(o*A(0,pi*j/9,0)*C(0,.08,v*5),v*1.8,.12,.25,j%2==0 and white or gold,nil,v)
            end
        end
    end
    if e==6 or e==7 or e==3 then
        self:burst(o,u,e==7 and "FF6732" or "9F88FF",18)
    elseif e==8 then self:draw(o*C(0,.04,-5),3.6,.08,11,"C5254E")
    elseif e==9 then
        local chair=o*C(8*u-3,2+8*sin(pi*u),-3)*A(t*6,t*5,0)
        self:draw(chair,2,.25,2,black)
        self:draw(chair*C(0,1,-1),2,2,.15,gold)
        for j=-1,1,2 do self:draw(chair*C(j*.8,-.8,0),.17,1.6,1.5,black) end
    elseif e==10 then
        for j=1,9 do self:draw(o*C(0,j*1.44,0)*A(0,0,(-1)^j*.48),.29,1.8,.26,blue,nil,u) end
    elseif e==11 then self:draw(o*C(0,6,0),5,16,5,white,ball,.78+.22*u)
    elseif e==12 then self:draw(o*C(0,-.05,0),4,.24,1.2,blue,nil,u)
    elseif e==5 then self:draw(o*C(0,-.12,0),3,.22,2,gold,ball,u)
    else self:burst(o,1-f*f,white,8) end
end
function E:coin(o,u)
    local cf=o*C(0,3+6*sin(u*pi),0)*A(0,0,pi/2+u*pi*10)
    self:draw(cf,.33,3,3,gold,Enum.PartType.Cylinder)
    self:draw(cf,.36,2.5,2.5,black,Enum.PartType.Cylinder)
    self:draw(cf,.39,1.75,1.75,gold,Enum.PartType.Cylinder)
end
function E:venue(o,i,u)
    if i==1 or i==4 then
        for j=1,9 do
            local f=o*A(0,j*2.4,0)
            self:draw(f*C(0,.09,2*u),.13,.045,4*u,i==1 and black or gold,nil,u*.7)
            self:draw(f*C(.46,.1,4*u)*A(0,.62,0),.09,.04,1.8,black,nil,u)
        end
        if i==4 then self:burst(o,u,"A76D39",13) end
    elseif i==2 then self:burst(o,u,blue,22)
    else
        self:draw(o*C(0,-.16,0),6,.46,5,black,nil,u)
        self:burst(o,u,"CEFF4C",26)
    end
end
-- Fixed-cost lounge using the existing part pool. Clock and sky follow
-- the bar clock so joining late cannot restart either animation.
function E:lounge(o,t,progress,sleep,low)
    local cycle=progress*2
    local phase=cycle%1
    local day=phase<.5
    local turn=phase*math.pi*2
    local sky=day and "FFA275" or "46366F"
    self:draw(o*C(0,4,-6),65,28,.3,"291E50")
    self:draw(o*C(0,-.24,2),64,.46,31,"5A3D52")
    self:draw(o*C(0,.03,2),16,.05,9,"B3495D")
    self:draw(o*C(0,6,-5.7),15.5,6.4,.15,sky)
    local orb=o*C(-6*cos(turn),4.8+3*math.abs(sin(turn)),-5.4)
    self:draw(orb,1.72,1.72,.25,day and gold or white,ball)
    if not day then self:draw(orb*C(.44,.27,.24),1.51,1.51,.19,sky,ball) end
    for j=-2,2 do self:draw(o*C(3.89*j,6,-5),.18,6.65,.25,black) end
    for _,y in {2.8,9.2} do self:draw(o*C(0,y,-5),15.7,.19,.25,black) end
    self:draw(o*C(0,2.04,-1.2),12.8,3.81,.92,"A32A5F")
    self:draw(o*C(0,.69,.02),12.8,1.36,2.87,"722452")
    for j=-1,1,2 do
        self:draw(o*C(j*6,.99,.22),1.12,2.41,3.19,"EF4776")
        self:draw(o*C(j*2.73,1.51,.14),5.37,.4,2.8,"FF7696")
        if not low then
            for n=-1,1 do self:draw(o*C(j*2.9+n*1.61,3.12,-.7),.15,.15,.13,"FF7999",ball) end
        end
    end
    local tv=o*C(0,1.37,2.15)
    self:draw(tv,3.8,2.62,.49,black)
    self:draw(tv*C(0,0,.26),3.48,2.32,.05,"33255E")
    local f=1-math.clamp((sleep-.64)*4,0,1)
    self:draw(tv*C(0,0,.31),.1+3.22*f,.1+2.05*f*f,f==0 and .16 or .08,f==0 and white or blue)
    if f>.45 and not low then
        for j=-4,4 do
            self:draw(tv*C(.33*j,0,.38),.17,.18+.97*math.abs(sin(7*t+j)),.06,j%2==0 and "EF4776" or gold)
        end
    end
    local clock=o*C(0,7.31,-4.1)
    self:draw(clock,2.6,2.6,.18,black,ball)
    self:draw(clock*C(0,0,.15),2.26,2.26,.16,white,ball)
    self:draw(clock*A(0,0,-t*7)*C(0,.45,.29),.1,.93,.09,black)
    self:draw(clock*A(0,0,-t*.8)*C(0,.3,.31),.15,.66,.08,"C73451")
end
function E:gag(g,o,t,u,pose,map)
    local h=o*C(0,4.92,0)
    local w=math.min(t*6,1)
    if g=="heavy" then
        pose.heavy=1+1.4*w
        self:venue(o,1,w*.78)
        self:burst(o,u,"8B574C",10)
    elseif g=="smell" then
        pose.tint=Color3.fromHex("9FB753")
        for j=1,12 do
            local a=j*2.4+t*3
            local y=(t*3+j*.6)%6
            self:draw(o*C(1.75*cos(a),y,1.2*sin(a)),1.5+y*.12,2,1.42,j%3==0 and "8D913C" or "8EE43F",ball,.54+y*.07)
            self:draw(h*C(2.1*cos(a*2),sin(a*4),1.4*sin(a*2)),.19,.15,.22,black,ball)
        end
    elseif g=="cry" then
        for j=-1,1,2 do
            for k=0,9 do
                local f=k/9
                self:draw(h*C(j*(.46+f*2),.3+1.5*f-6.5*f*f,1.1+f),.41,.6+f*.5,.45,k%3==0 and white or blue,ball,.19)
            end
        end
        self:draw(o*C(0,.3,0),8*w,.61,5*w,blue,ball,.31)
    elseif g=="fudge" then
        local chocolate=o*C(0,6.85+7*(1-w)^2,0)*A(0,t*2,-.18)
        self:draw(chocolate,3.3,.68,2.3,"522936")
        for j=-1,1 do
            for k=-1,1,2 do
                local piece=chocolate*C(1.09*j,.46,k*.56)
                self:draw(piece,1,.31,1.03,"964332")
                self:draw(piece*C(0,.17,0),.8,.05,.87,"BB6552")
            end
        end
        self:burst(h,u,"BB6552",12)
    elseif g=="food" or g=="style" then
        local colors=map and map.paletteOverride or {"#FEA334","#53277D","#FFF2BF"}
        local prop=h*C(2.55,.3+sin(t*6),1)*A(.1,t*2,.24)
        local key=map and map.meshVariantId or "tilted_carton"
        if key=="split_sole" then
            self:draw(prop,3,.6,1.3,colors[1])
            self:draw(prop*C(-.9,.5,0),1.1,.6,1.3,colors[2])
        elseif key=="lunar_flask" then
            self:draw(prop*A(0,0,pi/2),2.5,1.4,1.4,colors[1],Enum.PartType.Cylinder)
            self:draw(prop*C(.4,1,0),.2,2,.2,colors[2])
        elseif key=="hex_screen" then
            self:draw(prop,1.6,2.7,.32,colors[1])
            self:draw(prop*C(0,0,.18),1.3,2.2,.1,colors[2])
        else
            self:draw(prop,2.18,2.62,1.2,colors[1])
            self:draw(prop*C(0,0,.66)*A(0,0,.78),1,1,.18,colors[2])
            for j=1,6 do self:draw(prop*C(j*.3-1,1.3+sin(j)*.2,0),.19,1,.2,colors[3]) end
        end
    elseif g=="room" then
        local day=u<.32 or u>.81
        self:draw(o*C(0,4,-5),60,24,.35,"3E3056")
        self:draw(o*C(0,-.23,2),60,.45,24,"513B46")
        self:draw(o*C(0,.04,1.5),10,.06,6,"B85566")
        self:draw(o*C(0,6,-4.64),13,6,.21,day and "EE9B77" or "343064")
        self:draw(o*C(5*cos(u*6.28),6.5+sin(u*12.56)*1.45,-4.3),1.8,1.8,.64,day and gold or white,ball)
        if not day then
            self:draw(o*C(5*cos(u*6.28)+.4,6.84+sin(u*12.56)*1.45,-4.06),1.6,1.6,.68,"343064",ball)
        end
        for n=-2,2 do self:draw(o*C(n*3.23,6,-3.7),.19,6.2,.14,black) end
        for _,y in ipairs({3,6,9}) do self:draw(o*C(0,y,-3.72),13,.16,.16,black) end
        self:draw(o*C(0,2,-1.5),7,3,1.2,"88466B")
        for j=-1,1,2 do self:draw(o*C(j*3.27,1.38,0),.88,2.75,3,"984871") end
        self:draw(o*C(0,.85,0),7,1.6,2.9,"9D477A")
        local tv=o*C(3.6,3,1)*A(0,-.6,0)
        self:draw(tv,3.1,2.5,.4,black)
        self:draw(tv*C(0,0,.22),2.84,2.22,.08,sin(t*9)>0 and "47ACCD" or "8851AC")
        for n=-1,1 do self:draw(tv*C(0,.57*n,.29),2.5,.08,.07,blue,nil,.64) end
        pose.tint=Color3.fromHex(sin(t*9)>0 and "8DAED2" or "C291AF")
        for n=1,math.floor(u*11) do self:draw(o*C(-3.3+n*.63,1.7,1.4)*A(0,n,n),.4,.41,.44,gold) end
        local clock=o*C(-3.4,5.4,-.6)
        self:draw(clock,2,2,.2,white,ball)
        self:draw(clock*A(0,0,t*14)*C(0,.42,.13),.11,.85,.1,black)
    elseif g=="lag" or g=="pixel" then
        for i=1,3 do self:draw(h*C(i*.44-1,1.5+i*.21,1),.33,i*.42,.2,blue) end
        for i=1,12 do self:draw(h*C(sin(i*12)*1.4,cos(i*t*6)*2,1.3),1,.22,.15,i%2==0 and blue or "FF3774",nil,.46) end
    elseif g=="cooked" then
        pose.tint=Color3.fromHex("342932")
        for j=1,8 do self:draw(h*C(sin(j+t*6)*.55,1+j*.42,0),1.2,1.3,1,"765E69",ball,.28+j*.08) end
    elseif g=="board" or g=="chess" then
        for x=-2,2 do for z=-2,2 do self:draw(o*C(x*1.5,.07,z*1.5),1.48,.08,1.48,(x+z)%2==0 and black or white) end end
        local king=o*C(1.74,8*(1-w*w),1)
        self:draw(king*C(0,.6,0),3.2,1,3.2,gold,ball)
        self:draw(king*C(0,2.3,0),1.72,3.5,1.72,black)
        self:draw(king*C(0,4.4,0),2.6,1.6,2.6,gold,ball)
        self:draw(king*C(0,5.65,0),.43,1.64,.43,black)
        self:draw(king*C(0,5.85,0),1.23,.43,.43,black)
    elseif g=="ghost" then
        local stone=o*C(0,2.1+10*(1-w*w),1.5)
        self:draw(stone,3.4,4,1.1,"7E7793")
        self:draw(stone*C(0,2,0),3.4,2.6,1.1,"7E7793",ball)
        for j=-1,1,2 do self:draw(stone*C(.69*j,.98,.6),.42,.62,.2,black,ball) end
        self:draw(stone*C(0,.03,.59),1.22,.31,.2,black)
        self:burst(o,u,"8A7F76",12)
    elseif g=="broke" then
        for j=1,8 do self:draw(h*C(sin(j*2)*2,2-t*3,j%2)*A(t*8,j,j),.12,.82,.82,gold,Enum.PartType.Cylinder) end
    else self:burst(h,u,gold,16) end
end
return E
