Config = {}

-- Config.miniumJoinPrice = 200000 -- This should be higher than 0 always, at least 1
-- Config.maximumJoinPrice = 2500000 -- This should be higher than miniumJoinPrice
Config.miniumJoinPrice = 250000
Config.maximumJoinPrice = 2000000
Config.respawnPoint = vector3(242.1308, -765.9151, 30.7748) -- Players that are in games and die will respawn in this location

--================================ Maps ================================

Config.Maps = {
    miniarena = {
        spawnPoints = {
            {x = 1082.8219, y = 3038.5056, z = 41.1548}, -- TP 1
            {x = 1069.7926, y = 3047.8208, z = 41.1917}, -- TP 2
            {x = 1063.3302, y = 3031.3586, z = 41.1228}, -- TP 3
            {x = 1087.7626, y = 3006.9521, z = 41.1917}, -- TP 4
            {x = 1088.4177, y = 3054.9216, z = 41.1962}, -- TP 5
            {x = 1058.5491, y = 3078.4441, z = 41.1632}, -- TP 6
            {x = 1071.7418, y = 3066.0876, z = 43.9407}, -- TP 7
            {x = 1081.5404, y = 3024.9490, z = 43.9641} -- TP 8
        },
        queue = {},
        players = {},
    },
}
