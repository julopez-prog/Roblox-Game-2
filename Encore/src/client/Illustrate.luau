-- Small 3D illustrations, drawn from solids in the same stage space as the rappers.
local M={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local pi,sin,cos=math.pi,math.sin,math.cos
local function cap(t) return math.clamp(t,0,1) end
local K,W,Y,B,G,R,P,O,L="1C142B","FFF3CD","FFC226","38C6FF","84E342","FF3D4C","A668FF","FF782B","835141"
local ball=Enum.PartType.Ball
local function model(k,b,o,t,u,shade)
    local function face(x,y,z)
        for i=-1,1,2 do b(x+i*.27,y,.14,.21,K,0,z) end
        b(x,y-.23,.29,.08,K,0,z)
    end
    local function panel(col)
        b(0,0,2.45,1.88,K,0,0,.48)
        b(0,0,2.16,1.56,col,0,.26)
    end
    local function rays(n,c)
        for j=1,n do local a=2*pi*j/n+t b(1.2*cos(a),1.2*sin(a),.5,.16,c,a) end
    end
    if k=="bin" then
        b(0,-.25,1.98,1.95,"108871",0,0,1.5)
        for i=-1,1 do b(i*.57,-.23,.22,1.5,"32D69F",0,.8) end
        for i=-1,1,2 do o(i*.68,-1.28,.51,K,.28) end
        local lift=sin(pi*cap(u*1.45))
        b(-lift*.37,.85+lift*.87,2.28,.27,K,.53*lift,.2,1.9)
        b(-lift*.51,1.06+lift*.9,.84,.18,G,.53*lift,.16,.8)
        local y=1.67-1.54*sin(pi*u)+.53*u
        b(u*.97,y,.98,1.24,W,-u*.7,.97)
        for i=-1,1,2 do b(u*.97,y,.87,.19,R,i*.79-u*.7,1.11) end
    elseif k=="door" or k=="exit" then
        b(0,0,2.34,2.8,K,0,0,.58)
        b(0,0,2.03,2.53,P,0,.34)
        for i=-1,1,2 do b(i*(.56+.73*sin(pi*u)),0,1.07,2.55,B,0,.54,.18) end
        b(0,1.62,1.51,.35,G) b(0,-1.44,2.72,.24,W)
        if k=="door" then
            local y=1.64*u-.6
            o(0,y+.42,.64,Y,.9) b(0,y-.26,.73,.67,R,0,.9)
            for i=-1,1,2 do b(i*.22,y-.86,.25,.52,K,i*.16,.9) end
        else b(0,0,1.49,.23,W,0,.8) for i=-1,1,2 do b(.55,i*.2,.78,.23,W,-i*.65,.81) end end
    elseif k=="comb" then
        b(0,.63,2.7,.4,R)
        for j=-4,4 do b(j*.3,-.09,.18,1.36,j%2==0 and W or R) end
    elseif k=="broom" then
        b(.28,.43,.26,2.8,L,-.41) b(-.34,-.82,1.88,.34,R,-.42)
        for j=-3,3 do b(j*.26-.56,-1.22-j*.1,.22,.74,Y,-.4) end
    elseif k=="bag" or k=="gift" then
        b(0,-.19,2.25,1.94,k=="gift" and R or P,0,0,1.2)
        for j=-1,1,2 do b(j*.48,.96,.24,.93,Y,j*.43) end
        b(0,1.34,.96,.19,Y) b(0,-.12,.36,1.98,Y,0,.65) b(0,.31,2.31,.26,Y,0,.68)
    elseif k=="shoe" or k=="sock" then
        b(-.64,.17,1.08,1.85,k=="sock" and W or R,0,0,.9)
        b(.18,-.49,2.37,.78,k=="sock" and W or R,0,0,.98)
        b(-.63,.86,1.15,.24,B,0,.51)
        b(.09,-.87,2.62,.29,K,0,0,1.06)
        for j=0,2 do b(-.28+.32*j,.29-.19*j,.68,.14,Y,-.38,.54) end
    elseif k=="weight" then
        for i=-1,1,2 do b(i*.41,.86,.31,.77,K,i*.44) end
        b(0,1.2,.83,.22,K) b(0,-.29,2.52,1.68,K,0,0,1.37)
        b(-.37,-.32,.22,.9,Y,0,.74) b(.43,-.32,.23,.91,W,0,.74) b(.43,.12,.82,.24,W,0,.74)
    elseif k=="shirt" then
        b(0,-.14,1.62,2.17,B,0,0,.5)
        for j=-1,1,2 do b(j*1.04,.53,.78,.89,B,j*.64) end
        b(0,.86,.73,.33,K,0,.29) b(0,0,.71,.71,Y,.78,.32)
    elseif k=="chess" or k=="crown" then
        if k=="chess" then
            b(0,.5,.4,2.18,W) b(0,1,.98,.26,W) b(0,-.67,.91,1.48,W)
            b(0,-1.2,1.72,.3,K)
        else
            b(0,-.13,2.35,1.17,Y,0,0,.65)
            for j=-1,1 do b(j*.87,.46,.62,1.38,Y,-j*.43) o(j*1.15,1.1,.34,Y) end
            o(0,0,.62,R,.59) b(0,-.73,2.51,.25,O)
        end
    elseif k=="cup" then
        for i=-1,1,2 do b(i*.84,.53,.76,.7,O,i*.49) end
        b(0,.47,1.51,1.33,Y,0,0,.94) b(0,-.41,.36,1.19,O) b(0,-1,1.66,.44,K)
        b(0,.48,.55,.55,W,.78,.5)
    elseif k=="chat" or k=="mail" then
        panel(W)
        if k=="mail" then for i=-1,1,2 do b(i*.53,.24,1.46,.18,R,i*.69,.43) end
        else
            b(-.57,-.74,.56,.56,W,.76,.22)
            for j=-1,1 do o(j*.6,sin(t*6+j)*.14,.36,P,.42) end
        end
    elseif k=="fly" or k=="wing" then
        for j=-1,1,2 do
            b(j*.74,.37,1.22,.74,B,j*(.47+.41*sin(t*23)),0,.4)
            b(j*.31,.82,.12,.74,K,-.6*j)
        end
        o(0,-.08,1.38,k=="fly" and K or Y)
        for j=-1,1,2 do o(j*.32,.04,.42,W,.67) end
    elseif k=="brick" or k=="city" or k=="keys" or k=="server" then
        if k=="city" then
            for j=-2,2 do
                local h=2.8-math.abs(j)*.53
                b(j*.53,h/2-1.26,.53,h,j%2==0 and K or P,0,0,.58)
                for m=1,math.floor(h/.46) do b(j*.53,-1.41+m*.46,.26,.23,Y,0,.33) end
            end
        elseif k=="server" then
            for j=-1,1 do b(0,j*.8,2.23,.71,K,0,0,1) o(.74,j*.8,.27,G,.5) b(-.32,j*.8,1.18,.18,B,0,.54) end
        elseif k=="keys" then
            for j=-3,3 do b(j*.39,0,.35,1.61,W) if j%3~=0 then b(j*.39+.18,.3,.24,.98,K,0,.23) end end
        else for j=-1,1 do for i=-1,1 do b(i*.99+(j%2)*.23,j*.67,.94,.61,j==i and R or O,0,0,.67) end end end
    elseif k=="map" or k=="book" or k=="paper" or k=="tag" or k=="card" then
        if k=="map" or k=="book" then
            for j=-1,1,2 do b(j*.69,0,1.36,1.89,k=="map" and G or W,j*.19)
                for i=-1,1 do b(j*.69,i*.41,.84,.1,K,j*.19,.16) end end
            if k=="map" then o(.52,.82,.48,R,.33) end
        else
            b(0,0,1.83,2.46,W,.16)
            if k=="card" then b(0,0,1.1,1.1,R,.78,.16)
            else for j=-1,1 do b(0,.49*j,1.29,.16,j==1 and R or K,.16,.16) end end
        end
    elseif k=="ghost" or k=="grave" then
        if k=="ghost" then
            o(0,.43,1.92,W) b(0,-.36,1.9,1.47,W,0,0,1.2)
            for j=-1,1 do o(.6*j,-1+.13*sin(t*13+j),.69,W) end
            face(0,.27,1)
        else
            o(0,.48,1.9,"918DAD") b(0,-.26,1.9,1.94,"918DAD",0,0,.88)
            b(0,-1.25,2.54,.36,K) b(0,0,.26,1.39,K,0,1) b(0,.23,.97,.25,K,0,1)
        end
    elseif k=="wind" or k=="wave" or k=="sound" or k=="wifi" or k=="chart" or k=="load" then
        if k=="load" then
            b(0,0,3.05,.97,K)
            for j=1,1+math.floor(5*u) do b(j*.44-1.53,0,.35,.61,G,0,.16) end
        elseif k=="wifi" then
            o(0,-.96,.45,B)
            for i=1,3 do for j=-i,i do b(j*.4,-.88+i*.63-j*j*.051,.43,.21,W,-j*.19) end end
        else
            if k=="sound" then b(-1,0,1,2.3,K,0,0,.9) o(-1,0,.82,Y,.53) end
            for j=-3,3 do b(j*.34+(k=="sound" and .62 or 0),0,.23,k=="chart" and 1.38+j*.36 or 1.43+.92*sin(t*12+j),j%2==0 and B or Y) end
        end
    elseif k=="bot" or k=="game" or k=="pause" or k=="play" or k=="video" or k=="profile" or k=="score" or k=="film" or k=="screen" or k=="camera" then
        panel(k=="game" and P or k=="video" and R or B)
        if k=="bot" then face(0,0,.41) b(0,1,.15,.88,K) o(0,1.51,.41,R)
        elseif k=="profile" then o(0,.23,.8,W,.45) b(0,-.44,1.26,.46,W,0,.46)
        elseif k=="game" then
            b(-.52,0,.2,.91,W,0,.48) b(-.52,0,.9,.2,W,0,.48)
            for j=-1,1,2 do o(.56+.18*j,.23*j,.36,j==1 and R or Y,.47) end
        elseif k=="camera" then o(.14,0,1.21,K,.53) o(.14,0,.79,B,.82) b(-.72,1,.64,.28,R)
        elseif k=="score" or k=="pause" then for j=-1,1,2 do b(.38*j,0,.33,1.15,W,0,.48) end
        else
            for j=-1,1,2 do b(0,j*.22,1.04,.29,W,-j*.57,.48) end
            if k=="film" then for j=-2,2 do b(j*.48,.94,.23,.27,W,0,.32) end end
        end
    elseif k=="chair" then
        b(0,0,2.32,1.92,R,0,-.4,.74) b(0,-.59,2.39,.53,O,0,.3,1.4)
        for j=-1,1,2 do b(1.23*j,-.3,.54,1.12,R,0,.26,1.44) b(.91*j,-.98,.25,.5,K) end
    elseif k=="clock" or k=="coin" or k=="disc" or k=="ball" or k=="target" or k=="lens" or k=="spin" or k=="power" then
        o(0,0,2.45,k=="coin" and Y or k=="ball" and O or k=="target" and R or K)
        if k=="clock" then
            o(0,0,1.95,W,.52) b(.27,.11,.8,.17,K,.42,1.54) b(0,.36,.15,.89,K,0,1.53)
        elseif k=="coin" or k=="power" then b(0,0,.35,1.46,k=="coin" and O or G,0,1.26)
        elseif k=="target" then o(0,0,1.69,W,.71) o(0,0,.93,R,1.28)
        elseif k=="lens" then o(0,0,1.77,B,.61) b(-1,-1,.31,1.43,K,-.78)
        elseif k=="ball" then for j=0,1 do b(0,0,2.28,.13,K,t*5+j*1.57,1.22) end
        else o(0,0,1.1,k=="spin" and P or R,.93) o(0,0,.34,W,1.43) end
    elseif k=="cupcake" or k=="apple" or k=="moon" or k=="sun" or k=="planet" or k=="brain" or k=="lemon" or k=="smile" then
        o(0,0,2.13,k=="apple" and R or k=="planet" and P or k=="moon" and W or k=="brain" and "F471BA" or Y)
        if k=="sun" then rays(10,O)
        elseif k=="apple" or k=="lemon" then b(0,1,.23,.73,L,.2) b(.35,1.17,.75,.39,G,.43)
        elseif k=="planet" then b(0,0,3.52,.19,Y,.29,1.12)
        elseif k=="brain" then for j=-1,1 do o(.68*j,.3,.93,"FF9AD5",.55) end
        elseif k=="moon" then o(.36,.35,1.76,K,.49)
        else face(0,.1,1.12) end
    elseif k=="bird" or k=="duck" or k=="paw" or k=="octopus" or k=="crab" then
        if k=="paw" then
            o(0,-.41,1.51,Y)
            for j=-1.5,1.5 do o(j*.64,1-math.abs(j)*.39,.58,W) end
        elseif k=="duck" then
            o(0,-.38,1.82,Y) o(.42,.58,1.21,Y) b(1.05,.35,.83,.29,O) o(.57,.65,.22,K,.55)
        else
            o(0,.25,1.97,k=="crab" and R or P) face(0,.26,1.06)
            for i=-3.5,3.5 do b(i*.36,-.71+sin(t*10+i)*.31,.24,1.34,k=="crab" and O or P,i*.21) end
            if k=="crab" then for j=-1,1,2 do o(j*1.27,.62,.73,R) end end
        end
    elseif k=="flower" or k=="star" or k=="web" or k=="atom" or k=="spring" then
        if k=="spring" then for j=-2,2 do b(0,j*(.39+.19*sin(t*7)),1.46,.16,B,.21) end
        else
            for j=1,6 do local a=j*pi/3+t
                if k=="flower" or k=="atom" then o(.98*cos(a),.98*sin(a),k=="flower" and .94 or .38,k=="flower" and R or B)
                else b(0,0,2.62,k=="star" and .42 or .12,k=="star" and Y or W,a) end
            end
            o(0,0,1.04,Y,.24)
        end
    elseif k=="train" or k=="bus" or k=="boardwalk" then
        b(0,-.42,3.16,.43,Y,0,0,.78)
        if k~="boardwalk" then b(0,.34,2.91,1.39,R,0,0,1)
            for j=-1,1 do b(.92*j,.44,.65,.62,B,0,.56) end end
        for j=-1,1,2 do o(j,-.75,.68,K,.32) end
    elseif k=="peak" or k=="fin" or k=="tower" or k=="museum" then
        if k=="museum" then
            for j=-1,1 do b(j*.86,-.21,.39,1.77,W) end
            b(0,-1.11,2.86,.34,Y)
            for j=-1,1,2 do b(.62*j,1,1.6,.36,W,-j*.48) end
        elseif k=="tower" then
            for j=-1,1,2 do b(j*.49,-.13,.39,2.83,Y,j*.38) end
            b(0,-.43,1.96,.23,W) b(0,.46,1.05,.29,W) b(0,1.32,.22,.53,B)
        else
            for j=1,6 do b(k=="fin" and j*.11-.44 or 0,j*.43-1.37,3.14-j*.43,.47,j>4 and W or B) end
        end
    elseif k=="bolt" or k=="fire" or k=="torch" or k=="tree" then
        if k=="bolt" then
            for j=-1,1 do b(j*.23,j*.69,.45,1.33,Y,j==0 and 1.12 or -.63) end
        else
            b(0,-.76,.48,1.42,L)
            for j=-2,2 do
                local h=1.83-.21*math.abs(j)+.3*sin(t*14+j)
                b(j*.33,h/2-.49,.53,h,k=="tree" and G or math.abs(j)==2 and R or O,j*.1)
            end
            if k~="tree" then o(0,.11,.89,Y,.36) end
        end
    elseif k=="ice" or k=="dice" or k=="cash" or k=="chocolate" or k=="bread" then
        if k=="cash" then
            for j=0,2 do b(0,.36-j*.27,2.69,1.15,G,.14,.18*j,.23) end
            o(0,-.18,.92,Y,.61)
        elseif k=="chocolate" then
            for i=-1,1 do for j=-1,1 do b(i*.72,j*.73,.69,.71,L) end end
        elseif k=="bread" then b(0,-.29,1.76,1.78,O) o(0,.53,1.97,O) face(0,.46,1.07)
        else
            b(0,0,2.03,2.03,k=="ice" and B or R,.15,0,1.35)
            if k=="ice" then b(-.29,.18,.21,1.34,W,-.56,.74) b(.07,.34,.15,.64,W,-.56,.74)
            else for i=-1,1 do o(.49*i,.57*i,.43,W,.69) end end
        end
    elseif k=="plate" or k=="burger" or k=="fries" or k=="sauce" or k=="slice" then
        if k=="plate" then b(0,-.47,2.9,.26,W,0,0,1.82) o(0,.08,1.14,O)
        elseif k=="burger" then for j,c in ipairs({O,G,L,Y,O}) do b(0,1.15-j*.39,2.42,.4,c,0,0,1.58) end
        elseif k=="fries" then
            for j=-2,2 do b(j*.37,.67,.28,1.47+sin(j)*.36,Y,-j*.09) end
            b(0,-.54,2.04,1.27,R,0,.21,1) o(0,-.54,.64,Y,.67)
        elseif k=="sauce" then b(0,-.21,1.06,1.99,R,0,0,.94) b(0,1,.53,.71,Y) b(0,-.21,1.09,.64,W,0,.54)
        else for j=1,5 do b(0,-1.42+j*.5,.43*j,.51,Y) end o(.23,.47,.58,R,.25) end
    elseif k=="plane" or k=="kite" or k=="cursor" or k=="back" then
        if k=="back" then
            b(0,0,2.47,.4,Y) for j=-1,1,2 do b(-.82,j*.44,1.49,.37,Y,j*.8) end
        elseif k=="cursor" then b(.2,-.14,.37,2.64,K,.67) b(-.15,.51,1.15,1.15,W,.28,.3)
        elseif k=="kite" then b(0,.31,1.82,1.82,Y,.79) b(0,-1,.16,1.13,P,.27)
        else b(0,0,.47,2.87,W) b(0,.12,3,.53,B) b(0,-1,1.25,.31,Y) end
    elseif k=="umbrella" or k=="cloud" then
        for j=-2,2 do o(j*.56,.97-math.abs(j)*.23,.97,k=="cloud" and W or P) end
        if k=="cloud" then for j=-2,2 do b(j*.54,-.21-(t*3+j*.47)%1.12,.13,.62,B,-.15) end
        else b(0,-.29,.19,2.08,K) b(.26,-1.19,.58,.18,Y) end
    elseif k=="heart" or k=="bow" then
        for j=-1,1,2 do b(.51*j,.15,1.27,1.96,R,k=="bow" and j*.51 or -j*.75) end
        if k=="bow" then o(0,.02,.82,Y,.43) end
    elseif k=="bell" or k=="hourglass" or k=="glove" then
        if k=="bell" then o(0,.2,1.83,Y) b(0,-.62,2.37,.34,O) o(0,-.97,.48,K)
        elseif k=="glove" then o(0,.44,2.09,R) o(-.91,-.21,.86,R) b(0,-.96,1.42,.52,W)
        else
            for j=-1,1,2 do b(0,1.23*j,1.91,.22,L) b(0,.64*j,1.04,1.04,Y,.785) end
        end
    elseif k=="battery" or k=="remote" or k=="phone" or k=="mirror" then
        b(0,0,1.58,2.48,K,0,0,.55)
        if k=="remote" then for i=-1,1 do for j=-1,1 do o(i*.4,j*.54,.27,j==1 and R or W,.29) end end
        elseif k=="battery" then b(0,1.33,.83,.29,K) b(0,-.78,1.25,.45,R,0,.32)
        else b(0,.15,1.31,1.79,B,0,.32) b(-.21,.32,.16,1.13,W,-.54,.44) o(0,-.96,.22,W,.36) end
    elseif k=="headset" or k=="chain" then
        for i=1,9 do local a=(i-1)*pi/8
            b(1.06*cos(a),(k=="chain" and -1 or 1)*sin(a),.39,.49,k=="chain" and Y or K,a)
        end
        for j=-1,1,2 do b(j,-.27,.53,1.24,k=="chain" and Y or B) end
    elseif k=="tear" then
        o(0,-.21,1.81,B) b(0,.48,.94,1.41,B,.4) o(.33,-.05,.44,W,.82)
    elseif k=="crowd" then
        for j=-1,1 do
            local y=sin(8*t+j)*.34
            o(j,.44+y,.84,Y,.05) b(j,y-.57,.91,1.22,j==0 and P or B)
            for i=-1,1,2 do b(j+i*.46,.24+y,.19,1.16,Y,-i*.45) end
        end
    elseif k=="mic" or k=="flag" or k=="tool" or k=="paint" or k=="pen" then
        b(-.21,-.39,.32,2.3,K,-.46)
        if k=="flag" then b(.91,.91,1.62,1.19,G,-.37)
        elseif k=="tool" then b(.4,.71,1.84,.78,B,-.47)
        elseif k=="mic" then o(.39,.75,1.27,K) b(.39,.73,1.31,.2,Y,-.46,.61)
        else b(.36,.69,.6,1.06,k=="paint" and P or B,-.45) end
    else error("Missing storyboard model "..k) end
end
-- Independent prop transform for the second actor in a visual gag.
function M.icon(fx,cf,k,u,s)
    local function b(x,y,w,h,c,a,z,d,shape)
        fx:draw(cf*C(s*x,s*y,s*(z or 0))*A(0,0,a or 0),s*w,s*h,s*(d or .17),c,shape)
    end
    local function o(x,y,w,c,z) b(x,y,w,w,c,0,z,w,ball) end
    model(k,b,o,u,u,0)
end
function M.draw(fx,base,page,u,side,low,path)
    local k,act=page.object,page.action
    local d=side==1 and 1 or -1
    local q=page.seed
    local t=u*(1+(q%89)/340)
    local bounce=sin(pi*u)
    local scale=math.min(1,.2+u*7,.15+9*(1-u))*(1.1+(q%17)/100)
    local x,y,z,r=d*(u-.5)*.75,3.65+.33*bounce,1.15,.14*sin(t*6)
    if act=="erase" then scale*=1-.93*cap((u-.51)*2.2) r+=2*cap((u-.52)*2)
    elseif act=="slide" or act=="sweep" then x=d*(u-.5)*5 y-=bounce
    elseif act=="fall" or act=="slam" then y+=3*(1-cap(u*2.3))^2-1.76*cap(u*2.4)+.6*math.abs(sin(7.5*u))
    elseif act=="launch" or act=="rise" then y+=3*(u-.5) r+=.26*d*u
    elseif act=="dance" or act=="laugh" then y+=.69*math.abs(sin(t*9)) r=.48*sin(t*16)
    elseif act=="wave" then x+=1.5*sin(t*5) r+=.49*cos(t*6)
    elseif act=="sleep" and k=="remote" then
        local fall=cap((u-.47)*2.15)
        r+=1.52*fall
        x+=d*1.16*fall
        y+=.65*bounce-2.4*fall*fall
        z-=.82*fall
    elseif act=="sleep" or act=="bow" then r+=1.29*bounce y-=bounce
    elseif act=="shake" or act=="deny" then x+=.22*sin(t*35) r+=.15*cos(t*22)
    elseif act=="spin" then r+=pi*2*u*d
    elseif act=="bounce" then y+=1.21*math.abs(sin(t*8))-.68
    elseif act=="twist" or act=="back" then x+=d*(2.05*sin(u*4.72)) r+=bounce*d
    elseif act=="grow" then scale*=.68+.68*bounce
    elseif act=="exit" then x+=d*u^3*5 r+=u*u*1.4
    elseif act=="buffer" then x+=math.floor(sin(t*15)*2)*.32
    elseif act=="fume" or act=="burn" then y+=.34*sin(14*t)
    end
    if path then
        scale*=path.scale or 1
        x=(path.x or 0)+x*.24
        y=(path.y or 3.65)+(y-3.65)*.22
        z+=path.z or 0
        r=r*.34+(path.roll or 0)
    end
    local loc=base*C(x,y,z)*A(.09,.43*sin(t*4+(q%97)*.03),r)
    local n=0
    local function b(bx,by,w,h,c,a,bz,depth,shape)
        n+=1
        local crack=(act=="split" or act=="erase") and cap((u-.48)*2.2) or 0
        local angle=n*2.391+q%11
        local shift=crack*3.16
        fx:draw(loc*C(scale*bx+shift*cos(angle),scale*by+shift*sin(angle),scale*(bz or 0))*A(0,crack*4,(a or 0)+shift),scale*w,scale*h,scale*(depth or .17),c,shape,crack*.8)
    end
    local function o(bx,by,w,c,bz) b(bx,by,w,w,c,0,bz,w,ball) end
    model(k,b,o,t,u,q)
    if act=="deny" or act=="mute" then
        if u>.46 then for i=-1,1,2 do b(0,0,2.76,.27,R,i*.79,1.48) end end
    elseif act=="stack" or act=="echo" then
        for j=1,3 do b(0,-.91-j*.29,2.24,.16,Y,0,.4) end
    elseif act=="freeze" then
        for j=-2,2 do b(j*.53,-.58,.48,1.19+cos(j),B,.1*j,.8) end
    elseif act=="sleep" then
        if k=="remote" then
            local drop=cap((u-.13)*4.2)
            local mask=.57+1.65*(1-drop)^2
            b(0,mask,1.71,.74,P,0,.51)
            for j=-1,1,2 do b(.39*j,mask,.41,.1,K,.17*j,.63) end
        end
        for j=-1,1 do b(1.21,1+j*.36,.74,.14,W,j==0 and .73 or 0,.9) end
    elseif act=="fume" or act=="burn" then
        for j=-1,1 do o(j*.71,1+(t*2+j*.31)%1,.54,act=="fume" and G or O) end
    end
    if not low then
        for j=1,6 do
            local a=j*pi/3+u*2.2
            fx:draw(loc*C(2.06*cos(a),2.06*sin(a),-.54)*A(0,0,a),.41+.37*bounce,.079,.09,j%2==1 and Y or W)
        end
    end
end
function M.fracture(fx,base,page,u,power)
    local flash=sin(u*pi)
    local l=page.seed%7
    for i=1,9 do
        local a=pi*2*i/9+.13*l
        local p=base*A(0,a,0)
        local r=1.5+u*(3.27+i%3)
        local h=flash*(.56+(i%3)*.73)*power
        fx:draw(p*C(0,.09,2.6),.13,.09,5.1,"FFD340",nil,1-flash)
        fx:draw(p*C(.26,.11,5)*A(0,.51,0),.14,.1,1.7,"FF465C",nil,1-flash)
        fx:draw(p*C(0,h-.14,r)*A(u*5+i,0,flash),1.23,.57,1.63,i%2==0 and "432E53" or "795967",nil,1-flash)
    end
end
return M
