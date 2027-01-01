local I=require(script.Parent.Ink)
local shared=game.ReplicatedStorage.BarBreak
local R=require(shared.Rules)
local S=require(shared.Season)
local box,label,button,display=I.box,I.label,I.button,I.display
local K,Y,W,B,P="0B0912","FFE218","FFFAE9","36E4FF","302C42"
local A=Enum.TextXAlignment.Left
local M={}
local function title(p,word,sub,back)
    local shadow=box(p,113,123,741,346,K,8,-1)
    local body=box(p,111,119,738,342,K,8)
    I.edge(body,4)
    I.gradient(body,"242131","11101C",80)
    box(body,3,334,732,5,Y,3)
    I.dots(body,8,244,18,7,12,"FFAF00",.87)
    I.dots(body,585,20,12,6,12,"C79BD4",.91)
    box(p,108,96,736,54,K,5,-1)
    local ribbon=box(p,101,89,734,53,Y,4,-1)
    I.edge(ribbon,4)
    I.gradient(ribbon,"FFF30D","FFAC02",13)
    I.dots(ribbon,4,3,11,4,11,"9E5700",.69)
    for j=1,3 do box(ribbon,673+j*13,1,7,50,K,nil,24).BackgroundTransparency=.86 end
    label(ribbon,word,24,0,416,53,33,K,A)
    label(ribbon,sub,409,2,268,50,16,K,Enum.TextXAlignment.Right)
    local b=I.touch(p,"Close",812,80,52,52,back,"E82A17",30)
    I.edge(b,4) I.gradient(b,"FF5631","B61507")
    I.icon(b,"close",4,4,W)
end
local function stage(ui,p)
    local function setup(i,info)
        ui.venue=i
        ui.view:select(i)
        if info.phase~="Open" and info.phase~="Queue" and i~=4 then ui:join("watch") else ui:route("setup") end
    end
    title(p,"Pick your stage","1V1   /   SIX ROUNDS",function() ui.roam=true ui:render() end)
    for i,v in ipairs(R.venues) do
        local info=ui.board[i] or {phase="Open",count=0}
        local x=135+(i-1)*177
        local color=({"FF8462","4FE4FF","B9FA38","FF86AE"})[i]
        local busy=info.phase~="Open" and info.phase~="Queue"
        local btn=I.touch(p,v.name,x,163,160,214,function() setup(i,info) end,K)
        I.edge(btn,3,color)
        I.art(btn,i,color)
        local chip=box(btn,6,6,36,24,K,5)
        display(chip,"0"..i,0,0,36,24,21,color)
        local names={"Underground\nClub","Neon\nRooftop","FlipBlox\nMain Arena","Practice\nDojo"}
        label(btn,names[i],4,113,152,43,20,W)
        label(btn,i==4 and "Invite only" or info.count.." / "..v.cap.." watching",0,156,160,22,14,"C9C7D7")
        box(btn,5,180,150,29,color,5)
        local caption=label(btn,busy and (i==4 and "PRIVATE" or "WATCH LIVE") or (info.phase=="Queue" and "CHALLENGE" or i==4 and "TRAIN  \u{203A}" or "ENTER  \u{203A}"),0,180,160,29,17,K)
        if busy then ui.live=caption end
    end
    local pack=S.current()
    display(p,"THIS WEEK",132,395,110,28,23,Y,-3)
    label(p,pack[1],126,419,126,22,16,W)
    local quick=button(p,"QUICK BATTLE",272,394,323,53,function()
        for _,i in ipairs({4,1,2,3}) do
            if not ui.board[i] or ui.board[i].phase=="Open" then
                ui.venue=i ui.view:select(i) ui.data.quick=true ui:join("bot") ui.data.quick=nil return
            end
        end
        ui:toast("All stages are live. Tap a stage to watch.")
    end,Y,K,24)
    I.icon(quick,"mic",14,3,K)
    button(p,"Explore hub",608,394,217,53,function() ui.roam=true ui:render() end,B,K,19)
end
local function setup(ui,p)
    local d=ui.data
    local i=ui.venue
    local v=R.venues[i]
    local info=ui.board[i] or {phase="Open"}
    local function route(n) return function() ui:route(n) end end
    title(p,v.name,"YOUR LOADOUT",route("home"))
    local rows={{"Your style",R.styles[d.style][1],"style"},{"Go-to line",R.types[d.kind][1],"kind"},{"Walkout",R.entries[d.entry],"entry"},
        {"Hometown",R.cities[d.city],"city"},{"Crew",R.crews[d.crew],"crew"},{"Bot level",i==4 and "Adaptive" or d.level.." / 5","level"},
        {"Host voice",R.tones[d.tone],"tone"},{"Hype level",R.praise[d.praise],"praise"},
        {"Street look",d.avatar==1 and "Cyan cap" or "Cherry spikes","avatar"}}
    for j,r in ipairs(rows) do
        local x,y=135+(j-1)%3*233,152+math.floor((j-1)/3)*69
        label(p,r[1],x,y,218,24,16,j<4 and Y or B,A)
        button(p,r[2],x,y+23,218,42,function()
            if j==9 then
                d.avatar=3-d.avatar
                ui.remote:FireServer("Look",d.avatar)
                ui:render()
            elseif j==6 then
                if i==4 then ui:toast("The dojo adapts to your last line.") else d.level=d.level%5+1 ui:render() end
            else ui:route(r[3]) end
        end,j==8 and Y or j==7 and B or P,(j==7 or j==8) and K or W,18)
    end
    button(p,"\u{2039}  Stages",135,372,142,62,route("home"),P,W,18)
    if info.phase=="Open" then
        if i~=4 then button(p,"Find a rival",290,372,218,62,function() ui:join("duel") end,B,K,21) end
        button(p,i==4 and "Start adaptive practice" or i==3 and "Bot exhibition" or "Battle a bot",
            i==4 and 290 or 522,372,i==4 and 533 or 301,62,function() ui:join("bot") end,Y,K,22)
    else
        local duel=info.phase=="Queue"
        button(p,duel and "Challenge  "..info.host or "Watch live",290,372,532,62,function() ui:join(duel and "duel" or "watch") end,Y,K,21)
    end
end
local function picker(ui,p)
    local d,page=ui.data,ui.page
    local q=({tone={R.tones,"Host voice"},praise={R.praise,"Hype level"},style={R.styles,"Pick a style"},kind={R.types,"Go-to line"},entry={R.entries,"Entrance"},
        city={R.cities,"Hometown"},crew={R.crews,"Crew"}})[page]
    title(p,q[2],"TAP TO EQUIP",function() ui:route("setup") end)
    local cols=#q[1]>6 and 4 or 3
    local rows=math.ceil(#q[1]/cols)
    local w=math.floor(697/cols)
    local h=math.floor(279/rows)
    local help={"Fast joke, quick comeback","Two ideas in one","Keep a theme going","Twist their first initial","Compare the unexpected","Spot a weak move","Send a line back","Biggest impact in the room"}
    for j,v in ipairs(q[1]) do
        local txt=type(v)=="table" and v[1] or v
        local active=d[page]==j
        local b=button(p,"",137+(j-1)%cols*w,164+math.floor((j-1)/cols)*h,w-12,h-13,function()
            d[page]=j
            if page=="style" then d.kind=R.styles[j][2] end
            ui:route("setup")
        end,active and Y or P)
        b.Name=txt
        local hint=page=="tone" and ({"Big stadium call","Late night and mellow","Fast and sharp","Deep championship voice"})[j]
            or page=="praise" and ({"Name and hometown","Bring the applause","Make the beat bow","Crown me the greatest"})[j]
            or page=="style" and help[v[2]] or page=="kind" and help[j]
        label(b,txt,6,0,w-24,h-(hint and 45 or 13),19,active and K or W)
        if hint then label(b,hint,6,h-65,w-24,41,15,active and K or B) end
    end
end
function M.render(ui,p)
    local profile=ui.profile or S.new()
    local function route(n) return function() ui:route(n) end end
    local close=route("home")
    display(p,"BAR",302,9,162,65,64,W,-6,4)
    display(p,"BREAK",426,5,211,65,64,Y,-6,4)
    local top=box(p,745,21,175,40,K,23)
    I.edge(top,2,Y)
    label(top,"LV "..(1+math.floor(profile.xp/100)).."   \u{2022}   "..profile.xp.." XP",0,0,175,38,17,Y)
    I.orb(p,"Goals","cup",22,175,route("goals"))
    I.orb(p,"Locker","bag",22,279,route("locker"))
    I.orb(p,"Settings","gear",880,175,route("settings"))
    I.orb(p,"Guide","help",880,279,route("guide"))
    local page=ui.page
    if page=="home" then stage(ui,p)
    elseif page=="setup" then setup(ui,p)
    elseif page=="goals" then
        local n=0
        for _,g in ipairs(S.goals) do
            if profile[g[2]] >= g[3] then n+=1 end
        end
        title(p,"Achievements",n.." / "..#S.goals.." COMPLETE",close)
        for j,g in ipairs(S.goals) do
            local x,y=134+139*((j-1)%5),165+135*math.floor((j-1)/5)
            local score=math.min(profile[g[2]],g[3])
            local col=score>=g[3] and "A5FF37" or ({B,Y,"FF9751","EA84FF"})[j%4+1]
            local tile=box(p,x,y,128,122,K,7)
            I.edge(tile,2,col)
            I.icon(tile,({"mic","cup","gear","bag"})[(j-1)%4+1],42,7,col)
            label(tile,g[1],3,50,122,35,16,W)
            label(tile,score.." / "..g[3],0,84,128,21,16,col)
            box(tile,9,109,110,5,P,3)
            if score>0 then box(tile,9,109,110*score/g[3],5,col,3) end
        end
    elseif page=="locker" then
        title(p,"Mic locker","EARN XP TO UNLOCK",close)
        for j,r in ipairs(S.looks) do
            local b=button(p,"",135+233*((j-1)%3),168+136*math.floor((j-1)/3),220,120,function()
                if profile.xp<r[3] and j==6 and R.premiumPassId>0 and not profile.premium then
                    game:GetService("MarketplaceService"):PromptGamePassPurchase(game.Players.LocalPlayer,R.premiumPassId)
                    return
                end
                if profile.xp<r[3] and not (j==6 and profile.premium) then ui:toast("Earn "..(r[3]-profile.xp).." more XP") return end
                ui.remote:FireServer("Equip",j)
            end,profile.look==j and Y or P)
            b.Name=r[1]
            I.icon(b,"mic",88,6,j==1 and K or r[2])
            local fg=profile.look==j and K or W
            label(b,r[1],0,52,220,28,20,fg)
            label(b,profile.look==j and "EQUIPPED" or (profile.xp>=r[3] or (j==6 and profile.premium)) and "EQUIP" or (j==6 and R.premiumPassId>0 and "PASS or " or "")..r[3].." XP",0,84,220,21,16,fg)
        end
    elseif page=="settings" then
        title(p,"Settings","THIS DEVICE",close)
        for j,name in ipairs({"Camera & flashes","Music & room","Voice","Sound effects"}) do
            local attr=({"low","quiet","silentVoice","silentFX"})[j]
            local owner=j==1 and ui.view or ui.view.audio
            local muted=owner[attr]
            label(p,name,153,170+(j-1)*65,404,48,23,W,A)
            button(p,muted and "OFF" or "ON",565,170+(j-1)*65,232,48,function() owner[attr]=not muted ui:render() end,muted and P or Y,muted and W or K,21)
        end
    elseif page=="guide" then
        title(p,"How to battle","NO TYPING NEEDED",close)
        local hints={"Quick Battle starts practice. Pick Remix for 10,000 new lines.","Tap a topic and detail. Drop on yellow. Stars give weekly XP.","Tap Focus three times to brace. Stay for half a show to vote.","AI assists with selections and movements. It can make mistakes."}
        for j,h in ipairs(hints) do
            display(p,"0"..j,135,165+68*(j-1),65,52,34,Y)
            label(p,h,208,165+68*(j-1),586,52,19,W,A)
        end
    else picker(ui,p) end
    local foot=box(p,297,472,366,33,K,19)
    label(foot,"RECORD    "..profile.wins.." W   /   "..profile.losses.." L      \u{2022}      "..profile.matches..(profile.matches==1 and " battle" or " battles"),0,1,366,31,16,W)
end
return M
