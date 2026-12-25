-- Place this Script in ServerScriptService.
-- Publish the experience and enable Studio access to API services to use DataStores in Studio.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

remote.OnServerInvoke = function(player, action, encodedAppearance)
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

    if action ~= "Save" or type(encodedAppearance) ~= "string" or #encodedAppearance > MAX_JSON_BYTES then
        return false
    end

    local decodeOk, decoded = pcall(function()
        return HttpService:JSONDecode(encodedAppearance)
    end)
    if not decodeOk or type(decoded) ~= "table" then
        return false
    end

    local now = os.clock()
    if now - (lastSaveAt[player] or 0) < SAVE_COOLDOWN then
        return false
    end
    lastSaveAt[player] = now

    local saveOk, saveError = pcall(function()
        appearanceStore:UpdateAsync(key, function()
            return encodedAppearance
        end)
    end)

    if not saveOk then
        warn("[MegaPanel] DataStore save failed for user " .. key .. ": " .. tostring(saveError))
        return false
    end

    return true
end

game:GetService("Players").PlayerRemoving:Connect(function(player)
    lastSaveAt[player] = nil
end)
