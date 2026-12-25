local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local store = DataStoreService:GetDataStore("MegaPanelAppearance_v1")
local remoteFolder = ReplicatedStorage:FindFirstChild("MegaPanelSettings")
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = "MegaPanelSettings"
    remoteFolder.Parent = ReplicatedStorage
end

local loadRemote = remoteFolder:FindFirstChild("LoadAppearance")
if not loadRemote then
    loadRemote = Instance.new("RemoteFunction")
    loadRemote.Name = "LoadAppearance"
    loadRemote.Parent = remoteFolder
end

local saveRemote = remoteFolder:FindFirstChild("SaveAppearance")
if not saveRemote then
    saveRemote = Instance.new("RemoteEvent")
    saveRemote.Name = "SaveAppearance"
    saveRemote.Parent = remoteFolder
end

local cachedSettings = {}
local lastSaveAt = {}

local validThemes = {
    Cosmic = true,
    Arctic = true,
    Toxic = true,
    Violet = true,
    Crimson = true,
    Sunset = true,
    Emerald = true,
}
local validCorners = {Sharp = true, Soft = true, Round = true, Pill = true}
local validSpeeds = {Fast = true, Normal = true, Smooth = true}
local validBackgrounds = {Solid = true, Glass = true, Airy = true}
local validScales = {[0.9] = true, [1] = true, [1.1] = true}

local function finiteNumber(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function cleanColor(value)
    if type(value) ~= "table"
        or not finiteNumber(value.R)
        or not finiteNumber(value.G)
        or not finiteNumber(value.B) then
        return nil
    end
    return {
        R = math.clamp(value.R, 0, 1),
        G = math.clamp(value.G, 0, 1),
        B = math.clamp(value.B, 0, 1),
    }
end

local function cleanSettings(value)
    if type(value) ~= "table" then
        return nil
    end
    local cleaned = {}
    if validThemes[value.ThemeName] then
        cleaned.ThemeName = value.ThemeName
    end
    if type(value.AccentName) == "string" and #value.AccentName <= 24 then
        cleaned.AccentName = value.AccentName
    end
    cleaned.AccentColor = cleanColor(value.AccentColor)
    cleaned.AccentHover = cleanColor(value.AccentHover)
    if type(value.ShowStuds) == "boolean" then cleaned.ShowStuds = value.ShowStuds end
    if validCorners[value.CornerStyle] then cleaned.CornerStyle = value.CornerStyle end
    if type(value.ShowBorders) == "boolean" then cleaned.ShowBorders = value.ShowBorders end
    if type(value.GradientEnabled) == "boolean" then cleaned.GradientEnabled = value.GradientEnabled end
    if finiteNumber(value.TextScale) and validScales[value.TextScale] then cleaned.TextScale = value.TextScale end
    if validSpeeds[value.AnimationSpeed] then cleaned.AnimationSpeed = value.AnimationSpeed end
    if validBackgrounds[value.BackgroundMode] then cleaned.BackgroundMode = value.BackgroundMode end
    return cleaned
end

local function savePlayerSettings(player)
    local settings = cachedSettings[player]
    if not settings then
        return true
    end
    local key = "user_" .. tostring(player.UserId)
    local ok, err = pcall(function()
        store:SetAsync(key, settings)
    end)
    if not ok then
        warn("[MegaPanelSettings] Save failed for user " .. tostring(player.UserId) .. ": " .. tostring(err))
    end
    return ok
end

loadRemote.OnServerInvoke = function(player)
    local key = "user_" .. tostring(player.UserId)
    local ok, value = pcall(function()
        return store:GetAsync(key)
    end)
    if not ok then
        warn("[MegaPanelSettings] Load failed for user " .. tostring(player.UserId) .. ": " .. tostring(value))
        return nil
    end
    local cleaned = cleanSettings(value)
    if cleaned then
        cachedSettings[player] = cleaned
    end
    return cleaned
end

saveRemote.OnServerEvent:Connect(function(player, value)
    local now = os.clock()
    if now - (lastSaveAt[player] or 0) < 1 then
        return
    end
    lastSaveAt[player] = now

    local cleaned = cleanSettings(value)
    if not cleaned then
        return
    end
    cachedSettings[player] = cleaned
    task.spawn(savePlayerSettings, player)
end)

Players.PlayerRemoving:Connect(function(player)
    savePlayerSettings(player)
    cachedSettings[player] = nil
    lastSaveAt[player] = nil
end)

task.spawn(function()
    while task.wait(60) do
        for player in pairs(cachedSettings) do
            if player.Parent == Players then
                savePlayerSettings(player)
            end
        end
    end
end)

game:BindToClose(function()
    for player in pairs(cachedSettings) do
        savePlayerSettings(player)
    end
end)
