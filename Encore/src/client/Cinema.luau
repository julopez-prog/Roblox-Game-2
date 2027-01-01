-- All scene motion is sampled from the synchronized server bar clock.
-- No tasks, tweens or physics objects survive a cut. Parts come from the FX pool.
local Art=require(script.Parent.Illustrate)
local Film={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local sin,cos,pi=math.sin,math.cos,math.pi
local tau=2*pi
local function clamp(x) return math.clamp(x,0,1) end
local function smooth(x) x=clamp(x) return x*x*(3-2*x) end
local K,Y,W,B,P,G="191430","FFD340","FFF6D0","59E4FF","FF3774","81FBC6"
local Ball=Enum.PartType.Ball
-- PDF order. Regular location, set dressing, opening move, legendary location,
-- legendary hero prop and the transformation of the surrounding set.
local kits={}
for line in ([[
city bolt stripe city city split
city star ladder orbit sun fold
lab tree lift forest tree invert
shop cloud launch air plane fly
forest mic flicker forest mic pulse
sea fin circle sea fin jaw
city sun beam orbit sun iris
forest shoe float storm kite coil
tech heart count tech video orbit
sport flag sprint tunnel clock fly
peak cloud trace peak ice stairs
peak flag wind storm ice coil
orbit lens focus orbit planet orbit
lab paint circle orbit paint coil
peak paw trail peak paw build
sea wing balance sea wing invert
show spring drop orbit spin coil
show dice chain city brick fall
lab heart count tech card wave
shop clock reverse road shoe reverse
road keys bounce city keys wave
city sound pulse sea sun curve
sport bolt sprint sport bolt circle
show pen bounce show book build
sport paw trail forest paw circle
peak ice circle peak ice coil
shop shoe pulse air shoe stamp
shop fire toss city slice orbit
tech fire bounce city fire pulse
city bot march tech brick march
city bell swing tunnel clock orbit
peak brick climb air brick stairs
lab atom stretch tunnel atom coil
lab paper feed tech card fly
forest web trace peak web swing
forest tree climb forest tree grow
shop cup toss sea lemon coil
shop coin toss orbit coin invert
lab mic swing orbit mic build
lab bot bounce tech bot pulse
city phone lift palace crown lift
sea wave invert sea wave invert
sea crown lift palace crown grow
show film pull city film flicker
palace sound pulse desert paw fly
road spring bounce city spring bounce
show spin circle orbit moon orbit
sport boardwalk sprint city boardwalk curve
tech lens pulse city lens pulse
lab crown build palace tag build
city umbrella rain city mirror invert
road train sprint tunnel clock climb
lab pen trace city paper build
air map trace orbit plane fly
sea mic circle sea octopus coil
road duck trail sea shoe wave
shop umbrella rain storm umbrella pulse
air paper circle air plane fold
tech keys rain storm video rain
road chat bounce tunnel train fly
show star chase road star fold
desert paw circle desert peak coil
show chain reverse show door iris
sport ball bounce sport target lift
forest paw trail forest tree wave
sea wave pulse sea sound pulse
shop bag lift sport sound iris
sport back circle orbit back circle
tech video chain tech wave split
tech paper fold tech cursor fly
lab planet focus orbit planet fall
lab moon spin orbit moon orbit
orbit shoe bounce orbit shoe pulse
lab bolt pulse peak bolt grow
peak wing pulse tunnel sound pulse
peak paw march air paw wave
shop mirror stripe tunnel mirror fly
show headset pulse tunnel headset split
shop lens split tunnel mirror split
tech video bounce tech video orbit
desert sun wind desert peak wave
desert peak build desert peak stairs
lab bolt stripe city bolt split
show mic march city keys build
forest paw stamp forest paw pulse
sea crab march sea crab invert
lab spring stretch city spring stretch
shop hourglass drop desert hourglass fall
tech cursor march show cursor wave
shop brick build air brick build
city flag wave city paper wave
peak cloud fall air peak grow
lab planet swing orbit planet swing
orbit shoe trail orbit moon circle
sea wave bounce sea sound coil
peak wing dive air wing dive
sport ball spin orbit ball orbit
shop disc drop tunnel disc coil
palace game lift palace crown stairs
city wifi lift city wifi iris
shop comb trace city mirror fly
shop shoe sprint peak shoe climb
shop sock wind air plane fly
lab weight drop city crown stamp
show shirt spin show shirt split
tech score bounce city score fold
sport flag sprint sport card circle
show mic wave peak train fly
palace crown lift palace crown fall
show grave drop show film reverse
room ghost circle tunnel ghost orbit
tech profile fade city flag build
palace museum glow tunnel museum reverse
tech wifi pulse tunnel clock fly
sport target stripe tech cursor stamp
lab chat bounce tunnel chat fly
shop game shake city battery fly
shop fries grow road fries orbit
room remote drop show burger lift
show cash toss peak coin split
shop tag lift road tag fly
shop mail circle orbit back orbit
shop paper feed tunnel mirror pulse
]]):gmatch("[^\n]+") do table.insert(kits,string.split(line," ")) end
assert(#kits==123,"Incomplete set library")
-- One foreground interaction for each numbered ending in the book.
local endings={}
for line in ([[
shoe duck map lift
sun hug star glow
plane chase plane fold
lens blink lens blink
paper return pen erase
moon sleep moon fold
tag shake tag coil
bolt flicker sun cough
ice freeze ice grow
bell sprint flag flicker
card curtain chair chain
load crawl load stretch
ice bury peak bury
heart follow heart trail
brick dig planet dive
back shake door circle
clock bow sun orbit
sound push sound crush
chair sink chair wave
clock echo clock sprint
chair dodge chair wave
paper catch paper stretch
ice melt ice melt
sound bounce sound bounce
city sprint map pull
keys erase keys split
bird bow bird fly
flag sink cup fall
chain trip shoe chain
flag chase flag reverse
hourglass shake clock split
coin catch coin stamp
paper stamp book stamp
brick climb brick climb
moon sleep clock dive
star fade peak shrink
glove stop glove box
chat mute sound mute
card stamp clock split
load spin load reverse
crown steal crown steal
bag exit smile wave
cloud fall cloud invert
game invert city invert
sound mute sound shrink
phone pop shoe march
city trip smile stamp
sun sleep sun bounce
map circle brick coil
power fold power collapse
cloud rain cloud rain
train chase train pull
clock crawl boardwalk reverse
brain lift brain machine
wifi fade wifi fall
wing strain web launch
wind spin wind orbit
wave sink wave coil
book lift book bury
video spin screen circle
disc chase disc coil
crowd shake profile chain
burger exit burger jaw
flag fall flag dive
shoe sprint city reverse
sound push sound wave
film fade mic curtain
back dodge star orbit
disc shake disc orbit
clock bow ice rain
flag dodge flag grow
door erase sun iris
tool crawl tool spin
glove wave glove fall
bag exit paper stretch
tear drop tear grow
gift catch gift box
mic push mic launch
chat shake map chain
lens stop flag grow
peak sink peak wave
plane fall plane bounce
glove lift glove lift
mic follow mic circle
paper drop paper rain
mic bow mic echo
tag shake tag stamp
map fold map coil
paper chase paper march
card fold card fold
score spin score orbit
sound chase sound fly
brick crush pen crush
back spin door spin
city stop city fold
bag catch gift roll
shoe bounce fire launch
sound mute chat wave
headset spin sound coil
door exit door erase
]]):gmatch("[^\n]+") do table.insert(endings,string.split(line," ")) end
assert(#endings==100)

local palettes={
    city={"241444","563392","FF3774"},road={"281A3D","44345D","FF9933"},
    lab={"0A2A42","21596B","81FBC6"},orbit={"130F30","3E2865","FE95D7"},
    forest={"092D38","226658","B6FF54"},sea={"082845","116F91","5EE9FF"},
    show={"2F1432","7A2454","FFD340"},sport={"141D44","394984","FD654C"},
    shop={"361E34","8C464C","FEC451"},tech={"100D35","3F2684","59E4FF"},
    peak={"1B3257","567B9D","C8FAFF"},palace={"381737","924459","FFD340"},
    air={"304772","68A3D5","FFF6D0"},desert={"542039","AF5353","FFBE50"},
    storm={"1C143F","443381","BBABFF"},room={"281F46","533570","FC5185"},
    tunnel={"171329","342959","56FDD5"},
}
local function set(fx,cf,kit,slot,t,low,gold,phase)
    local env=kit[gold and 4 or 1]
    local motion=kit[gold and 6 or 3]
    local palette=palettes[env]
    local sky,mid,trim=palette[1],palette[2],palette[3]
    local glow=gold and Y or trim
    local angle=t*tau
    local pulse=sin(pi*phase)
    local function b(x,y,z,w,h,d,color,roll,shape,alpha)
        fx:draw(cf*C(x,y,z)*A(0,0,roll or 0),w,h,d,color,shape,alpha)
    end
    b(0,6,-16,114,70,.6,sky)
    b(0,-.41,0,94,.75,66,mid)
    b(0,1,-14,98,3,.22,trim)
    local sunX=slot%2==0 and -7.3 or 7.3
    b(sunX,7.9+.8*sin(angle),-13,6,6,.38,glow,0,Ball)
    if not low then
        for j=1,8 do
            b(((j*11+slot)%29-14),6+(j*17+slot)%7,-12.6,.1,.14+.09*sin(angle+j),.12,W)
        end
    end
    for j=-1,1,2 do
        b(j*7.35,.016,0,.14,.05,28,glow)
        b(j*8.6,3.55,-3.4,.16,7,.15,mid)
        b(j*8.6,7,-3.4,1.15,.18,.15,trim)
    end
    if env=="city" or env=="road" then
        for j=-5,5 do
            local a=(j+5)/10
            local h=3.3+((j*17+slot*13)%7)
            local x=j*2.63
            local tilt=0
            if motion=="fall" then tilt=-1.32*smooth((t-a*.57)*4)
            elseif motion=="split" then x+=math.sign(j)*3*phase
            elseif motion=="fold" then h*=1-.83*phase
            elseif motion=="wave" or motion=="bounce" then h+=sin(angle+j)*1.45
            elseif motion=="stretch" then x*=1+sin(angle)*.25 end
            b(x,h*.5,-10,2.38,h,2,K,tilt)
            b(x,h,-10,2.45,.16,2,glow,tilt)
            if not low then b(x,h*.57,-8.88,.74,h*.49,.14,j%2==0 and trim or mid,tilt) end
        end
        if env=="road" then
            for j=-2,2 do b(0,.017,j*4+4*((t*3)%1),.3,.05,2.14,W) end
        end
    elseif env=="peak" or env=="desert" or env=="forest" or env=="air" then
        for j=-4,4 do
            local h=3+((j*7+slot)%6)
            local x=j*3.48
            if motion=="build" or motion=="grow" then h*=.2+.8*smooth(3*t-(j+4)*.17) end
            if env=="forest" then
                local flip=motion=="invert" and -1 or 1
                local y=flip==1 and h or 10-h
                b(x,y/2+(flip<0 and 5 or 0),-9,1.08,h,1.12,K)
                b(x+sin(angle+j)*.44,y,-8,4.32,4.48,3,mid,.74)
                b(x,y+1.56,-7,2.85,2.85,1.1,trim,.8)
            elseif env=="air" then
                b(x+sin(angle+j),h,-9,6,2,3,W,0,Ball)
                b(x-1+sin(angle+j),h+.8,-9,3.2,2.25,2.72,W,0,Ball)
            else
                b(x,.4,-10,h*1.52,h*1.52,3,j%2==0 and K or mid,pi/4)
                b(x,h-1.7,-8.34,2.73,2.73,.1,env=="peak" and W or trim,pi/4)
            end
        end
    elseif env=="sea" or env=="storm" then
        for j=-6,6 do
            local y=2.3+1.39*sin(angle*2+j*.78)
            if motion=="invert" then y=10-y end
            b(j*2.4,y-1,-9,4.4,4.4,2,mid,.785)
            b(j*2.4,y+.11,-7.8,2.7,.21,.25,trim,.34*cos(j+angle))
            if env=="storm" then b(j*1.67,10-(j*.73+t*24)%9,-5,.09,1.17,.1,B,-.22) end
        end
    elseif env=="orbit" or env=="tunnel" then
        for j=1,low and 8 or 16 do
            local a=j*pi/4+angle*(j<=8 and .52 or -.21)
            local radius=(j<=8 and 5.6 or 9)+.88*sin(angle)
            b(radius*cos(a),5+radius*sin(a),j<=8 and -8 or -4,.35,4,.47,j%2==0 and mid or trim,a)
            if env=="orbit" then b(13*cos(a*.91),6+4.8*sin(a*.91),-11,1.2,1.2,1.2,W,0,Ball) end
        end
    elseif env=="show" or env=="palace" or env=="sport" then
        for j=-5,5 do
            local h=6+2*cos(j*.9+angle)
            if env=="show" then
                b(j*2.3,10,-8,2.7,4+.8*sin(j),1.62,j%2==0 and mid or "B82555",0,Ball)
                if math.abs(j)>2 then b(j*2.3,4,-7,2.38,11,1.48,j%2==0 and mid or "B82555") end
            elseif env=="palace" then
                b(j*2.55,h/2,-9,1.51,h,1.6,K)
                b(j*2.55,h,-9,1.71,1.71,1.85,Y,pi/4)
            else
                b(j*2.71,2.8,-10,2.65,5.65,3,K)
                b(j*2.71,h-.8,-9,2.3,.47,1.48,trim)
                b(j*2.71,h+.7,-9,2.25,.41,1.48,W)
            end
        end
        b(0,.017,1,7.7,.04,14,env=="show" and "CA335A" or K)
    else
        b(0,5.3,-10.8,29,12,1,K)
        for j=-3,3 do
            b(j*3.64,5.59,-9.92,3.4,9,.43,mid)
            for k=1,3 do
                b(j*3.64,k*2.55,-9.21,3.41,.13,.72,trim)
                b(j*3.64,k*2.55+.91,-9.42,.72+(j+k+slot)%3,1.47,.61,
                    (slot+j+k)%3==0 and W or (k%2==0 and K or sky))
            end
        end
    end
    if gold then
        for j=1,low and 6 or 12 do
            local a=j*pi/6+angle
            local x,y,z=cos(a)*9,5.3+sin(a)*5,-6
            local r=a
            if motion=="stairs" or motion=="climb" then
                x,y,r=(j-6.5)*1.68,j*.78,0
            elseif motion=="fly" or motion=="reverse" or motion=="march" then
                x,y,r=((j*2.46+t*(motion=="reverse" and -31 or 31))%29)-14.5,1.1+.44*sin(j+angle*4),0
            elseif motion=="jaw" or motion=="stamp" then
                x,y,r=(math.ceil(j/2)-3.5)*3,5+(j%2==0 and 1 or -1)*(7-3.8*pulse),.785
            elseif motion=="coil" or motion=="iris" then
                x,y,z=x*(1.35-.64*pulse),5+sin(a)*6,-8+cos(a)*4
            elseif motion=="rain" or motion=="dive" then
                x,y,r=(j-6.5)*1.66,12-(j*.51+t*30)%14,.15
            end
            b(x,y,z,1.67,.43,.82,j%3==0 and W or glow,r)
        end
    end
end

-- x/y/z and rotation are in the lens-facing frame. The principal object and
-- the interacting object have independent arcs, including follow through.
local function trajectory(m,u,d)
    local e=smooth((u-.13)*1.48)
    local a=pi*u
    local h=sin(a)
    local x,y,z,r,s=0,3.79,0,0,1
    if m=="stripe" or m=="trace" or m=="trail" then x=d*(e-.5)*5.9 y=1.32+h*2.56 r=d*h*.47
    elseif m=="ladder" or m=="climb" or m=="stairs" then
        x=d*1.38*sin(3*a) y=1.5+math.floor(u*4)*1.09+math.abs(sin(4*a))*.81
    elseif m=="lift" or m=="grow" or m=="build" then y=1.77+3.12*e+.36*sin(a*3) s=.49+.68*e
    elseif m=="launch" or m=="fly" or m=="toss" then x=d*4.87*(e-.5) y=1.68+4.6*h r=2*a*d
    elseif m=="chain" or m=="march" or m=="sprint" or m=="chase" or m=="follow" then
        x=d*(e-.5)*(m=="march" and 4.5 or 6) y=2.34+math.abs(sin(4*a))*.9 r=-.38*d*math.sin(4*a)
    elseif m=="circle" or m=="orbit" or m=="coil" or m=="roll" then
        x=2.64*d*sin(a*2) y=3.46+1.59*cos(a*2) z=1.4*cos(a*2) r=-d*a*2
        if m=="coil" then x*=1-e s=1.22-.86*e end
    elseif m=="balance" or m=="float" or m=="wave" or m=="wind" then x=d*sin(a*2)*1.4 y+=h r=sin(4*a)*.31
    elseif m=="blink" or m=="flicker" or m=="glow" or m=="count" or m=="pulse" then s=.88+.29*math.abs(sin(a*3)) y+=.32*sin(a*4)
    elseif m=="focus" or m=="iris" or m=="beam" then z=2.1*h s=.52+h*.81 r=a*.58
    elseif m=="pop" or m=="bounce" or m=="dodge" then x=d*(u-.5)*3 y=1.62+3.1*math.abs(sin(a*3))*(1-.45*u) r=d*sin(a*3)*.62
    elseif m=="catch" or m=="stamp" or m=="drop" or m=="fall" then
        y=6.43-4.94*clamp(u/.58)^2+(u>.58 and math.abs(sin((u-.58)*17))*(1-u)*2.42 or 0)
        r=.44*h*d
    elseif m=="reverse" or m=="return" or m=="pull" then x=d*(2*h-1)*2.76 r=tau*h y+=.6*h
    elseif m=="swing" or m=="spin" or m=="machine" then r=d*(m=="swing" and sin(4*a)*.84 or a*2) x=sin(a*2)*1.12
    elseif m=="shake" or m=="strain" or m=="cough" or m=="rain" then x=.32*sin(11*a) r=.31*cos(11*a) y+=.33*sin(7*a)
    elseif m=="freeze" or m=="stop" or m=="box" then x=d*(clamp(u*2.6)-1)*3 r=-.27*h
    elseif m=="split" or m=="fold" or m=="collapse" or m=="erase" or m=="fade" or m=="mute" or m=="shrink" then
        s=1-.91*e r=d*(m=="fold" and pi or .38)*e y-=e
    elseif m=="crush" or m=="melt" or m=="dig" or m=="sink" or m=="bury" or m=="duck" then y-=e*3.51 s=1-.51*e
    elseif m=="dive" then x=d*1.9*sin(a*2) y=6.51-6.48*u*u r=a*1.28
    elseif m=="exit" or m=="steal" then x=d*e*(m=="steal" and -3.86 or 6.3) y+=m=="steal" and 2.78*e or .46*sin(a*4)
    elseif m=="feed" or m=="hug" or m=="crawl" then x=d*(e-.5)*1.88 y=2.47+.14*sin(a*6) r=.13*sin(a*3)
    elseif m=="curtain" or m=="bow" or m=="sleep" then y-=1.38*h r=h*1.31*d
    elseif m=="invert" then r=pi*e y+=1.1*h
    elseif m=="jaw" or m=="stretch" then s=.76+.56*h x=1.5*h*d
    elseif m=="echo" or m=="push" then x=d*2.42*e r=-d*e*.92 y-=e
    elseif m=="trip" then x=d*(u-.5)*3.2 r=d*math.abs(sin(2*a))*1.47 y-=2*math.abs(sin(2*a))
    elseif m=="curve" then x=3*sin(a*2) y+=1.4*cos(a*2)
    else error("Unknown motion "..m) end
    return {x=x,y=y,z=z,roll=r,scale=s}
end
local callback=string.split("spring map hourglass paw bag film comb shoe sock weight tag chess broom glove crown paper ghost profile museum wifi target paper game fries remote cash tag back mirror"," ")
local finish=string.split("mirror paper bag phone shirt score card exit crown film clock flag museum clock cursor chat battery sauce burger coin tag back paper"," ")
local coreMoves=string.split("roll pull exit stamp fold sleep bow exit steal curtain orbit erase reverse sprint stamp mute launch trace march sprint shake return bounce"," ")
local tagProps={"crowd","door","crowd","film","disc","play"}
local tagMoves={"wave","bow","lift","spin","stamp","lift"}
local function prop(fx,cf,kind,m,u,d,gold,low)
    local travel=smooth((u-.24)*1.6)
    local height=3.6+2.7*sin(u*pi)
    local x=-d*2.1
    local y=height
    local r=.16*sin(u*tau)
    local w=(gold and 1.29 or .79)*(.31+.69*smooth(u*5))
    local function block(px,py,pz,sx,sy,sz,c,a)
        fx:draw(cf*C(px,py,pz)*A(0,0,a or 0),sx,sy,sz,c)
    end
    if m=="rain" or m=="bury" or m=="freeze" or m=="melt" then
        for n=-4,4 do
            block(n*.94,7-(n*.82+u*14)%6,-.8,.12,m=="rain" and .99 or .36,.18,n%2==0 and B or W,-.12)
            if m~="rain" then block(n*.94,.1+travel*.72,1.41,1,travel*2.52,.78,B,n*.09) end
        end
        x,y=0,6.62
    elseif m=="chain" or m=="march" or m=="trail" or m=="follow" or m=="ladder" or m=="stairs" or m=="climb" then
        for j=-3,3 do
            local a=smooth(u*3-(j+3)*.26)
            local stair=m=="ladder" or m=="stairs" or m=="climb"
            block(j*1.23,stair and .76*(j+4) or .5+a*.42,-.84,1.14,stair and .14 or 1.74,.68,j%2==0 and Y or P,stair and 0 or -a*1.44)
        end
        x,y=d*(travel-.5)*6.3,1.1+travel*4.6
    elseif m=="split" or m=="curtain" or m=="jaw" or m=="box" or m=="stop" then
        for j=-1,1,2 do
            local x1=(m=="split" and 2.11+travel*5 or 6.84-travel*4.8)*j
            block(x1,3.29,-.48,1.17,6.43,.92,m=="curtain" and P or B,.09*j)
            block(x1,6.53,-.48,1.63,.28,1,Y)
        end
    elseif m=="orbit" or m=="coil" or m=="circle" or m=="iris" or m=="spin" or m=="machine" then
        x=sin(tau*u)*3.46 y=3.76+cos(tau*u)*2.91 r=-tau*u
        for n=1,8 do
            local a=n*pi/4+tau*u
            block(3.22*sin(a),3.7+2.82*cos(a),-1.14,.91,.15,.18,n%2==0 and Y or B,-a)
        end
    elseif m=="wave" or m=="pulse" or m=="echo" or m=="mute" or m=="push" or m=="beam" then
        for j=-5,5 do block(j*.74,2.45,-1,.52,(m=="mute" and 1-travel or 1)*(1.7+1.57*sin(u*16+j)),.26,j%2==0 and G or B) end
        x=d*(1-travel)*3.9
    elseif m=="stamp" or m=="crush" or m=="sink" or m=="dig" or m=="duck" then
        x=0 y=6.64-4.04*travel r=-.24*d*(1-travel)
        if u>.55 then fx:burst(cf*C(0,1,0),(u-.55)/.45,Y,7) end
    elseif m=="sprint" or m=="chase" or m=="exit" or m=="fly" or m=="launch" or m=="steal" then
        x=d*(u-.36)*10 y=3.12+3.37*travel
        for j=1,4 do block(x-j*d*.51,y-j*.2,-.91,1.31,.09,.18,Y,.28*d) end
    elseif m=="stretch" or m=="pull" or m=="strain" or m=="trace" or m=="stripe" then
        x=d*(travel-.5)*8.11 y=1.82
        block((x-4*d)/2,1.82,-.96,math.abs(x+4*d),.15,.2,G)
    elseif m=="bow" or m=="sleep" or m=="hug" then
        x=.83*d y=1.39 r=.23*sin(u*12)
    elseif m=="lift" or m=="catch" or m=="grow" or m=="toss" then
        x=d*(1-2*u)*2.43 y=1.66+4.89*sin(u*pi) r=u*tau
    else
        local arc=trajectory(m,u,-d)
        x=arc.x*.71-d*1.46 y=arc.y*.76+2.02 r=arc.roll
    end
    Art.icon(fx,cf*C(x,y,-1.1)*A(0,.35*cos(tau*u),r),kind,u,w)
    -- The second plane repeats the action on a larger scale for tier five.
    if gold and not low and fx.n<107 then
        for j=-1,1,2 do
            Art.icon(fx,cf*C(j*(7.28-1.27*travel),5+1.92*sin(j+u*5),-4.3)*A(0,-.37*j,-r*j),kind,u,.78)
        end
    end
end

-- Staging cues are separate from the MC's delivery gesture.
local function blockActor(id,p,q,d,power,origin,i,j,times)
    local h=sin(pi*power)
    if id==1 then times[j]=times[j]-power*.49 q.bend=.09
    elseif id==2 then p.lean=.34*d*h p.bend=h*.68
    elseif id==3 then q.blink=math.abs(sin(tau*power))^9
    elseif id==4 then p.shrug=h
    elseif id==5 then q.arm=1.84*h q.lean=.25*d*h
    elseif id==6 then for _,v in {i,j} do origin[v]*=A(0,v==1 and -.58*h or .58*h,0) end
    elseif id==7 then origin[i]*=C(-d*1.49*h,.21*math.abs(sin(h*tau)),0) p.step=.46*sin(h*tau)
    elseif id==8 then q.inspect=h q.bend=h*.61
    elseif id==9 then p.nod=.35*math.abs(sin(pi*power))
    elseif id==10 then origin[j]*=C(.8*d*h,0,-1.72*h) q.step=.46*sin(4*pi*power)
    elseif id==11 then p.inspect=h
    elseif id==12 then q.fold=h
    elseif id==13 then p.arm=1.92*h p.swing=sin(4*pi*power)*h
    elseif id==14 then origin[j]*=A(0,1.47*d*h,0)
    elseif id==15 then p.hold=h
    elseif id==16 then q.nod=h*.53 end
end
local function onStage(fx,base,a,u,d,origin,victim)
    local h=sin(pi*u)
    if a==1 then Art.fracture(fx,base,{seed=2},u,1)
    elseif a==2 or a==10 then
        local kick=a==2 and h or math.abs(sin(u*3*pi))*h
        fx:draw(base*C(0,.18+kick,0)*A(.18*kick,0,0),5,.34,6,Y)
        origin[victim]*=C(0,kick*1.58,0)
    elseif a==3 then
        for j=-1,1,2 do
            fx:draw(base*C(j*6,3,-1),2.75,4.92,1.9,K)
            for y=2,4,2 do fx:draw(base*C(j*6,y,.11),2.23,2.23,.31+h, P,Ball) end
        end
    elseif a==4 or a==9 then
        fx:draw(base*C(0,1.63,-2),5.2,.31,2,B)
        for j=-1,1,2 do Art.icon(fx,base*C(j*1.62,1.91,-2)*A(pi/2,0,math.min(u,.43)*13),"disc",u,.74) end
        fx:draw(base*C(0,1.91,-2+(a==9 and h or 0)),.52,.17,.32,Y)
    elseif a==5 then
        fx:draw(base*C(4*d,5,0),4.4,10,4.4,Y,nil,.79)
        fx:draw(base*C(4*d,.11,0),4.51,.09,4.51,W,Ball)
    elseif a==6 then
        local swivel=base*A(0,0,h*d*.93)
        fx:draw(swivel*C(0,1.72,0),.19,3.41,.19,K)
        Art.icon(fx,swivel*C(0,4,0),"mic",u,.81)
    elseif a==7 then
        for j=-5,5 do for k=-1,1,2 do fx:draw(base*C(j, .07,k*(1+h*2)),.87,.09,1.87,k==1 and B or P) end end
    else
        fx:draw(base*C(4*d,.09,0),4.61,.14,4.62,K)
        fx:draw(base*C(6.23*d,.19,0)*A(0,0,-d*h*1.63)*C(-2.23*d,0,0),4.45,.24,4.33,Y)
        origin[victim]*=C(0,-7*h^4,0)
    end
end
local function blooper(fx,base,n,u,origin,i,j,poses)
    local h=sin(pi*u)
    if n==1 or n==10 then
        local slate=base*C(0,9-5*h,3.21)*A(0,0,.15)
        fx:draw(slate,4.3,2.2,.35,K)
        local top=slate*C(-2.17,1.31,0)*A(0,0,(n==1 and .57 or .86)*(1-smooth(3*u)))
        for k=0,7 do fx:draw(top*C(.27+.54*k,0,0),.52,.45,.33,k%2==0 and K or W) end
        for y=-1,1 do fx:draw(slate*C(0,.46*y,.27),3.7,.1,.11,W) end
    elseif n==3 then
        local boom=base*C(6.62,11-h*3,1.88)*A(0,0,.43)
        fx:draw(boom*C(-3.62,0,0),7.34,.17,.19,K)
        fx:draw(boom*C(-7.25,0,0),1.98,.87,.87,"5F6070",Ball)
    elseif n==4 then
        origin[j]*=C(-h,1.12*h,0)*A(0,0,1.26*h)
        fx:draw(base*C(2,.42,1.7),3,.84,1,K)
    elseif n==5 then poses[i].bend=math.abs(sin(u*14))*h poses[i].shrug=h
    elseif n==6 then
        fx:draw(base*C(0,4.89+7*h,-3.5),17,10,.18,"6ABB93")
        fx:draw(base*C(0,.12+7*h,-3.31),17,.4,.36,K)
    elseif n==7 then Art.icon(fx,base*C(-2,3*h,3.4)*A(0,0,.54*sin(u*13)),"glove",u,.91)
    elseif n==8 then Art.icon(fx,base*C(0,8-7*u,3.31)*A(0,0,u*6),"paper",u,1.45) end
end
local function lens(id,t,u,d,hit,gold,low)
    local p=smooth(t)
    local a=sin(t*pi)
    local pan=(p-.5)*2
    local x,y,z,look,aim,roll=0,5.37,17.9,0,3.18,0
    if id==1 then x=-d*3*(1-p) z-=2.2*(1-p) look=-d*1.45*(1-p)
    elseif id==2 then x=-d*pan*3.71 look=d*pan
    elseif id==3 then x=d*(5.8*p-3.4) z-=2.61*p
    elseif id==4 then y=1.17+5*p aim=1.26+2.13*p
    elseif id==5 then x=-d*2.45 look=d*(p-.5)*3.04
    elseif id==6 then z=13.93+5.23*p
    elseif id==7 then x=d*(6-3*p) z=14.8+3*p look=-d*.7
    elseif id==8 then x=-7+8.22*p z=16.5+1.45*p
    elseif id==9 then x=-d*(1-smooth(t*3))*4.17 look=-d*(1-smooth(t*3))*1.42
    elseif id==10 then z=t<.45 and 18.2 or 15.77 y=t<.45 and 5.88 or 3.48
    elseif id==11 then x=d*7.8 z=15.43
    elseif id==12 then z-=3.5*p
    elseif id==13 then y+=9.8*(1-p)^3 z-=5*(1-p)^3
    elseif id==14 then x=sin(pan*.73)*17.45 z=cos(pan*.73)*17.45
    elseif id==15 then look=d*pan*1.14 x=d*pan*1.62
    elseif id==16 then z-=2.8*hit
    elseif id==17 then y=1.34+1.1*p z=18.7-3.12*p
    elseif id==18 then y=2.07 aim=3.84
    elseif id==19 then x=pan*5.27 look=pan*1.21
    else x=-d*3.49*(1-p) look=-d*.7*(1-p) y=4.3+.51*a end
    if gold then y+=2.83*a z+=1.85*(1-p) roll=.052*d*sin(t*tau) end
    if low then x*=.45 y=5+(y-5)*.6 z=17+(z-17)*.51 roll=0 end
    return V(x,y,z),V(look,aim,0),roll
end

local clauseProps={
    ["your fade went missing"]={"tag","erase"},
    ["check the lost and found"]={"comb","lift"},
    ["your barber drew a map"]={"comb","trace"},
    ["even the comb got lost"]={"torch","stripe"},
    ["that part is a maze"]={"mirror","spin"},
    ["the mirror took a day off"]={"paper","roll"},
    ["your cut draws a crowd"]={"chair","spin"},
    ["even combs laugh out loud"]={"comb","echo"},
    ["now the whole room knows"]={"sound","pulse"},
    ["take a bow and go"]={"door","exit"},
    ["watch the front row rise"]={"glove","wave"},
    ["that's the plot twist"]={"play","spin"},
    ["let the record show"]={"disc","stamp"},
    ["that was just the intro"]={"film","lift"},
    ["your swoopx soles got stage fright"]={"torch","beam"},
    ["both feet froze"]={"ice","freeze"},
    ["you stomp like thunder"]={"cloud","pulse"},
    ["but the squeak stole the show"]={"mic","lift"},
    ["your sneakers cost a stack"]={"shoe","grow"},
    ["and the laces want a refund"]={"paper","pull"},
    ["your soles try to squeak"]={"shoe","sprint"},
    ["i hit a streak every week"]={"star","trail"},
    ["those socks smell wild"]={"wind","wind"},
    ["the front row cries boohoo"]={"crowd","wave"},
    ["your sneakers smell like trouble"]={"fly","trail"},
    ["the flies bought season tickets"]={"card","catch"},
    ["that funk just hit the front row"]={"crowd","wave"},
    ["even the breeze went home"]={"bag","exit"},
    ["the smell took a seat"]={"wind","circle"},
    ["now the flies keep the beat"]={"mic","bounce"},
    ["your ego weighs a ton"]={"brick","stamp"},
    ["my stage just filed a claim"]={"weight","bounce"},
    ["you talk so big"]={"crown","grow"},
    ["the ceiling ducked for cover"]={"glove","duck"},
    ["that crown looks heavy"]={"weight","stamp"},
    ["the floor just called for backup"]={"brick","lift"},
    ["big talk in a small hall"]={"sound","pulse"},
    ["one clap shook the wall"]={"glove","split"},
    ["your goochiee bag is loud"]={"sound","wave"},
    ["your outfit hit mute"]={"bag","mute"},
    ["you wore the whole rack"]={"shirt","spin"},
    ["the tags got more applause"]={"torch","bow"},
    ["your fit went viral"]={"tag","lift"},
    ["the colors called a truce"]={"shirt","hug"},
    ["all that gold on your coat"]={"shirt","glow"},
    ["still no shine in the quote"]={"coin","mute"},
    ["i'm the king of the board"]={"chess","drop"},
    ["checkmate every move"]={"chess","orbit"},
    ["you skipped the tutorial"]={"cursor","trace"},
    ["even easy mode said no"]={"game","shake"},
    ["you called that a combo"]={"score","chain"},
    ["the scoreboard took a nap"]={"moon","sleep"},
    ["i froze the beat"]={"cloud","freeze"},
    ["your comeback caught a cold"]={"chat","shake"},
    ["i'm king of the night"]={"moon","fall"},
    ["checkmate by sunrise"]={"sun","lift"},
    ["oh fudge"]={"pen","drop"},
    ["you dropped the punch before the judge"]={"tool","bounce"},
    ["your track missed the bell"]={"clock","spin"},
    ["i took your spot as well"]={"cup","lift"},
    ["i won on the walk in"]={"flag","sprint"},
    ["now i'm taking a lap"]={"cup","circle"},
    ["i brought a broom"]={"brick","chain"},
    ["still swept the whole round"]={"brick","roll"},
    ["i came in half asleep"]={"score","fade"},
    ["your best move was the bow"]={"card","lift"},
    ["swept the floor in four"]={"brick","trail"},
    ["now the broom wants an encore"]={"flower","rain"},
    ["i hear an encore"]={"mic","pulse"},
    ["they want your exit twice"]={"door","exit"},
    ["you asked them for a wave"]={"glove","wave"},
    ["they waved you out the door"]={"crowd","push"},
    ["you called for a cheer"]={"mic","lift"},
    ["even the echo left early"]={"train","exit"},
    ["i said one word"]={"glove","lift"},
    ["your whole crew joined my chorus"]={"mic","echo"},
    ["i ordered boss energy"]={"gift","lift"},
    ["you brought a loading screen"]={"chair","spin"},
    ["you rented that crown"]={"coin","fall"},
    ["the throne got repossessed"]={"crown","pull"},
    ["you came to run the game"]={"game","pulse"},
    ["your minions took the day off"]={"crown","exit"},
    ["you rented the crown"]={"clock","spin"},
    ["i own the whole town"]={"keys","lift"},
    ["your career ended before round 1 even started"]={"film","curtain"},
    ["your tour held a funeral"]={"paper","stamp"},
    ["the flowers sold more seats"]={"flag","wave"},
    ["your debut turned to dust"]={"cloud","fade"},
    ["the ghost asked for a refund"]={"cash","return"},
    ["you buried the beat"]={"ghost","sink"},
    ["now the ghost wants a seat"]={"chair","lift"},
    ["you ghosted the beat"]={"mic","drop"},
    ["now it haunts your sleep"]={"ghost","circle"},
    ["that ghost in the crowd"]={"bell","shake"},
    ["just left you on read"]={"phone","blink"},
    ["the ghost of your flow"]={"chat","fade"},
    ["got scared of your timing"]={"ghost","orbit"},
    ["left on read by a ghost"]={"chat","shrink"},
    ["that silence spoke the most"]={"ghost","mute"},
    ["your account got deleted"]={"profile","erase"},
    ["the server sent thanks"]={"mail","drop"},
    ["your profile got deleted"]={"cursor","erase"},
    ["the recycle bin declined"]={"profile","push"},
    ["you vanished from the lobby"]={"profile","exit"},
    ["the backup went on strike"]={"flag","wave"},
    ["one click and you split"]={"profile","split"},
    ["even undo called it quits"]={"tool","fall"},
    ["your legacy is written in disappearing ink"]={"museum","lift"},
    ["your legacy went missing"]={"pen","erase"},
    ["the museum sent it back"]={"paper","return"},
    ["you left a time capsule"]={"glove","stamp"},
    ["the future hit undo"]={"clock","reverse"},
    ["ink on a page"]={"map","lift"},
    ["gone by the end of the stage"]={"paw","erase"},
    ["your aim is laggy"]={"wifi","chase"},
    ["like dial-up in 2004"]={"clock","crawl"},
    ["your bars buffer on stage"]={"wifi","flicker"},
    ["your punchline lands next week"]={"paper","fall"},
    ["your ping hit the roof"]={"clock","spin"},
    ["the replay beat you here"]={"camera","sprint"},
    ["your ping hit the snow"]={"ice","bury"},
    ["now the replay steals the show"]={"cloud","grow"},
    ["your signal lost sleep"]={"moon","sleep"},
    ["now it skips every beat"]={"bell","chain"},
    ["your ping hit the sky"]={"clock","lift"},
    ["fries arrived before your reply"]={"wifi","grow"},
    ["your signal went ghost"]={"bell","exit"},
    ["even dial-up did the most"]={"bolt","pulse"},
    ["your aim missed the beat"]={"cursor","dodge"},
    ["the beat stood still"]={"target","stop"},
    ["you lined up the shot"]={"lens","focus"},
    ["the moon filed a complaint"]={"paper","drop"},
    ["you aimed at the crown"]={"target","lift"},
    ["you hit the skip button"]={"cursor","stamp"},
    ["you aimed for the moon"]={"flag","lift"},
    ["missed the beat by noon"]={"moon","dodge"},
    ["you loop the same line"]={"chat","chain"},
    ["press one for a refund"]={"keys","stamp"},
    ["your script has one line"]={"chat","echo"},
    ["even the extras want a patch"]={"paper","pull"},
    ["you walk into walls"]={"chat","split"},
    ["your dialogue got skipped"]={"cursor","erase"},
    ["same script every trip"]={"bot","march"},
    ["one more loop and i skip"]={"chat","mute"},
    ["you blame the controller"]={"keys","shake"},
    ["it just quit the team"]={"tag","exit"},
    ["you mashed every button"]={"keys","bounce"},
    ["the pause menu won"]={"cup","lift"},
    ["your stick drift went pro"]={"battery","shake"},
    ["the batteries ran away"]={"battery","launch"},
    ["blame it on drift"]={"tool","spin"},
    ["i won with one shift"]={"shoe","sprint"},
    ["that order was heavy"]={"burger","stamp"},
    ["wcburgir fries"]={"clock","spin"},
    ["24/7"]={"fries","build"},
    ["your burger has a fan club"]={"crowd","wave"},
    ["the fries took your spot"]={"torch","beam"},
    ["you got cooked on the grill"]={"fries","glow"},
    ["the sauce got the last word"]={"pen","trace"},
    ["you ordered the heat"]={"burger","lift"},
    ["got cooked by the beat"]={"disc","glow"},
    ["you stream all week"]={"clock","spin"},
    ["the couch pays rent"]={"cash","lift"},
    ["you watch reruns"]={"video","spin"},
    ["even the remote needs a break"]={"moon","sleep"},
    ["that couch knows your name"]={"remote","lift"},
    ["your snacks got top billing"]={"fries","march"},
    ["you call it a tour"]={"map","trace"},
    ["from the couch to the door"]={"shoe","trail"},
    ["your wallet does magic"]={"star","lift"},
    ["the cash disappears"]={"coin","erase"},
    ["your wallet held a concert"]={"mic","wave"},
    ["a moth sang the solo"]={"torch","beam"},
    ["you brought empty pockets"]={"fly","exit"},
    ["the change made a run for it"]={"cash","sprint"},
    ["your wallet went quiet"]={"mic","mute"},
    ["even pennies went on strike"]={"flag","wave"},
    ["your name starts with c"]={"tag","spin"},
    ["that stands for confusion"]={"keys","shake"},
    ["your tag says legend"]={"pen","trace"},
    ["the fine print says trial"]={"lens","focus"},
    ["your name lights up the board"]={"star","glow"},
    ["the credits spell it wrong"]={"tag","chain"},
    ["your tag says elite"]={"sound","wave"},
    ["your echo says repeat"]={"tag","reverse"},
    ["you said i'm broke"]={"mirror","lift"},
    ["look at your own chain"]={"coin","fall"},
    ["you called that easy win"]={"gift","stamp"},
    ["i sent it right back"]={"mail","return"},
    ["you served me easy win"]={"plate","lift"},
    ["reverse that and take a bow"]={"glove","bow"},
    ["i turned your blizzard right back"]={"cloud","reverse"},
    ["now you're shoveling the show"]={"ice","bury"},
    ["you sent a ghost at midnight"]={"moon","circle"},
    ["reverse the heat"]={"fire","reverse"},
    ["now you're toast on your own beat"]={"fire","glow"},
    ["i flipped your big speech"]={"paper","fold"},
    ["right back to the cheap seats"]={"chat","exit"},
    ["your style came with a receipt"]={"shirt","lift"},
    ["return to sender"]={"door","exit"},
    ["i tried your whole style"]={"mirror","spin"},
    ["reverse it for the win"]={"glove","reverse"},
    ["you played the same card"]={"card","spin"},
    ["it bounced right back"]={"glove","return"},
    ["you brought my own flow"]={"tag","wave"},
    ["the return address stole the show"]={"sound","bow"},
}
local initials=string.split("stairs spin circle drop echo invert split bounce curtain shake trip crawl mute wave fade bow exit reverse pulse fall pull grow fly chain sleep orbit"," ")
local letters=string.split("25757 65656 34443 65556 74647 74644 34553 55755 72227 11152 55655 44447 57755 57775 25552 65644 25573 65655 34216 72222 55557 55552 55775 55255 55222 71247"," ")
local letterProps=string.split("keys load door tag tag tag paper crown film sound ball clock mic sound power pause door back wifi clock pen load plane paper moon score"," ")
local function alphabet(fx,cf,index,u,d)
    local move=initials[index]
    local path=trajectory(move,u,d)
    local tile=cf*C(path.x,path.y,1.4)*A(0,.24*sin(tau*u),path.roll)
    fx:draw(tile,2.58*path.scale,3.24*path.scale,.29,K)
    local glyph=letters[index]
    for j=1,5 do
        local bits=tonumber(glyph:sub(j,j))
        for i=0,2 do
            if bit32.btest(bits,2^i) then
                fx:draw(tile*C((1-i)*.57*path.scale,(3-j)*.52*path.scale,.2),.53*path.scale,.48*path.scale,.19,Y)
            end
        end
    end
end
function Film.isSet(take)
    return take and (take.mode==1 or take.mode==5)
end
function Film.frame(fx,cf,take,page,k,n,t,u,side,origin,poses,times,low)
    local gold=take.signature
    local v=3-side
    local d=side==1 and 1 or -1
    local kit=kits[take.slot]
    local first=k==1
    local hit=math.exp(-((t-take.accent)*11)^2)
    local tag=take.tag>0 and k==n
    local eye,look,roll=lens(take.camera,t,u,d,hit,gold,low)
    local rise,fracture=0,0
    local shot=Film.isSet(take)
    local lounge=shot and take.sofa and not gold
    local kind,move
    if tag then
        kind,move=tagProps[take.tag],tagMoves[take.tag]
    elseif first or (gold and take.slot>100) then
        kind=kit[gold and 5 or 2]
        move=kit[gold and 6 or 3]
    elseif take.ending then
        local e=endings[take.ending]
        kind,move=e[gold and 3 or 1],e[gold and 4 or 2]
    else
        kind,move=finish[take.slot-100],coreMoves[take.slot-100]
    end
    local initial
    if take.slot==121 and (page.word:match("^Your name starts with ") or page.word:match("^that stands for ")) then
        initial=(page.word:match("^Your name starts with (.)") or page.word:match("^that stands for (.)")):upper():byte()-64
        if initial<1 or initial>26 then initial=nil end
    end
    local detail=clauseProps[page.word:lower()]
    if not take.ending and not gold and detail and not tag then
        kind,move=detail[1],detail[2]
    end
    if initial then
        kind,move=letterProps[initial],initials[initial]
    elseif take.callback>0 and not tag and (page.word:lower():match("^you called that ") or page.word:lower():match("^you served me ") or page.object=="back") then
        kind=callback[take.callback]
        move=gold and "orbit" or first and "toss" or "return"
    end
    if shot then
        origin[1],origin[2]=cf*C(-4.02,0,0),cf*C(4.02,0,0)
        if lounge then
            local sleep=page.object=="remote" and u or 0
            for j=1,2 do
                origin[j]=cf*C(j==1 and -3.2 or 3.2,.11,.29)
                poses[j].seated=true
            end
            poses[v].lean=.095*sin(t*5.4)+sleep*.21
            fx:lounge(cf,t*4.5,t,sleep,low)
            Art.draw(fx,cf*C(0,.62,0),page,u,side,low)
            local push=sin(pi*sleep)
            eye,look=V(0,4.64,15.6-1.61*push),V(0,4.15-.27*push,0)
            if page.object=="burger" then
                fx:draw(cf*C(0,.13,4),3,.08,9,P)
                for j=-1,1,2 do Art.icon(fx,cf*C(j*1.8,2.51+math.abs(sin(u*9)),2.5*u),"fries",u,.69) end
            end
        else
            set(fx,cf,kit,take.slot,t,low,gold,smooth(t*1.7))
        end
    end
    if not lounge then
        local path=trajectory(move,u,d)
        if take.slot>100 and not gold and take.callback==0 then path=nil end
        local canvas=cf
        if take.mode==2 then
            if not first then
                onStage(fx,cf,take.action,u,d,origin,v)
                if take.action==1 or take.action==10 then fracture=sin(pi*u) end
            end
        elseif take.mode==3 and not first then
            local a=take.action
            local progress=smooth(u*2.2)
            local x=(a==2 or a==3 or a==8) and 8*(u-.5) or -.45
            local depth=a==5 and -5.17 or -3.04
            canvas=cf*C(x,1.51+sin(pi*u)*.88,depth)
            eye=V(-d*1.23,6.64,17.1-progress*8.81)
            look=V(x*.73,3.2+progress*1.48,-4.2*progress)
            rise=sin(pi*u)
            if a==9 then
                for j=-1,1,2 do
                    fx:draw(canvas*C(j*2.28,3.68,.61),.15,4.7,.26,Y)
                    fx:draw(canvas*C(0,3.68+j*2.33,.61),4.75,.15,.26,Y)
                end
            end
            path={x=0,y=3.51,scale=.74}
        elseif take.mode==4 and not first then
            blooper(fx,cf,take.action,u,origin,side,v,poses)
            if take.action==2 and not low then roll+=.36*sin(pi*u) end
            if take.action==9 then eye+=V(6*sin(u*tau),0,0) end
        end
        -- The noun takes the principal path. Keep extra set dressing behind it.
        if initial then
            alphabet(fx,canvas,initial,u,d)
        else
            Art.draw(fx,canvas,page,u,side,low,path)
        end
        prop(fx,canvas,kind,move,u,d,gold,low)
        if gold and take.slot==119 then
            -- Reruns premiere. Step through the television frame. A popcorn
            -- flash erases the marquee as the snacks take the red carpet.
            local door=smooth(t*3)
            local frame=cf*C(0,4,-4+6*door)
            for j=-1,1,2 do
                fx:draw(frame*C(j*(5.61+door*2.2),0,0),.32,10,.32,K)
                fx:draw(frame*C(0,j*4.78,0),11.4+door*4.45,.35,.34,K)
                for n=-2,2 do
                    fx:draw(frame*C(j*(5.57+door*2.2),n*1.88,.21),.31,.31,.3,(n+math.floor(7*t))%2==0 and Y or W,Ball)
                end
                if not first and fx.n<138 then
                    Art.icon(fx,cf*C(j*1.78,1.59+math.abs(sin(u*11)),u*4),"fries",u,.78)
                end
            end
            if not first then
                local wipe=smooth((u-.45)*3)
                fx:draw(cf*C(-wipe*3,6.82,-2),6*(1-wipe),.49,.21,Y)
                origin[v]*=C(2*d*wipe,0,-wipe)
                if u>.51 and fx.n<170 then fx:burst(cf*C(0,2,1),clamp((u-.51)*2.2),W,11) end
            end
        elseif gold and take.slot==118 and fx.n<145 then
            for j=1,12 do
                local a=j*tau/12
                fx:draw(cf*C(6.6*cos(a),4.02+4.81*sin(a),-2.83)*A(0,0,a),1.1,.42,.4,j/12<t and Y or K)
            end
            if not first then
                for j=-4,4 do
                    fx:draw(cf*C(j*.66,1.9*u,-1.31)*A(0,0,.31*sin(j)),.49,(j%3+3)*u,.42,Y)
                end
            end
        elseif gold and not first and take.ending and fx.n<134 then
            local giant=kit[5]
            Art.icon(fx,cf*C(0,7.2,-6.82)*A(.11,sin(t*5)*.39,0),giant,t,1.72)
        end
        if page.object=="door" then
            origin[v]*=C(-d*3.63*sin(pi*u),-7.82*sin(pi*u)^4,0)*A(0,tau*u,0)
        elseif page.object=="bin" then
            local hop=sin(pi*clamp((u-.43)/.57))
            origin[v]*=C(.86*d*hop,1.36*hop,0)*A(0,0,-.33*hop)
        elseif page.object=="crowd" or (tag and take.tag==3) then
            rise=sin(pi*u)
            if shot then
                for j=-3,3 do
                    local y=1.92+2.5*math.abs(sin(3*u+j*.2))
                    fx:draw(cf*C(j*1.88,y,-3.04),1.46,1.48,1.18,j%2==0 and B or Y)
                    fx:draw(cf*C(j*1.88,y-1.28,-3.04),1.46,1.31,1.13,K)
                end
            end
        end
        if move=="bounce" or move=="launch" or move=="float" then
            for j=1,2 do origin[j]*=C(0,sin(pi*u)*(gold and 1.28 or .51),0) end
        elseif move=="stamp" or move=="crush" or move=="duck" then poses[v].bend=sin(pi*u)
        elseif move=="invert" then origin[v]*=C(0,5.91*smooth(u),0)*A(0,0,pi*smooth(u))
        elseif move=="climb" or move=="sprint" or move=="march" then
            poses[side].step=sin(14*u)*.76
            origin[side]*=C(1.72*d*sin(pi*u),.37*math.abs(sin(14*u)),0)
        elseif move=="bow" or (take.callback>0 and not first) then poses[v].bend=sin(pi*u)*1.73 end
        if tag then
            if take.tag==1 or take.tag==3 then eye+=V(0,u*2.45,-u*3.18)
            elseif take.tag==2 then look+=V(u*d*2.57,0,0)
            elseif take.tag==4 and not low then roll+=.18*sin(pi*u)
            elseif take.tag==5 then eye-=V(0,0,smooth(u)*2.41)
            else eye+=V(0,u,3.91*u) end
        end
        if (gold or page.action=="split") and not first and not low and fx.n<157 then
            Art.fracture(fx,cf,page,u,gold and 1 or .62)
        end
    end
    if not first and (shot or take.mode==2) then
        blockActor(take.pose,poses[side],poses[v],d,u,origin,side,v,times)
    end
    return eye,look,roll,rise,fracture
end
return Film
