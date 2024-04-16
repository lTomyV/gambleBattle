--================================ Events ================================
RegisterServerEvent('pvpBattle:createGame')
AddEventHandler('pvpBattle:createGame', function(creator, playerAmount, mapName, joinPrice)
    setMapAsActive(mapName)
    TriggerClientEvent('pvpBattleNUI:createdGame', -1, playerAmount, mapName, joinPrice)
    TriggerEvent('pvpBattle:joinQueue', creator, mapName, playerAmount, joinPrice)
    TriggerClientEvent('pvpBattleNUI:updateMyButton', creator, string.upper(mapName), true)
    TriggerEvent('pvpBattle:monitorGame', mapName, playerAmount, joinPrice)
end)

RegisterServerEvent('pvpBattle:buttonPressed')
AddEventHandler('pvpBattle:buttonPressed', function(mapName, maxSize, joinPrice)
    local map = Config.Maps[mapName]
    local xPlayer = ESX.GetPlayerFromId(source)
    local playerBlackMoney = xPlayer.getAccount('black_money').money or 0
    
    if playerIsInSelectedMapQueue(source, mapName) then
        TriggerEvent('pvpBattle:leaveQueue', source, mapName, maxSize, joinPrice)
        TriggerClientEvent('pvpBattleNUI:updateMyButton', source, string.upper(mapName), false)
    elseif isPlayerInQueue(source) then
        TriggerClientEvent('esx:showNotification', source, 'You are already in a queue')
    elseif #map.queue >= maxSize then
        TriggerClientEvent('esx:showNotification', source, 'The queue is full, please try again later')
    -- elseif isPlayerInJail(source) then
    --     TriggerClientEvent('esx:showNotification', source, 'You cant join the open games queue while you are in jail')
    elseif playerBlackMoney > 1 then
        TriggerClientEvent('esx:showNotification', source, 'You cant join the open games queue while you are with black money')
    elseif (GetEntityHealth(GetPlayerPed(source)) < 25) then
        TriggerClientEvent("esx:showNotification", source, 'You cant join the open games queue while you are dead')
    else
        TriggerEvent('pvpBattle:joinQueue', source, mapName, maxSize, joinPrice)
        TriggerClientEvent('pvpBattleNUI:updateMyButton', source, string.upper(mapName), true)
    end
end)

RegisterServerEvent('pvpBattle:joinQueue')
AddEventHandler('pvpBattle:joinQueue', function(player, mapName, maxSize, joinPrice)
    local xPlayer = ESX.GetPlayerFromId(player)
    local map = Config.Maps[mapName]
    
    if (xPlayer.getAccount('black_money').money > 0) then
        return TriggerClientEvent("chatMessage", src, "^1Error: ^0אתה לא יכול להכנס לבטאל שאתה עם כסף שחור")
    end

    if (xPlayer.getMoney() >= joinPrice) then
        xPlayer.removeMoney(joinPrice)
        table.insert(map.queue, player)
        TriggerClientEvent('pvpBattleNUI:updateQueue', -1, mapName, #map.queue, maxSize)
        TriggerClientEvent('esx:showNotification', player, 'You joined the queue for '..mapName..' map for $'..joinPrice)
    elseif (xPlayer.getAccount('bank').money >= joinPrice) then
        xPlayer.removeAccountMoney('bank', joinPrice)
        table.insert(map.queue, player)
        TriggerClientEvent('pvpBattleNUI:updateQueue', -1, mapName, #map.queue, maxSize)
        TriggerClientEvent('esx:showNotification', player, 'You joined the queue for '..mapName..' map for $'..joinPrice)
    else
        TriggerClientEvent('esx:showNotification', player, 'You joined the queue for '..mapName..' map for $'..joinPrice)
    end
end)

RegisterServerEvent('pvpBattle:leaveQueue')
AddEventHandler('pvpBattle:leaveQueue', function(player, mapName, maxSize, price)
    local map = Config.Maps[mapName]
    local xPlayer = ESX.GetPlayerFromId(player)

    for i, playerInQueue in ipairs(map.queue) do
        if playerInQueue == player then
            table.remove(map.queue, i)
            xPlayer.addAccountMoney('bank', price)
            TriggerClientEvent('pvpBattleNUI:updateQueue', -1, mapName, #map.queue, maxSize)
            TriggerClientEvent('esx:showNotification', source, 'You left the queue for '..string.upper(mapName)..' map')
            break
        end
    end
end)

RegisterServerEvent('pvpBattle:monitorGame')
AddEventHandler('pvpBattle:monitorGame', function(mapName, gameSize, joinPrice)
    local map = Config.Maps[mapName]

    if #map.queue == 0 and #map.players == 0 then -- If there are no players in the queue or in the game, set the map as inactive and remove it from the ui
        setMapAsInactive(mapName)
        TriggerClientEvent('pvpBattleNUI:removeGame', -1, mapName)

        if checkIfMapIsClone(mapName) then
            Config.Maps[mapName] = nil
        end
        return
    elseif #map.queue >= gameSize then -- If there are enough players in the queue, start the game
        -- Game is not shown anymore on the ui
        TriggerClientEvent('pvpBattleNUI:removeGame', -1, mapName)    
        
        -- Create a loop for all players that are in the queue of this map to add them to the players list and remove them from the queue
        
        local spawnPoints = map.spawnPoints
        spawnPoints = shuffle(spawnPoints)

        local gameBucket = generateGameBucket()
        
        for i = 1, gameSize do
            table.insert(map.players, map.queue[1])
            table.remove(map.queue, 1)
            SetPlayerRoutingBucket(tonumber(map.players[i]), gameBucket)
            -- TriggerClientEvent('esx_ambulancejob:revive', map.players[i])

            local spawnPoint = spawnPoints[i]

            TriggerClientEvent('pvpBattle:enteredMap', spawnPoint)
            -- Citizen.Wait(100)
        end
        TriggerEvent('pvpBattle:monitorGame', mapName, gameSize, joinPrice)
        return
    elseif #map.players > 1 then -- If there are more than 1 player in the game, monitor the game
        print("In map: "..mapName.." there are "..#map.players.." players")
        Citizen.Wait(100)
        TriggerEvent('pvpBattle:monitorGame', mapName, gameSize, joinPrice)
        return
    elseif  #map.players == 1 then -- If there is only 1 player in the game, give him the prize and remove him from the players list
        print("Winner: "..map.players[1].."")
        setMapAsInactive(mapName)
        TriggerEvent('pvpBattle:givePrize', map.players[1], mapName, joinPrice*gameSize)
        TriggerClientEvent('pvpBattleNUI:task', map.players[1])    
        map.players = {}
        map.queue = {}

        if checkIfMapIsClone(mapName) then
            Config.Maps[mapName] = nil
        end
        return
    else
        Citizen.Wait(100)
        TriggerEvent('pvpBattle:monitorGame', mapName, gameSize, joinPrice)
        return
    end
end)

RegisterServerEvent('pvpBattle:givePrize')
AddEventHandler('pvpBattle:givePrize', function(player, map, prize)
    local xPlayer = ESX.GetPlayerFromId(player)
    xPlayer.addAccountMoney('bank', prize)
    SetPlayerRoutingBucket(player, 0)
    TriggerClientEvent('esx:showNotification', player, 'You won the game on '..string.upper(map)..' and earned $' ..prize.. '!')
    TriggerClientEvent('esx_ambulancejob:reviveAt', player, Config.respawnPoint)

    TriggerEvent('ranks-system:updatePlayerXP', player, 'winOpenGames')
    TriggerClientEvent('chat:addMessage', -1, {
        template = "<div style='font-size: calc(1.8vw / 1.77777);display: inline-block;line-height: calc((2.7vw / 1.77777) * 1.2); background-color: rgba(133, 147, 12, 0.5); border-radius: 7px;'><la style='padding: 5px;'><a style='padding: 5px;'>{0}</a></la></div>",
        args = { (  ' ^*' .. ' ^1[OPENGAMES] ^2'..GetPlayerName(player).. '^0 Won open games and got '..prize..'$') }
    })
end)

--================================ Event listeners ================================

-- If player disconnects check if he was in a queue or in a game and remove him from the list
AddEventHandler('playerDropped', function(reason)
    for mapName, map in pairs(Config.Maps) do
        for i, player in ipairs(map.players) do
            if player == source then
                table.remove(map.players, i)
            end
        end

        for i, player in ipairs(map.queue) do
            if player == source then
                table.remove(map.queue, i)
            end
        end
    end
end)

-- On player death if player is in a map.players remove him from the list
RegisterServerEvent('esx:onPlayerDeath')
AddEventHandler('esx:onPlayerDeath', function(data)
    if isPlayerInGame(source) then
        for mapName, map in pairs(Config.Maps) do
            for i, playerInGame in ipairs(map.players) do
                if playerInGame == source then
                    table.remove(map.players, i)
                    SetPlayerRoutingBucket(source, 0)
                    TriggerClientEvent('esx_ambulancejob:reviveAt', source, Config.respawnPoint)
                end
            end
        end
    end
end)

--================================ Open UI command ===================================
RegisterCommand('opengames', function(source, args)
    if not isPlayerInGame(source) then
        TriggerClientEvent('pvpBattleNUI:openUI', source)
    end
end)

--================================ Create Game coomand ================================
RegisterCommand('createpvp', function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isPlayerInGameOrQueue(source) then

        playerAmount = tonumber(args[1])
        mapName = args[2]
        joinPrice = tonumber(args[3])
        
        if mapExists(mapName) == false then
            TriggerClientEvent('esx:showNotification', source, 'The map you entered doesnt exists')
            return
        elseif playerAmount <= 1 or playerAmount > countMapSpawnPoints(mapName) then
            TriggerClientEvent('esx:showNotification', source, 'Player amount for this map must be between 2 and '..countMapSpawnPoints(mapName))
        elseif Config.miniumJoinPrice > tonumber(joinPrice) or tonumber(joinPrice) > Config.maximumJoinPrice then
            TriggerClientEvent('esx:showNotification', source, 'Join price must be between $' ..Config.miniumJoinPrice..' and $'..Config.maximumJoinPrice..'')
        elseif joinPrice >= xPlayer.getMoney() and joinPrice >= xPlayer.getAccount('bank').money then
            TriggerClientEvent('esx:showNotification', source, 'You dont have $' ..joinPrice.. ' in your bank or cash wallet')
        elseif isMapActive(mapName) == true then
            
            local oldMap, lastNumber = removeMapNameNumbers(mapName)
            local newMapName = oldMap..tonumber(lastNumber) + 1
            cloneMap(string.lower(oldMap), string.lower(newMapName))


            Citizen.Wait(500)

            TriggerEvent('pvpBattle:createGame', source, playerAmount, string.lower(newMapName), joinPrice)
            TriggerClientEvent('esx:showNotification', source, 'You created a game on '..string.upper(newMapName)..' for '..playerAmount..' players. The join price is $'..joinPrice..'')
        else
            TriggerEvent('pvpBattle:createGame', source, playerAmount, string.lower(mapName), joinPrice)
            TriggerClientEvent('esx:showNotification', source, 'You created a game on '..string.upper(mapName)..' for '..playerAmount..' players. The join price is $'..joinPrice..'')
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'You are already in a game or in a queue')
    end
end)

--================================ Maps ================================
local activeMaps = {} -- Interacts with functions: isMapActive, setMapAsActive

--================================ Funtions ================================

function isPlayerInJail(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local playerIdentifier = xPlayer.identifier

    MySQL.query('SELECT jail FROM users WHERE identifier = ?', {
        playerIdentifier
    }, function(result)
        if result[1] and result[1].jail ~= 0 then
            return true
        else
            return false
        end
    end)
end

function mapExists(mapName)
    for k, v in pairs(Config.Maps) do
        if k == string.lower(mapName) then
            return true
        end
    end
    return false
end

function countMapSpawnPoints(mapName)
    local count = 0
    for k, v in pairs(Config.Maps[string.lower(mapName)].spawnPoints) do
        count = count + 1
    end
    return count
end

function isMapActive(mapName)
    for k, v in pairs(activeMaps) do
        if v == string.lower(mapName) then
            return true
        end
    end
    return false
end

function setMapAsActive(mapName)
    table.insert(activeMaps, string.lower(mapName))
end

function setMapAsInactive(mapName)
    for k, v in pairs(activeMaps) do
        if v == string.lower(mapName) then
            table.remove(activeMaps, k)
        end
    end
end

function isPlayerInGameOrQueue(player)
    for mapName, map in pairs(Config.Maps) do
        for i, playerInGame in ipairs(map.players) do
            if playerInGame == player then
                return true
            end
        end

        for i, playerInQueue in ipairs(map.queue) do
            if playerInQueue == player then
                return true
            end
        end
    end
    return false
end

function isPlayerInQueue(player)
    for mapName, map in pairs(Config.Maps) do
        for i, playerInQueue in ipairs(map.queue) do
            if playerInQueue == player then
                return true
            end
        end
    end
    return false
end

function isPlayerInGame(player)
    for mapName, map in pairs(Config.Maps) do
        for i, playerInGame in ipairs(map.players) do
            if playerInGame == player then
                return true
            end
        end
    end
    return false
end

function playerIsInSelectedMapQueue(player, mapName)
    for i, playerInQueue in ipairs(Config.Maps[string.lower(mapName)].queue) do
        if playerInQueue == player then
            return true
        end
    end
    return false
end

function shuffle(t)
    local s = {}
    for i = 1, #t do s[i] = t[i] end
    for i = #t, 2, -1 do
        local j = math.random(i)
        s[i], s[j] = s[j], s[i]
    end
    return s
end

local gameBuckets = {}

function generateGameBucket()
    local bucket = math.random(5000, 10000)
    while gameBuckets[bucket] do
        bucket = math.random(5000, 10000)
    end
    gameBuckets[bucket] = true
    return bucket
end

function removeMapNameNumbers(mapName)
    local number = string.match(mapName, '%d+$') -- busca un número al final de la cadena
    if number then
        local length = string.len(number)
        local startIndex = string.len(mapName) - length + 1
        mapName = string.sub(mapName, 1, startIndex - 1)
        return mapName, number
    else
        return mapName, 1
    end
end

function cloneMap(origMap, newMapName)
    local oldMap = Config.Maps[origMap]

    local newMap = {}
    newMap.spawnPoints = oldMap.spawnPoints
    newMap.queue = {}
    newMap.players = {}

    Config.Maps[newMapName] = newMap
end

function checkIfMapIsClone(mapName)
    local number = string.match(mapName, '%d+$') -- busca un número al final de la cadena
    if number then
        return true
    else
        return false
    end
end