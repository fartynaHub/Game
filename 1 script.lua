-- ServerScriptService/PlayerDataService
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local PlayerDataService = {}

-- Функция для получения userId по имени игрока
function PlayerDataService:GetUserIdByUsername(username)
    local success, result = pcall(function()
        return game:GetService("HttpService"):JSONDecode(
            game:HttpGet("https://api.roblox.com/users/get-by-username?username=" .. username)
        )
    end)
    
    if success and result.Id then
        return result.Id
    else
        return nil
    end
end

-- Функция для получения игровой статистики
function PlayerDataService:GetPlayerGameStats(userId)
    local success, result = pcall(function()
        return HttpService:JSONDecode(
            game:HttpGet("https://games.roblox.com/v2/users/" .. userId .. "/games?accessFilter=2&limit=50&sortOrder=Desc")
        )
    end)
    
    if success and result.data then
        -- Сортируем игры по времени игры (если доступно)
        local games = result.data
        table.sort(games, function(a, b)
            return (a.placeVisits or 0) > (b.placeVisits or 0)
        end)
        
        -- Возвращаем топ-3 игры
        local topGames = {}
        for i = 1, math.min(3, #games) do
            table.insert(topGames, {
                name = games[i].name,
                placeId = games[i].rootPlaceId,
                visits = games[i].placeVisits or 0
            })
        end
        
        return topGames
    else
        return {}
    end
end

-- Функция для получения текущего игрового сервера
function PlayerDataService:GetPlayerGameServer(userId, placeId)
    local success, result = pcall(function()
        return HttpService:JSONDecode(
            game:HttpGet("https://api.roblox.com/users/" .. userId .. "/onlinestatus/")
        )
    end)
    
    if success and result and result.GameId then
        return result.GameId
    end
    
    return nil
end

return PlayerDataService
