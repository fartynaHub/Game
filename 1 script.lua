-- ServerScriptService/PlayerDataService
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local PlayerDataService = {}

function PlayerDataService:GetUserIdByUsername(username)
    local success, result = pcall(function()
        local response = game:HttpGet("https://users.roblox.com/v1/usernames/users", true, {
            ["usernames"] = {username},
            ["excludeBannedUsers"] = false
        })
        return HttpService:JSONDecode(response)
    end)
    
    if success and result.data and #result.data > 0 then
        return result.data[1].id
    else
        return nil
    end
end

function PlayerDataService:GetPlayerInfo(userId)
    local success, result = pcall(function()
        local response = game:HttpGet("https://users.roblox.com/v1/users/" .. userId)
        return HttpService:JSONDecode(response)
    end)
    
    if success and result then
        return {
            username = result.name,
            displayName = result.displayName,
            created = os.date("%Y-%m-%d", string.match(result.created, "(%d+)") and tonumber(string.match(result.created, "(%d+)")) or os.time())
        }
    end
    return nil
end

function PlayerDataService:GetPlayerGameStats(userId)
    local success, result = pcall(function()
        local response = game:HttpGet("https://games.roblox.com/v2/users/" .. userId .. "/games?accessFilter=2&limit=10")
        return HttpService:JSONDecode(response)
    end)
    
    if success and result.data then
        local games = result.data
        table.sort(games, function(a, b)
            return (a.placeVisits or 0) > (b.placeVisits or 0)
        end)
        
        local topGames = {}
        for i = 1, math.min(3, #games) do
            table.insert(topGames, {
                name = games[i].name,
                placeId = games[i].id,
                visits = games[i].placeVisits or 0
            })
        end
        
        return topGames
    else
        return {}
    end
end

function PlayerDataService:GetPlayerGameServer(userId)
    local success, result = pcall(function()
        local response = game:HttpGet("https://presence.roblox.com/v1/presence/users", true, {
            ["userIds"] = {userId}
        })
        return HttpService:JSONDecode(response)
    end)
    
    if success and result.userPresences and #result.userPresences > 0 then
        local presence = result.userPresences[1]
        if presence.placeId and presence.gameInstanceId then
            return presence.placeId, presence.gameInstanceId
        end
    end
    
    return nil, nil
end

return PlayerDataService
