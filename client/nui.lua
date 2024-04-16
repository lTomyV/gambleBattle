Citizen.CreateThread(function()
    while display do
        Citizen.Wait(0)
        DisableControlAction(0, 1, display) -- LookLeftRight
        DisableControlAction(0, 2, display) -- LookUpDown
        DisableControlAction(0, 142, display) -- MeleeAttackAlternate
        DisableControlAction(0, 18, display) -- Enter
        DisableControlAction(0, 322, display) -- ESC
        DisableControlAction(0, 106, display) -- VehicleMouseControlOverride
    end
end)

--[[================================================================
====                             NUI STUFF
====                     NO TOCAR O VUELA A LA PUTA
================================================================]]--

local display = false

RegisterNetEvent('pvpBattleNUI:openUI')
AddEventHandler('pvpBattleNUI:openUI', function()
    SetDisplay(not display)
end)

RegisterNetEvent('pvpBattleNUI:createdGame')
AddEventHandler('pvpBattleNUI:createdGame', function(playerAmount, mapName, joinPrice)
    SendNUIMessage({
        type = "addNewGame",
        mapName = string.upper(mapName),
        joinCost = joinPrice,
        players = playerAmount,
        reward = joinPrice*playerAmount,
    })
end)
RegisterNetEvent('pvpBattleNUI:task')
AddEventHandler('pvpBattleNUI:task', function()
    TriggerServerEvent("core_credits:progressTask", "battle", 1)
end)
RegisterNetEvent('pvpBattleNUI:removeGame')
AddEventHandler('pvpBattleNUI:removeGame', function(mapName)
    SendNUIMessage({
        type = "removeGame",
        mapName = string.upper(mapName),
    })
end)

RegisterNetEvent('pvpBattleNUI:updateQueue')
AddEventHandler('pvpBattleNUI:updateQueue', function(mapName, queueSize, gameSize)
    if queueSize == gameSize then
        SendNUIMessage({
            type = "updateQueueAndHideButton",
            mapName = string.upper(mapName),
            queueStr = queueSize.."/"..gameSize,
        })
    else
        SendNUIMessage({
            type = "updateQueue",
            mapName = string.upper(mapName),
            queueStr = queueSize.."/"..gameSize,
        })
    end
end)

RegisterNetEvent('pvpBattleNUI:updateMyButton')
AddEventHandler('pvpBattleNUI:updateMyButton', function(mapName, status)
    SendNUIMessage({
        type = "updateMyButton",
        mapName = string.upper(mapName),
        status = status,
    })
end)

RegisterNetEvent('pvpBattleNUI:gameStarted')
AddEventHandler('pvpBattleNUI:gameStarted', function(mapName)
    SendNUIMessage({
        type = "gameStarted",
        mapName = string.upper(mapName),
    })
end)

-- This is used to close the ui
RegisterNUICallback("exit", function(data, cb)
    SetDisplay(false)
    cb()
end)

-- this cb is used as the main route to transfer data back 
-- and also where we hanld the data sent from js
RegisterNUICallback("main", function(data, cb)
    mapName = string.lower(data.map)
    maxSize = tonumber(data.maxSize)
    joinPrice = tonumber(data.joinPrice)
    SetDisplay(false)

    TriggerServerEvent('pvpBattle:buttonPressed', string.lower(mapName), maxSize, joinPrice)

    cb()
end)

RegisterNUICallback("error", function(data, cb)
    chat(data.error, {255,0,0})
    SetDisplay(false)
    cb()
end)

function SetDisplay(bool)
    display = bool
    SetNuiFocus(bool, bool)
    SendNUIMessage({
        type = "ui",
        status = bool,
    })
end

function GetMyQueueMapName()
    for map, mapName in pairs(Config.Maps) do
        for i, playerInQueue in ipairs(map.queue) do
            if playerInQueue == GetPlayerServerId(PlayerId()) then
                return mapName
            end
        end
    end
    return nil
end

function inQueue()
    for mapName, map in pairs(Config.Maps) do
        print("Checking if player is in queue for map: " ..mapName)
        for i, playerInQueue in ipairs(map.queue) do
            print("Player in queue: " ..playerInQueue)
            print("Source: " ..GetPlayerServerId(PlayerId()))
            if tonumber(playerInQueue) == tonumber(GetPlayerServerId(PlayerId())) then
                print("Players are the same")
                return true
            end
        end
    end
    return false
end