local shared=if script then game.ReplicatedStorage.BarBreak else nil
local Topics=require(if shared then shared.Topics else "../shared/Topics")
local Rules=require(if shared then shared.Rules else "../shared/Rules")
local P=require(if shared then shared.ParodyResolver else "../shared/ParodyResolver")
local G={}
-- Each subtopic has a lead line, two setups and two payoff clauses.
local bank={
    {
        {"Your fade went missing, check the lost and found!","Your barber drew a map","That part is a maze","even the comb got lost","the mirror took a day off"},
        {"Your SwoopX soles got stage fright, both feet froze!","You stomp like thunder","Your sneakers cost a stack","but the squeak stole the show","and the laces want a refund"},
        {"Those socks smell wild, the front row cries boohoo!","Your sneakers smell like trouble","That funk just hit the front row","the flies bought season tickets","even the breeze went home"},
        {"Your ego weighs a ton, my stage just filed a claim!","You talk so big","That crown looks heavy","the ceiling ducked for cover","the floor just called for backup"},
        {"Your Goochiee bag is loud, your outfit hit mute!","You wore the whole rack","Your fit went viral","the tags got more applause","the colors called a truce"},
    },{
        {"I'm the king of the board, checkmate every move.","You skipped the tutorial","You called that a combo","even easy mode said no","the scoreboard took a nap"},
        {"I won on the walk in, now I'm taking a lap!","I brought a broom","I came in half asleep","still swept the whole round","your best move was the bow"},
        {"I hear an encore, they want your exit twice!","You asked them for a wave","You called for a cheer","they waved you out the door","even the echo left early"},
        {"I ordered boss energy, you brought a loading screen!","You rented that crown","You came to run the game","the throne got repossessed","your minions took the day off"},
    },{
        {"Your career ended before Round 1 even started.","Your tour held a funeral","Your debut turned to dust","the flowers sold more seats","the ghost asked for a refund"},
        {"You ghosted the beat, now it haunts your sleep!","That ghost in the crowd","The ghost of your flow","just left you on read","got scared of your timing"},
        {"Your account got deleted, the server sent thanks!","Your profile got deleted","You vanished from the lobby","the recycle bin declined","the backup went on strike"},
        {"Your legacy is written in disappearing ink!","Your legacy went missing","You left a time capsule","the museum sent it back","the future hit undo"},
    },{
        {"Your aim is laggy like dial-up in 2004.","Your bars buffer on stage","Your ping hit the roof","your punchline lands next week","the replay beat you here"},
        {"Your aim missed the beat, the beat stood still!","You lined up the shot","You aimed at the crown","the moon filed a complaint","you hit the skip button"},
        {"You loop the same line, press one for a refund!","Your script has one line","You walk into walls","even the extras want a patch","your dialogue got skipped"},
        {"You blame the controller, it just quit the team!","You mashed every button","Your stick drift went pro","the pause menu won","the batteries ran away"},
    },{
        {"That order was heavy, WcBurgir fries 24/7!","Your burger has a fan club","You got cooked on the grill","the fries took your spot","the sauce got the last word"},
        {"You stream all week, the couch pays rent!","You watch reruns 24/7","That couch knows your name","even the remote needs a break","your snacks got top billing"},
        {"Your wallet does magic, the cash disappears!","Your wallet held a concert","You brought empty pockets","a moth sang the solo","the change made a run for it"},
    },{
        {"Your name starts with @INITIAL, that stands for @WORD!","Your tag says legend","Your name lights up the board","the fine print says trial","the credits spell it wrong"},
        {"You said I'm broke? Look at your own chain!","You called that @LAST","You served me @LAST","I sent it right back","reverse that and take a bow"},
        {"Your style came with a receipt, return to sender!","I tried your whole style","You played the same card","reverse it for the win","it bounced right back"},
    },
}
local flips={
    {"Your cut draws a crowd, even combs laugh out loud!", "Your soles try to squeak, I hit a streak every week!", "The smell took a seat, now the flies keep the beat!", "Big talk in a small hall, one clap shook the wall!", "All that gold on your coat, still no shine in the quote!"},
    {nil, "Swept the floor in four, now the broom wants an encore!", "I said one word, your whole crew joined my chorus!", "You rented the crown, I own the whole town!"},
    {"You buried the beat, now the ghost wants a seat!", "Left on read by a ghost, that silence spoke the most!", "One click and you split, even undo called it quits!", "Ink on a page, gone by the end of the stage!"},
    {nil, "You aimed for the moon, missed the beat by noon!", "Same script every trip, one more loop and I skip!", "Blame it on drift, I won with one shift!"},
    {"You ordered the heat, got cooked by the beat!", "You call it a tour, from the couch to the door!", "Your wallet went quiet, even pennies went on strike!"},
    {"Your tag says elite, your echo says repeat!", nil, "You brought my own flow, the return address stole the show!"},
}
local words=string.split("Autotune Buffering Confusion Delay Echo Fumble Glitch Hiccup Intermission Jitter Karaoke Lag Mute Noise Offline Pause Quit Replay Static Timeout Undo Volume Whiff Xerox Yesterday Zero"," ")
local function expand(s,initial,last)
    local k=initial:upper():match("[A-Z]") or "L"
    local text=s:gsub("@INITIAL",k):gsub("@WORD",words[string.byte(k)-64]):gsub("@LAST",last or "a warmup")
    return (P.resolve(text))
end
function G.weighted(roll)
    for i,row in ipairs(Topics) do
        roll-=row[2]
        if roll<=0 then return i end
    end
    return #Topics
end
function G.options(i,j,kind,initial,last)
    local row=bank[i] and bank[i][j]
    if not row then return nil end
    local out={}
    local function add(line,tier,k)
        table.insert(out,{text=expand(line,initial,last),tier=tier,kind=k,topic=i,sub=j})
    end
    local base=math.clamp(math.floor((Rules.types[kind][2]-60)/8),1,5)
    local fixed={["1:3"]=3,["2:1"]=3,["3:1"]=4,["4:1"]=2,["5:1"]=5,["6:2"]=4}
    add(row[1],fixed[i..":"..j] or base,kind)
    add(row[2]..", "..row[4].."!",math.max(1,base-1),kind)
    add(row[3]..", "..row[5].."!",math.min(5,base+1),kind)
    add(row[2]..", "..row[5].."!",base,if i==6 then 7 else kind)
    return out
end
-- Fifth slot is either a rhymed alternative or the active weekly pack.
function G.bonus(i,j,kind,pack)
    local text=flips[i][j]
    return {text=text or pack[1+i/2],tier=3,kind=kind,topic=i,sub=j,weekly=not text}
end
-- Constrained generation. Never forward arbitrary model text or account names.
local tails={"now the whole room knows","take a bow and go","watch the front row rise","that's the plot twist","let the record show","that was just the intro"}
function G.arrange(i,j,kind,last,digits)
    local row=bank[i][j]
    digits=digits:gsub("^%s*Content generated by artificial intelligence, may make mistakes%.%s*","")
    local a,b,c=digits:match("^%s*([12])%s*([12])%s*([1-6])%s*$")
    if not a then return nil end
    return {text=expand(row[1+tonumber(a)]..", "..row[3+tonumber(b)]..", "..tails[tonumber(c)].."!","L",last),
        tier=4,kind=kind,topic=i,sub=j,ai=true}
end
function G.compose(i,j,kind,last)
    if not Rules.useAI or not game then return nil end
    local row=bank[i][j]
    local model=Instance.new("TextGenerator")
    model.SystemPrompt="You are the writer of a comic stage battle. Select the strongest setup, punch and tag based on wordplay and rhythm. Output three digits only, in order. First digit 1 or 2. Second digit 1 or 2. Last digit 1 to 6. Example: 214."
    model.Parent=game:GetService("ServerStorage")
    local numbered={}
    for n,v in ipairs(tails) do numbered[n]=n.." "..v end
    local prompt=string.format("Style %s. Respond to %s. Setups: 1 %s / 2 %s. Punches: 1 %s / 2 %s. Tags: %s",
        Rules.types[kind][1],last or "the opening bell",row[2],row[3],row[4],row[5],table.concat(numbered," / "))
    local success,response=pcall(function() return model:GenerateTextAsync({UserPrompt=prompt,MaxTokens=12}) end)
    model:Destroy()
    if not success or not response then return nil end
    return G.arrange(i,j,kind,last,response.GeneratedText)
end
return G
