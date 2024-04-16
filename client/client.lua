Citizen.CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/createpvp', 'Create a PvP battle', {
        { name="<MaxPlayers>", help="How many players can join the game" },
        { name="<MapName>", help="Available maps: "},
        { name="<JoinPrice>", help="Price to join the game"}
    })

    TriggerEvent('chat:addSuggestion', '/opengames', 'Shows available PvP parties', {})
end)


RegisterNetEvent('pvpBattle:enteredMap')
AddEventHandler('pvpBattle:enteredMap', function(spawnPoint)
    
    -- Teleport player into the map spawn point i
    local playerPed = PlayerPedId()
    SetEntityCoords(playerPed, spawnPoint.x, spawnPoint.y, spawnPoint.z, true)
    FreezeEntityPosition(playerPed, true)
    SetPedArmour(playerPed, 100);

    PlaySoundFrontend(-1, 'Turn', 'DLC_HEIST_HACKING_SNAKE_SOUNDS')
    showScaleform("VenuxzDM Battles", "3 Seconds", 1)
    Citizen.Wait(500)
    PlaySoundFrontend(-1, 'Turn', 'DLC_HEIST_HACKING_SNAKE_SOUNDS')
    showScaleform("VenuxzDM Battles", "2 Seconds", 1)
    Citizen.Wait(500)
    PlaySoundFrontend(-1, 'Turn', 'DLC_HEIST_HACKING_SNAKE_SOUNDS')
    showScaleform("VenuxzDM Battles", "1 Seconds", 1)
    Citizen.Wait(500)
    PlaySoundFrontend(-1, 'Turn', 'DLC_HEIST_HACKING_SNAKE_SOUNDS')
    showScaleform("VenuxzDM Battles", "Game Started", 1)

    FreezeEntityPosition(playerPed,false)
end)

function showScaleform(title, desc, sec)
    function Initialize(scaleform)
        local scaleform = RequestScaleformMovie(scaleform)

        while not HasScaleformMovieLoaded(scaleform) do
            Citizen.Wait(0)
        end
        PushScaleformMovieFunction(scaleform, "SHOW_SHARD_WASTED_MP_MESSAGE")
        PushScaleformMovieFunctionParameterString(title)
        PushScaleformMovieFunctionParameterString(desc)
        PopScaleformMovieFunctionVoid()
        return scaleform
    end
    scaleform = Initialize("mp_big_message_freemode")
    while sec > 0 do
        sec = sec - 0.02
        Citizen.Wait(0)
        DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)
    end
    SetScaleformMovieAsNoLongerNeeded(scaleform)
end