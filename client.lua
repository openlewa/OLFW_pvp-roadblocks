local lastSpawnAt = 0
local spawned = {}

local function clearRoadblock()
    for i = 1, #spawned do
        if DoesEntityExist(spawned[i]) then
            DeleteEntity(spawned[i])
        end
    end
    spawned = {}
end

local function spawnRoadblock()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local rad = math.rad(heading)
    local x = coords.x + math.sin(rad) * -55.0
    local y = coords.y + math.cos(rad) * 55.0
    local found, nodePos, nodeHeading = GetClosestVehicleNodeWithHeading(x, y, coords.z, 1, 3.0, 0)
    if not found then
        return
    end

    local vehicleModel = joaat('police')
    local pedModel = joaat('s_m_y_cop_01')
    RequestModel(vehicleModel)
    RequestModel(pedModel)
    local timeout = GetGameTimer() + 4000
    while (not HasModelLoaded(vehicleModel) or not HasModelLoaded(pedModel)) and GetGameTimer() < timeout do
        Wait(0)
    end
    if not HasModelLoaded(vehicleModel) or not HasModelLoaded(pedModel) then
        return
    end

    clearRoadblock()
    local vehicle = CreateVehicle(vehicleModel, nodePos.x, nodePos.y, nodePos.z, nodeHeading + 90.0, true, true)
    SetVehicleSiren(vehicle, true)
    local cop = CreatePedInsideVehicle(vehicle, 6, pedModel, -1, true, true)
    TaskCombatPed(cop, ped, 0, 16)
    spawned[1] = vehicle
    spawned[2] = cop
    SetModelAsNoLongerNeeded(vehicleModel)
    SetModelAsNoLongerNeeded(pedModel)
end

CreateThread(function()
    while true do
        local stars = GetPlayerWantedLevel(PlayerId())
        if stars >= 3 then
            local now = GetGameTimer()
            if now - lastSpawnAt >= 45000 then
                lastSpawnAt = now
                spawnRoadblock()
            end
            Wait(1000)
        else
            if #spawned > 0 then
                clearRoadblock()
            end
            Wait(1500)
        end
    end
end)
