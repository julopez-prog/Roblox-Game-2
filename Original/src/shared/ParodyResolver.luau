local P={}
local rules={
    {"McDonald's","WcBurgir","tilted_carton",{"#FEA334","#53277D","#FFF2BF"},"mcdonald'?s"},
    {"Gucci","Goochiee","diamond_bag",{"#B87AFF","#F8EB59","#211A3D"},"gucci"},
    {"Nike","SwoopX","split_sole",{"#FF744C","#35DBCA","#122845"},"nike"},
    {"Starbucks","MoonCup","lunar_flask",{"#7C76FF","#EF87FF","#DDFAFF"},"starbucks"},
    {"iPhone","PearPad","hex_screen",{"#89F19C","#353375","#F9BD77"},"iphone"},
}
function P.resolve(raw)
    local s=raw:gsub("’","'"):gsub("‘","'")
    local found={}
    for _,r in ipairs(rules) do
        local start=1
        local used=false
        while true do
            local a,b=s:lower():find(r[5],start)
            if not a then break end
            s=s:sub(1,a-1)..r[2]..s:sub(b+1)
            used=true
            start=a+#r[2]
        end
        if used or s:find(r[2],1,true) then
            table.insert(found,{sourceTerm=r[1],parodyName=r[2],meshVariantId=r[3],paletteOverride=r[4],disclaimerTag="PARODY_SAFE"})
        end
    end
    return s,found
end
return P
