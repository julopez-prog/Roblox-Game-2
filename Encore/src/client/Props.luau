-- Procedural stage props, using the show's preallocated geometry pool.
local P={}
local C,A=CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local sky,gold,ink,red,white,green="54CBFF","FFCA38","1C152D","FF465C","FFF1D3","65DA70"
local ball=Enum.PartType.Ball
function P.pulse(fx,from,to,u,accent)
    local t=math.clamp(u*2.1,0,1)
    if t>=1 then return end
    local m=from:Lerp(to,t)*C(0,3.3+sin(t*pi)*.9,1)
    for j=1,8 do
        local angle=j*pi/4+u*accent*3
        local radius=.4+sin(t*pi)*.86
        fx:draw(m*A(angle,0,0)*C(0,radius,0),1.08,.11,.16,j%2==0 and "FFD340" or "59E4FF",nil,t*.6)
    end
end
function P.draw(fx,k,o,side,u)
    local base=o*C(side==1 and -2.35 or 2.35,4.6+sin(u*pi)*1.36,.6)*A(.09,.48*sin(u*6),.14*cos(u*7))
    local f=math.clamp(math.min(6*u,6*(1-u)),.05,1)
    local function b(x,y,w,h,c,rot,depth,z,shape)
        fx:draw(base*C(x*f,y*f,(z or 0)*f)*A(0,0,rot or 0),w*f,h*f,(depth or .28)*f,c,shape)
    end
    local function orb(x,y,size,c,z) b(x,y,size,size,c,0,size,z,ball) end
    local function rays(n,r,col)
        for j=1,n do
            local a=2*pi*j/n+u*3
            b(cos(a)*r,sin(a)*r,.41,.1,col,a)
        end
    end
    if k=="tower" or k=="peak" then
        for j=-1,1,2 do b(j*.43,-.08,.3,2.6,gold,j*.36) end
        b(0,-.55,1.69,.21,white) b(0,.24,1.04,.25,white) b(0,1.12,.34,.55,sky)
    elseif k=="apple" or k=="lemon" or k=="brain" then
        local col=k=="apple" and red or k=="lemon" and gold or "E877A8"
        for j=-1,1,2 do orb(j*.33,0,1.42,col) end
        b(0,.74,.18,.63,ink,.2) b(.27,.9,.58,.28,green,.39)
    elseif k=="plane" or k=="wing" or k=="kite" or k=="fin" then
        b(0,0,.65,1.55,k=="fin" and sky or white,.06,.47)
        for j=-1,1,2 do b(j*.65,.06,1.47,.36,sky,j*(.46+.28*sin(u*9))) end
        b(0,-.59,1.03,.2,gold,.04)
    elseif k=="game" or k=="bot" or k=="headset" then
        b(0,0,2.17,1.23,ink,0,.6)
        for j=-1,1,2 do b(j*1,-.25,.45,1.36,sky,j*.22,.68) end
        b(-.52,0,.62,.21,white,0,.15,.36) b(-.52,0,.2,.65,white,0,.15,.36)
        orb(.35,-.16,.26,red,.36) orb(.66,.14,.25,gold,.36)
    elseif k=="snow" or k=="star" or k=="atom" or k=="web" then
        for j=1,4 do b(0,0,2.52,.16,k=="star" and gold or sky,j*pi/4+u*2) end
        orb(0,0,.72,white)
    elseif k=="paw" then
        orb(0,-.4,1.3,gold)
        for j=-1,1 do orb(j*.66,.55-math.abs(j)*.24,.57,white) end
    elseif k=="heart" or k=="slice" or k=="crown" then
        for j=-1,1,2 do b(j*.44,.21,.94,1.65,k=="heart" and red or gold,-j*.7) end
        if k=="crown" then b(0,-.6,2.19,.57,gold) b(0,.25,.58,1.42,gold) else orb(0,0,.42,white,.23) end
    elseif k=="clock" or k=="coin" or k=="disc" or k=="spin" or k=="ball" then
        local color=k=="ball" and "FF7322" or k=="disc" and ink or gold
        orb(0,0,1.9,color)
        b(0,0,1.52,.14,white,u*8,.14,1)
        b(0,0,.13,1.62,sky,u*8,.14,1)
    elseif k=="mic" or k=="paint" or k=="cursor" then
        b(0,0,.42,2,ink,-.53) orb(.51,.84,.93,sky) b(.33,.52,.64,.16,gold,-.53,.5,.27)
    elseif k=="fire" or k=="bolt" then
        for j=-1,1 do b(j*.23,j*.64,.43,1.26,gold,j==0 and 1.1 or -.6) end
    elseif k=="rain" or k=="cloud" or k=="tree" or k=="wave" or k=="wifi" or k=="spring" then
        if k=="tree" then b(0,-.5,.36,1.56,"904D27") end
        for j=-2,2 do
            local y=sin(j+u*10)*.36
            if k=="wifi" or k=="wave" or k=="spring" then b(j*.45,0,.24,1.4+y*2,sky)
            else
                orb(j*.38,.48+y*.35,1,k=="tree" and green or white)
                if k=="rain" then b(j*.36,-.65+y,.14,.62,sky,-.16) end
            end
        end
    elseif k=="sun" or k=="planet" or k=="moon" then
        orb(0,0,1.76,k=="moon" and white or gold)
        if k=="planet" then b(0,0,2.8,.2,sky,.32,1,1) else rays(8,1.22,white) end
    elseif k=="shoe" or k=="train" or k=="boardwalk" then
        b(0,0,2.55,.57,sky) b(-.66,.47,.88,.65,white)
        for j=-1,1,2 do orb(j*.78,-.42,.54,ink) end
    elseif k=="book" or k=="keys" or k=="code" or k=="brick" then
        b(0,0,2.26,1.37,ink)
        for j=-2,2 do b(j*.42,0,.33,1.14,j%2==0 and white or sky,0,.15,.24) end
    elseif k=="dice" or k=="bag" or k=="tag" or k=="glass" then
        b(0,0,1.74,1.74,red,.14,1.15)
        for j=-1,1 do orb(j*.49,j*.49,.27,white,.6) end
    else
        b(0,0,2.5,1.55,ink,0,.47)
        b(0,0,2.29,1.32,red,0,.13,.28)
        for j=-1,1,2 do b(0,j*.24,.82,.19,white,-j*.54,.1,.43) end
    end
end
return P
