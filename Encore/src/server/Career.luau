-- The live server owns all counters. No Studio writes or analytics requests.
local S=require(if script then game.ReplicatedStorage.BarBreak.Season else "../shared/Season")
local R=require(if script then game.ReplicatedStorage.BarBreak.Rules else "../shared/Rules")
local C={}
local live=game and game.GameId~=0 and not game:GetService("RunService"):IsStudio()
local db=live and game:GetService("DataStoreService"):GetDataStore("BarbreakEncore_1")
local sessions={}
local function day() return math.floor(os.time()/86400) end
local function normalize(record)
    local result=S.new()
    if type(record)=="table" then
        for k in pairs(result) do
            local x=record[k]
            if type(x)=="number" and x%1==0 and x>=0 then result[k]=x end
        end
    end
    if not S.looks[result.look] then result.look=1 end
    return result
end
function C.metric(p,key,value)
    if not p then return end
    if live then
        task.spawn(function()
            pcall(function() game:GetService("AnalyticsService"):LogCustomEvent(p,key,value or 1) end)
        end)
    elseif p.SetAttribute then
        p:SetAttribute("BB_"..key,value or ((p:GetAttribute("BB_"..key) or 0)+1))
    end
end
function C.get(p)
    local row=sessions[p]
    if not row then
        row={profile=S.new(),joined=workspace:GetServerTimeNow()}
        sessions[p]=row
    end
    return row.profile
end
function C.ready(p) return not sessions[p] or not sessions[p].loading end
function C.open(p,send)
    C.get(p)
    local row=sessions[p]
    C.metric(p,"SessionStart")
    if not live then return end
    row.loading=true
    task.spawn(function()
        local ok,data=pcall(function() return db:GetAsync("p:"..p.UserId) end)
        if sessions[p]~=row then return end
        if ok then
            row.profile=normalize(data)
            row.base=table.clone(row.profile)
            local q=row.profile
            if q.joinedDay==0 then q.joinedDay=day() C.metric(p,"NewPlayer")
            elseif day()==q.joinedDay+1 and q.lastDay~=day() then C.metric(p,"DayOneReturn") end
            q.lastDay=day()
            if q.look==6 and q.xp<S.looks[6][3] then q.look=1 end
        else
            send(p,"Notice","Save service offline. Progress is temporary.")
        end
        row.loading=false
        send(p,"Profile",row.profile)
        if R.premiumPassId>0 then
            local owned,has=pcall(function()
                return game:GetService("MarketplaceService"):UserOwnsGamePassAsync(p.UserId,R.premiumPassId)
            end)
            if owned and has and sessions[p]==row then row.profile.premium=true send(p,"Profile",row.profile) end
        end
    end)
end
function C.equip(p,x)
    local q=C.get(p)
    if S.looks[x] and (q.xp>=S.looks[x][3] or (x==6 and q.premium==true)) then
        q.look=x
        return true
    end
    return false
end
function C.first(p,t)
    local row=sessions[p]
    if not row.didDrop then
        row.didDrop=true
        local seconds=t-row.joined
        C.metric(p,"FirstLineSeconds",seconds)
        if seconds<=20 then C.metric(p,"FirstLineWithin20") end
    end
end
function C.merge(saved,base,snap)
    local out=normalize(saved)
    for k in pairs(out) do
        if k=="look" then
            if snap.look~=base.look then out.look=snap.look end
        elseif k=="week" or k=="lastDay" then out[k]=math.max(out[k],snap[k])
        elseif k=="joinedDay" then
            if out[k]==0 then out[k]=snap[k] end
        else out[k]+=math.max(0,snap[k]-base[k]) end
    end
    return out
end
local function save(p,row)
    if not row.base then return end
    while row.saving do task.wait(.1) end
    row.saving=true
    local snap=table.clone(row.profile)
    local ok=pcall(function()
        db:UpdateAsync("p:"..p.UserId,function(old) return C.merge(old,row.base,snap) end)
    end)
    if ok then row.base=snap else warn("BARBREAK career save failed") end
    row.saving=false
end
function C.close(p)
    local row=sessions[p]
    if row and not row.closing then
        row.closing=true
        save(p,row)
        sessions[p]=nil
    end
end
function C.start(send)
    if not live then return end
    if R.premiumPassId>0 then
        game:GetService("MarketplaceService").PromptGamePassPurchaseFinished:Connect(function(p,id,ok)
            if id==R.premiumPassId and ok and sessions[p] then
                local profile=C.get(p)
                profile.premium=true
                send(p,"Profile",profile)
            end
        end)
    end
    task.spawn(function()
        while task.wait(90) do
            for p,row in pairs(sessions) do if not row.closing then task.spawn(save,p,row) end end
        end
    end)
    game:BindToClose(function()
        for p in pairs(sessions) do task.spawn(C.close,p) end
        while next(sessions) do task.wait(.1) end
    end)
end
return C
