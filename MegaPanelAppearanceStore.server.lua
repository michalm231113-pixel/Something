-- Place this Script in ServerScriptService.
-- Publish the experience and enable Studio access to API services to use DataStores in Studio.
-- For live noclip testing, set player:SetAttribute("MegaPanelTester", true) from trusted server code.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DATASTORE_NAME = "MegaPanelAppearanceV1"
local REMOTE_NAME = "MegaPanelAppearanceStore"
local MAX_JSON_BYTES = 16 * 1024
local SAVE_COOLDOWN = 1.25

local appearanceStore = DataStoreService:GetDataStore(DATASTORE_NAME)
local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)

if remote and not remote:IsA("RemoteFunction") then
    error(REMOTE_NAME .. " already exists but is not a RemoteFunction")
end

if not remote then
    remote = Instance.new("RemoteFunction")
    remote.Name = REMOTE_NAME
    remote.Parent = ReplicatedStorage
end

local lastSaveAt = {}
local noclipEnabled = {}
local originalCanCollide = {}
local descendantConnections = {}
local characterConnections = {}

local function canUseNoclip(player)
    return RunService:IsStudio() or player:GetAttribute("MegaPanelTester") == true
end

local function setPartNocollide(player, instance)
    if not instance:IsA("BasePart") then
        return
    end

    local original = originalCanCollide[player]
    if not original then
        original = {}
        originalCanCollide[player] = original
    end
    if original[instance] == nil then
        original[instance] = instance.CanCollide
    end
    instance.CanCollide = false
end

local function applyNoclipToCharacter(player, character)
    if not noclipEnabled[player] or not character then
        return
    end

    for _, instance in ipairs(character:GetDescendants()) do
        setPartNocollide(player, instance)
    end

    if descendantConnections[player] then
        descendantConnections[player]:Disconnect()
    end
    descendantConnections[player] = character.DescendantAdded:Connect(function(instance)
        setPartNocollide(player, instance)
        for _, descendant in ipairs(instance:GetDescendants()) do
            setPartNocollide(player, descendant)
        end
    end)
end

local function stopNoclip(player)
    noclipEnabled[player] = nil
    if descendantConnections[player] then
        descendantConnections[player]:Disconnect()
        descendantConnections[player] = nil
    end

    local original = originalCanCollide[player]
    if original then
        for instance, canCollide in pairs(original) do
            if instance.Parent then
                instance.CanCollide = canCollide
            end
        end
    end
    originalCanCollide[player] = nil
end

local function startNoclip(player)
    if not canUseNoclip(player) then
        return false
    end
    noclipEnabled[player] = true
    if player.Character then
        applyNoclipToCharacter(player, player.Character)
    end
    return true
end

local function bindPlayer(player)
    if characterConnections[player] then
        characterConnections[player]:Disconnect()
    end
    characterConnections[player] = player.CharacterAdded:Connect(function(character)
        if noclipEnabled[player] then
            task.defer(applyNoclipToCharacter, player, character)
        end
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    bindPlayer(player)
end
Players.PlayerAdded:Connect(bindPlayer)

remote.OnServerInvoke = function(player, action, payload)
    local key = tostring(player.UserId)

    if action == "Load" then
        local ok, value = pcall(function()
            return appearanceStore:GetAsync(key)
        end)

        if not ok then
            warn("[MegaPanel] DataStore load failed for user " .. key .. ": " .. tostring(value))
            return nil
        end

        if type(value) == "string" and #value <= MAX_JSON_BYTES then
            local decodeOk, decoded = pcall(function()
                return HttpService:JSONDecode(value)
            end)
            if decodeOk and type(decoded) == "table" then
                return value
            end
        end

        return nil
    end

    if action == "Save" then
        if type(payload) ~= "string" or #payload > MAX_JSON_BYTES then
            return false
        end

        local decodeOk, decoded = pcall(function()
            return HttpService:JSONDecode(payload)
        end)
        if not decodeOk or type(decoded) ~= "table" then
            return false
        end

        local now = os.clock()
        local previousSaveAt = lastSaveAt[player]
        if previousSaveAt and now - previousSaveAt < SAVE_COOLDOWN then
            return false
        end
        lastSaveAt[player] = now

        local saveOk, saveError = pcall(function()
            appearanceStore:UpdateAsync(key, function()
                return payload
            end)
        end)

        if not saveOk then
            warn("[MegaPanel] DataStore save failed for user " .. key .. ": " .. tostring(saveError))
            return false
        end
        return true
    end

    if action == "SetNoclip" then
        if payload == true then
            return startNoclip(player)
        end
        if payload == false and canUseNoclip(player) then
            stopNoclip(player)
            return true
        end
        return false
    end

    return nil
end

Players.PlayerRemoving:Connect(function(player)
    stopNoclip(player)
    if characterConnections[player] then
        characterConnections[player]:Disconnect()
        characterConnections[player] = nil
    end
    lastSaveAt[player] = nil
end)
