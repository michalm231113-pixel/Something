local Panel = {}
-- Keep shared state and helper functions on one table to stay under Luau's local-register limit.
Panel.Players = game:GetService("Players")
Panel.UserInputService = game:GetService("UserInputService")
Panel.RunService = game:GetService("RunService")
Panel.TweenService = game:GetService("TweenService")
Panel.Lighting = game:GetService("Lighting")
Panel.ContextActionService = game:GetService("ContextActionService")
Panel.CollectionService = game:GetService("CollectionService")
Panel.ReplicatedStorage = game:GetService("ReplicatedStorage")
warn("[MegaPanel] Boot checkpoint 1: script started")
-- This panel is a client-side LocalScript.
if not Panel.RunService:IsClient() then
    warn("[MegaPanel] This file must run as a LocalScript on the client.")
    return
end

Panel.LocalPlayer = Panel.Players.LocalPlayer
if not Panel.LocalPlayer then
    warn("[MegaPanel] Players.LocalPlayer is unavailable. Put this LocalScript in StarterPlayerScripts.")
    return
end
warn("[MegaPanel] Boot checkpoint 2: LocalPlayer found")

Panel.PlayerGui = Panel.LocalPlayer:WaitForChild("PlayerGui", 10)
if not Panel.PlayerGui then
    warn("[MegaPanel] PlayerGui did not become available within 10 seconds.")
    return
end
warn("[MegaPanel] Boot checkpoint 3: PlayerGui found")
Panel.bootGui = Instance.new("ScreenGui")
Panel.bootGui.Name = "MegaPanelBootDiagnostics"
Panel.bootGui.ResetOnSpawn = false
Panel.bootGui.IgnoreGuiInset = true
Panel.bootGui.DisplayOrder = 2147483647
Panel.bootFrame = Instance.new("Frame")
Panel.bootFrame.Name = "Status"
Panel.bootFrame.Size = UDim2.fromOffset(430, 52)
Panel.bootFrame.Position = UDim2.fromOffset(12, 12)
Panel.bootFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
Panel.bootFrame.BorderSizePixel = 0
Panel.bootFrame.ZIndex = 1000
Panel.bootFrame.Parent = Panel.bootGui
Panel.bootLabel = Instance.new("TextLabel")
Panel.bootLabel.Size = UDim2.new(1, -20, 1, -12)
Panel.bootLabel.Position = UDim2.fromOffset(10, 6)
Panel.bootLabel.BackgroundTransparency = 1
Panel.bootLabel.Text = "MEGA PANEL: INITIALIZING..."
Panel.bootLabel.TextColor3 = Color3.fromRGB(255, 170, 60)
Panel.bootLabel.TextSize = 14
Panel.bootLabel.Font = Enum.Font.GothamBold
Panel.bootLabel.TextXAlignment = Enum.TextXAlignment.Left
Panel.bootLabel.TextWrapped = true
Panel.bootLabel.ZIndex = 1001
Panel.bootLabel.Parent = Panel.bootFrame
Panel.bootGui.Parent = Panel.PlayerGui
warn("[MegaPanel] Diagnostic bootstrap UI is visible.")

Panel.initialize = function()
    Panel.milion = 1000000
    Panel.CONFIG = {
        UI = {
            DisplayOrder = 2147483647,
            MainSize = Vector2.new(250, 590),
            LocalSize = Vector2.new(315, 555),
            PlayerTPSize = Vector2.new(235, 325),
            MainPosition = UDim2.fromOffset(20, 140),
            LocalPosition = UDim2.fromOffset(544, 120),
            PlayerTPPosition = UDim2.fromOffset(544, 150),
            CornerRadius = 10,
            ButtonCornerRadius = 8,
            Orange = Color3.fromRGB(217, 95, 2),
            OrangeHover = Color3.fromRGB(242, 119, 25),
            Dark = Color3.fromRGB(6, 6, 8),
            Darker = Color3.fromRGB(0, 0, 0),
            Panel = Color3.fromRGB(8, 8, 10),
            Panel2 = Color3.fromRGB(17, 17, 20),
            Button = Color3.fromRGB(92, 92, 92),
            ButtonHover = Color3.fromRGB(112, 112, 112),
            Stud = Color3.fromRGB(112, 116, 124),
            White = Color3.fromRGB(245, 245, 245),
            Gray = Color3.fromRGB(205, 205, 205),
            Green = Color3.fromRGB(60, 220, 110),
            Red = Color3.fromRGB(235, 70, 70),
            Yellow = Color3.fromRGB(255, 225, 60),
            BlueGray = Color3.fromRGB(95, 105, 115),
        },
        WalkSpeed = {
            DefaultCustom = 50,
            Min = 1,
            Max = Panel.milion,
        },
        JumpPower = {
            DefaultCustom = 50,
            Min = 0,
            Max = Panel.milion,
        },
        Fly = {
            DefaultSpeed = 100,
            MinSpeed = 10,
            MaxSpeed = Panel.milion,
        },
        Aimbot = {
            Smoothness = 1,
            UseFOV = true,
            ShowFOV = true,
            FOVRadius = 190,
            TargetPriority = "SCREEN",
            RequireLineOfSight = true,
            TargetFolder = "AimTrainingTargets",
            TargetTag = "AimTrainingTarget",
            MaxDistance = 1500,
            MinSmoothness = 0.05,
            MaxSmoothness = 1,
            SmoothnessStep = 0.05,
            MinFOVRadius = 80,
            MaxFOVRadius = 420,
            FOVStep = 20,
        },
        Highlight = {
            FillTransparency = 0.55,
            OutlineTransparency = 0,
            RefreshInterval = 0.25,
            InfoRefreshInterval = 0.10,
            BillboardSize = Vector2.new(250, 54),
            StudsOffset = Vector3.new(0, 3.45, 0),
        },
        FullBright = {
            RefreshInterval = 0.35,
        },
        Noclip = {
            RefreshInterval = 0.08,
        },
        AntiAFK = {
            ClickDelay = 0.15,
        },
        Character = {
            PartTimeout = 10,
        },
        FeatureKeys = {
            ToggleGui = Enum.KeyCode.F1,
            Fly = Enum.KeyCode.F,
            Freecam = Enum.KeyCode.O,
            InfiniteJump = Enum.KeyCode.Z,
            Noclip = Enum.KeyCode.T,
            Aimbot = Enum.KeyCode.X,
            AutoShoot = Enum.KeyCode.B,
            NextTarget = Enum.KeyCode.C,
            AimbotSettings = Enum.KeyCode.RightAlt,
            Highlight = Enum.KeyCode.H,
            AntiAFK = Enum.KeyCode.K,
            FullBright = Enum.KeyCode.J,
            ClickTP = Enum.KeyCode.L,
            PlayerTP = Enum.KeyCode.V,
            LocalPlayer = Enum.KeyCode.Y,
        },
    }
    Panel.safeCall = function(label, callback, ...)
        local ok, result = pcall(callback, ...)
        if not ok then
            warn("[MegaPanel V13] " .. tostring(label) .. " failed:", result)
            return nil
        end
        return result
    end
    Panel.state = {
        InfiniteJump = false,
        Flying = false,
        Freecam = false,
        FreecamSpeed = 50,
        Noclip = false,
        Aimbot = false,
        AutoShoot = false,
        Highlight = true,
        FullBright = false,
        ClickTP = false,
        AntiAFK = false,
        WalkSpeedEnabled = false,
        JumpPowerEnabled = false,
        WalkSpeed = Panel.CONFIG.WalkSpeed.DefaultCustom,
        JumpPower = Panel.CONFIG.JumpPower.DefaultCustom,
        FlySpeed = Panel.CONFIG.Fly.DefaultSpeed,
        TargetIndex = 1,
        CurrentTarget = nil,
    }
    Panel.Character = nil
    Panel.Humanoid = nil
    Panel.HumanoidRootPart = nil
    Panel.gameWalkSpeed = 16
    Panel.gameJumpPower = 50
    Panel.gameUseJumpPower = true
    Panel.humanoidDiedConnection = nil
    Panel.walkSpeedChangedConnection = nil
    Panel.jumpPowerChangedConnection = nil
    Panel.Connections = {}
    Panel.PlayerConnections = {}
    Panel.InstanceConnections = {}
    Panel.ActionNames = {}
    Panel.destroyed = false
    Panel.shutdownFunction = nil
    Panel.addConnection = function(connection)
        if connection then
            table.insert(Panel.Connections, connection)
        end
        return connection
    end
    Panel.disconnectConnection = function(connection)
        if not connection then
            return
        end

        if connection.Connected then
            connection:Disconnect()
        end

        for index = #Panel.Connections, 1, -1 do
            if Panel.Connections[index] == connection then
                table.remove(Panel.Connections, index)
            end
        end
    end
    Panel.addInstanceConnection = function(instance, connection)
        if not instance or not connection then
            return connection
        end

        local instanceList = Panel.InstanceConnections[instance]
        if not instanceList then
            instanceList = {}
            Panel.InstanceConnections[instance] = instanceList
        end

        table.insert(instanceList, connection)
        return Panel.addConnection(connection)
    end
    Panel.disconnectInstanceConnections = function(instance)
        local instanceList = Panel.InstanceConnections[instance]
        if not instanceList then
            return
        end

        for index = #instanceList, 1, -1 do
            Panel.disconnectConnection(instanceList[index])
        end

        Panel.InstanceConnections[instance] = nil
    end
    Panel.addPlayerConnection = function(player, connection)
        if not player or not connection then
            return connection
        end

        local playerList = Panel.PlayerConnections[player]
        if not playerList then
            playerList = {}
            Panel.PlayerConnections[player] = playerList
        end

        table.insert(playerList, connection)
        return Panel.addConnection(connection)
    end
    Panel.disconnectPlayerConnections = function(player)
        local playerList = Panel.PlayerConnections[player]
        if not playerList then
            return
        end

        for index = #playerList, 1, -1 do
            Panel.disconnectConnection(playerList[index])
        end

        Panel.PlayerConnections[player] = nil
    end
    Panel.cleanupConnections = function()
        while #Panel.Connections > 0 do
            local connection = table.remove(Panel.Connections)
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end

        table.clear(Panel.PlayerConnections)
        table.clear(Panel.InstanceConnections)
    end
    Panel.existingShutdownFunction = Panel.PlayerGui:FindFirstChild("MegaPanelV13_Shutdown")
    if Panel.existingShutdownFunction then
        if Panel.existingShutdownFunction:IsA("BindableFunction") then
            Panel.safeCall("cleanup previous panel instance", function()
                Panel.existingShutdownFunction:Invoke()
            end)
        end
        if Panel.existingShutdownFunction.Parent then
            Panel.existingShutdownFunction:Destroy()
        end
    end
    Panel.RunService:UnbindFromRenderStep("MegaPanelV13_Render")
    for _, actionName in ipairs({
        "MegaPanelV13_ToggleGui",
        "MegaPanelV13_Fly",
        "MegaPanelV13_InfiniteJump",
        "MegaPanelV13_Noclip",
        "MegaPanelV13_Aimbot",
        "MegaPanelV13_NextTarget",
        "MegaPanelV13_Highlight",
        "MegaPanelV13_AFKAlert",
        "MegaPanelV13_FullBright",
        "MegaPanelV13_ClickTP",
        "MegaPanelV13_PlayerTP",
        "MegaPanelV13_LocalPlayer",
        "MegaPanelV14_AimLab",
        "MegaPanelV14_AutoShoot",
    }) do
        Panel.ContextActionService:UnbindAction(actionName)
    end
    Panel.existingGui = Panel.PlayerGui:FindFirstChild("MegaPanelV13")
    if Panel.existingGui then
        Panel.safeCall("destroy old GUI", function()
            Panel.existingGui:Destroy()
        end)
    end
    Panel.addCorner = function(instance, radius)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius or Panel.CONFIG.UI.CornerRadius)
        corner.Parent = instance
        return corner
    end
    Panel.addStroke = function(instance, color, transparency, thickness)
        local stroke = Instance.new("UIStroke")
        stroke.Color = color or Color3.new(1, 1, 1)
        stroke.Transparency = transparency or 0
        stroke.Thickness = thickness or 1
        stroke.Parent = instance
        return stroke
    end
    Panel.addPadding = function(instance, left, right, top, bottom)
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, left or 0)
        padding.PaddingRight = UDim.new(0, right or 0)
        padding.PaddingTop = UDim.new(0, top or 0)
        padding.PaddingBottom = UDim.new(0, bottom or 0)
        padding.Parent = instance
        return padding
    end
    Panel.getKeyDisplay = function(keyCode)
        local display = Panel.safeCall("get key display", function()
            return Panel.UserInputService:GetStringForKeyCode(keyCode)
        end)
        if display and display ~= "" then
            return string.upper(display)
        end
        local raw = tostring(keyCode):gsub("Enum.KeyCode.", "")
        return string.upper(raw)
    end
    Panel.applySciFiSurface = function(frame)
        frame.BackgroundColor3 = Panel.CONFIG.UI.Dark
        frame.BackgroundTransparency = 0.04
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        local gradient = Instance.new("UIGradient")
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 32)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(5, 5, 7)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 21)),
        })
        gradient.Rotation = 38
        gradient.Parent = frame
        Panel.addStroke(frame, Color3.fromRGB(255, 255, 255), 0.12, 1.25)
        local width = math.max(frame.Size.X.Offset, 180)
        local height = math.max(frame.Size.Y.Offset, 100)
        local spacing = 36
        for y = 12, height - 12, spacing do
            for x = 12, width - 12, spacing do
                local stud = Instance.new("Frame")
                stud.Name = "ClassicStud"
                stud.Size = UDim2.fromOffset(6, 6)
                stud.Position = UDim2.fromOffset(x, y)
                stud.BackgroundColor3 = Panel.CONFIG.UI.Stud
                stud.BackgroundTransparency = 0.91
                stud.BorderSizePixel = 0
                stud.ZIndex = frame.ZIndex
                stud.Parent = frame
                Panel.addCorner(stud, 3)
                Panel.addStroke(stud, Color3.fromRGB(255, 255, 255), 0.92, 1)
            end
        end
    end
    Panel.gui = Instance.new("ScreenGui")
    Panel.gui.Name = "MegaPanelV13"
    Panel.gui.ResetOnSpawn = false
    Panel.gui.IgnoreGuiInset = true
    Panel.gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    Panel.gui.DisplayOrder = Panel.CONFIG.UI.DisplayOrder
    Panel.gui.Enabled = true
    Panel.gui.Parent = Panel.PlayerGui
    warn("[MegaPanel] Boot checkpoint 4: ScreenGui parented to PlayerGui")
    Panel.mainFrame = Instance.new("Frame")
    Panel.mainFrame.Name = "MainPanel"
    Panel.mainFrame.Size = UDim2.fromOffset(Panel.CONFIG.UI.MainSize.X, Panel.CONFIG.UI.MainSize.Y)
    Panel.mainFrame.Position = Panel.CONFIG.UI.MainPosition
    Panel.mainFrame.BackgroundColor3 = Panel.CONFIG.UI.Panel
    Panel.mainFrame.BorderSizePixel = 0
    Panel.mainFrame.ZIndex = 1000
    Panel.mainFrame.Visible = true
    Panel.mainFrame.Parent = Panel.gui
    warn("[MegaPanel] Boot checkpoint 5: main frame parented; panel should be visible")
    Panel.addCorner(Panel.mainFrame, Panel.CONFIG.UI.CornerRadius)
    Panel.applySciFiSurface(Panel.mainFrame)
    Panel.title = Instance.new("TextLabel")
    Panel.title.Name = "Title"
    Panel.title.Size = UDim2.new(1, -54, 0, 26)
    Panel.title.Position = UDim2.fromOffset(12, 6)
    Panel.title.BackgroundTransparency = 1
    Panel.title.Text = "MEGA PANEL V14"
    Panel.title.TextColor3 = Color3.fromRGB(217, 95, 2)
    Panel.title.TextSize = 18
    Panel.title.Font = Enum.Font.GothamBold
    Panel.title.TextXAlignment = Enum.TextXAlignment.Left
    Panel.title.ZIndex = 1001
    Panel.title.Parent = Panel.mainFrame
    Panel.versionLabel = Instance.new("TextLabel")
    Panel.versionLabel.Name = "VersionLabel"
    Panel.versionLabel.Size = UDim2.new(1, -24, 0, 14)
    Panel.versionLabel.Position = UDim2.fromOffset(12, 32)
    Panel.versionLabel.BackgroundTransparency = 1
    Panel.versionLabel.Text = "COSMIC • V14 • LOCAL"
    Panel.versionLabel.TextColor3 = Panel.CONFIG.UI.Gray
    Panel.versionLabel.TextSize = 9
    Panel.versionLabel.Font = Enum.Font.Gotham
    Panel.versionLabel.TextXAlignment = Enum.TextXAlignment.Left
    Panel.versionLabel.ZIndex = 1001
    Panel.versionLabel.Parent = Panel.mainFrame
    Panel.closeButton = Instance.new("TextButton")
    Panel.closeButton.Name = "Close"
    Panel.closeButton.Size = UDim2.fromOffset(32, 32)
    Panel.closeButton.Position = UDim2.new(1, -42, 0, 8)
    Panel.closeButton.BackgroundColor3 = Panel.CONFIG.UI.Button
    Panel.closeButton.Text = "X"
    Panel.closeButton.TextColor3 = Color3.new(1, 1, 1)
    Panel.closeButton.TextSize = 16
    Panel.closeButton.Font = Enum.Font.GothamBold
    Panel.closeButton.AutoButtonColor = false
    Panel.closeButton.ZIndex = 1005
    Panel.closeButton.Parent = Panel.mainFrame
    Panel.addCorner(Panel.closeButton, 7)
    Panel.addStroke(Panel.closeButton, Color3.fromRGB(255, 255, 255), 0.42, 1)
    Panel.targetStatus = Instance.new("TextLabel")
    Panel.targetStatus.Name = "TargetStatus"
    Panel.targetStatus.Size = UDim2.new(1, -24, 0, 22)
    Panel.targetStatus.Position = UDim2.fromOffset(12, 51)
    Panel.targetStatus.BackgroundColor3 = Panel.CONFIG.UI.Darker
    Panel.targetStatus.Text = "TARGET: NONE"
    Panel.targetStatus.TextColor3 = Panel.CONFIG.UI.Gray
    Panel.targetStatus.TextSize = 10
    Panel.targetStatus.Font = Enum.Font.GothamBold
    Panel.targetStatus.TextXAlignment = Enum.TextXAlignment.Left
    Panel.targetStatus.ZIndex = 1001
    Panel.targetStatus.Parent = Panel.mainFrame
    Panel.addCorner(Panel.targetStatus, 7)
    Panel.addStroke(Panel.targetStatus, Color3.fromRGB(255, 255, 255), 0.78, 1)
    Panel.addPadding(Panel.targetStatus, 10, 8, 0, 0)
    Panel.buttonIndex = 0
    Panel.createButton = function(parent, text, keyCode)
        Panel.buttonIndex += 1
        local button = Instance.new("TextButton")
        button.Name = "Button_" .. Panel.buttonIndex
        button.Size = UDim2.new(1, -24, 0, 40)
        button.BackgroundColor3 = Panel.CONFIG.UI.Button
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.ZIndex = 1001
        button.Parent = parent
        Panel.addCorner(button, Panel.CONFIG.UI.ButtonCornerRadius)
        Panel.addStroke(button, Color3.fromRGB(255, 255, 255), 0.56, 1)
        local edgeAccent = Instance.new("Frame")
        edgeAccent.Name = "OrangeAccent"
        edgeAccent.Size = UDim2.new(0, 3, 1, -12)
        edgeAccent.Position = UDim2.fromOffset(4, 6)
        edgeAccent.BackgroundColor3 = Panel.CONFIG.UI.Orange
        edgeAccent.BorderSizePixel = 0
        edgeAccent.ZIndex = 1002
        edgeAccent.Parent = button
        Panel.addCorner(edgeAccent, 2)
        local buttonText = Instance.new("TextLabel")
        buttonText.Name = "Text"
        buttonText.Size = UDim2.new(1, keyCode and -68 or -20, 1, 0)
        buttonText.Position = UDim2.fromOffset(10, 0)
        buttonText.BackgroundTransparency = 1
        buttonText.Text = text
        buttonText.TextColor3 = Panel.CONFIG.UI.White
        buttonText.TextStrokeColor3 = Panel.CONFIG.UI.Orange
        buttonText.TextStrokeTransparency = 0.82
        buttonText.TextSize = 13
        buttonText.Font = Enum.Font.GothamBold
        buttonText.TextXAlignment = Enum.TextXAlignment.Left
        buttonText.TextTruncate = Enum.TextTruncate.AtEnd
        buttonText.ZIndex = 1002
        buttonText.Parent = button
        if keyCode then
            local keySlot = Instance.new("TextLabel")
            keySlot.Name = "Hotkey"
            keySlot.Size = UDim2.fromOffset(42, 26)
            keySlot.AnchorPoint = Vector2.new(1, 0.5)
            keySlot.Position = UDim2.new(1, -7, 0.5, 0)
            keySlot.BackgroundColor3 = Panel.CONFIG.UI.Darker
            keySlot.BackgroundTransparency = 0.12
            keySlot.Text = Panel.getKeyDisplay(keyCode)
            keySlot.TextColor3 = Panel.CONFIG.UI.White
            keySlot.TextSize = 10
            keySlot.Font = Enum.Font.GothamBold
            keySlot.TextXAlignment = Enum.TextXAlignment.Center
            keySlot.TextYAlignment = Enum.TextYAlignment.Center
            keySlot.ZIndex = 1003
            keySlot.Parent = button
            Panel.addCorner(keySlot, 6)
            Panel.addStroke(keySlot, Color3.fromRGB(255, 255, 255), 0.55, 1)
        end
        Panel.addConnection(button.MouseEnter:Connect(function()
            if not button.Parent then
                return
            end
            Panel.TweenService:Create(
                button,
                TweenInfo.new(0.12),
                {BackgroundColor3 = button:GetAttribute("Active") and Panel.CONFIG.UI.OrangeHover or Panel.CONFIG.UI.ButtonHover}
            ):Play()
        end))
        Panel.addConnection(button.MouseLeave:Connect(function()
            if not button.Parent then
                return
            end
            Panel.TweenService:Create(
                button,
                TweenInfo.new(0.12),
                {BackgroundColor3 = button:GetAttribute("Active") and Panel.CONFIG.UI.Orange or Panel.CONFIG.UI.Button}
            ):Play()
        end))
        return button, buttonText
    end
    Panel.setButtonState = function(button, enabled, customLabel)
        if not button or not button.Parent then
            return
        end
        button:SetAttribute("Active", enabled)
        local label = button:FindFirstChild("Text")
        if label then
            label.Text = customLabel
        end
        Panel.TweenService:Create(
            button,
            TweenInfo.new(0.12),
            {BackgroundColor3 = enabled and Panel.CONFIG.UI.Orange or Panel.CONFIG.UI.Button}
        ):Play()
    end
    Panel.createMainButton = function(text, keyCode)
        local button = Panel.createButton(Panel.mainFrame, text, keyCode)
        button.Size = UDim2.new(1, -24, 0, 36)
        button.Position = UDim2.fromOffset(12, 78 + ((Panel.buttonIndex - 1) * 40))

        local buttonText = button:FindFirstChild("Text")
        if buttonText then
            buttonText.TextSize = 12
        end

        local hotkey = button:FindFirstChild("Hotkey")
        if hotkey then
            hotkey.Size = UDim2.fromOffset(38, 22)
            hotkey.TextSize = 9
            Panel.mainHotkeyLabels = Panel.mainHotkeyLabels or {}
            for featureName, configuredKey in pairs(Panel.CONFIG.FeatureKeys) do
                if configuredKey == keyCode then
                    Panel.mainHotkeyLabels[featureName] = hotkey
                    break
                end
            end
        end

        return button
    end
    Panel.infiniteJumpButton = Panel.createMainButton("Infinite Jump: OFF", Panel.CONFIG.FeatureKeys.InfiniteJump)
    Panel.flyButton = Panel.createMainButton("Fly: OFF", Panel.CONFIG.FeatureKeys.Fly)
    Panel.freecamButton = Panel.createMainButton("Freecam: OFF", Panel.CONFIG.FeatureKeys.Freecam)
    Panel.aimbotButton = Panel.createMainButton("Aimbot: OFF", Panel.CONFIG.FeatureKeys.Aimbot)
    Panel.autoShootButton = Panel.createMainButton("Auto Shoot: OFF", Panel.CONFIG.FeatureKeys.AutoShoot)
    Panel.noclipButton = Panel.createMainButton("Noclip: OFF", Panel.CONFIG.FeatureKeys.Noclip)
    Panel.highlightButton = Panel.createMainButton("ESP: ON", Panel.CONFIG.FeatureKeys.Highlight)
    Panel.playerTPButton = Panel.createMainButton("Player Teleport", Panel.CONFIG.FeatureKeys.PlayerTP)
    Panel.localPlayerButton = Panel.createMainButton("Local Player", Panel.CONFIG.FeatureKeys.LocalPlayer)
    Panel.aimLabButton = Panel.createMainButton("Aimbot Settings", Panel.CONFIG.FeatureKeys.AimbotSettings)
    Panel.settingsButton = Panel.createMainButton("Settings", nil)
    Panel.noteLabel = Instance.new("TextLabel")
    Panel.noteLabel.Name = "Note"
    Panel.noteLabel.Size = UDim2.new(1, -24, 0, 18)
    Panel.noteLabel.Position = UDim2.new(0, 12, 1, -28)
    Panel.noteLabel.BackgroundTransparency = 1
    Panel.noteLabel.Text = "C: Next target   •   F1: Show / hide"
    Panel.noteLabel.TextColor3 = Panel.CONFIG.UI.Gray
    Panel.noteLabel.TextSize = 9
    Panel.noteLabel.Font = Enum.Font.Gotham
    Panel.noteLabel.TextXAlignment = Enum.TextXAlignment.Left
    Panel.noteLabel.TextYAlignment = Enum.TextYAlignment.Center
    Panel.noteLabel.TextTruncate = Enum.TextTruncate.AtEnd
    Panel.noteLabel.ZIndex = 1001
    Panel.noteLabel.Parent = Panel.mainFrame

    Panel.settingsFrame = Instance.new("Frame")
    Panel.settingsFrame.Name = "SettingsPanel"
    Panel.settingsFrame.Size = UDim2.fromOffset(Panel.CONFIG.UI.MainSize.X, Panel.CONFIG.UI.MainSize.Y)
    Panel.settingsFrame.Position = UDim2.fromOffset(
        Panel.CONFIG.UI.MainPosition.X.Offset + Panel.CONFIG.UI.MainSize.X + 12,
        Panel.CONFIG.UI.MainPosition.Y.Offset
    )
    Panel.settingsFrame.BackgroundColor3 = Panel.CONFIG.UI.Panel
    Panel.settingsFrame.BorderSizePixel = 0
    Panel.settingsFrame.Visible = false
    Panel.settingsFrame.ZIndex = 880
    Panel.settingsFrame.Parent = Panel.gui
    Panel.addCorner(Panel.settingsFrame, Panel.CONFIG.UI.CornerRadius)
    Panel.applySciFiSurface(Panel.settingsFrame)

    Panel.settingsTitle = Instance.new("TextLabel")
    Panel.settingsTitle.Name = "SettingsTitle"
    Panel.settingsTitle.Size = UDim2.new(1, -54, 0, 34)
    Panel.settingsTitle.Position = UDim2.fromOffset(12, 8)
    Panel.settingsTitle.BackgroundTransparency = 1
    Panel.settingsTitle.Text = "SETTINGS"
    Panel.settingsTitle.TextColor3 = Panel.CONFIG.UI.Orange
    Panel.settingsTitle.TextSize = 18
    Panel.settingsTitle.Font = Enum.Font.Gotham
    Panel.settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
    Panel.settingsTitle.ZIndex = 881
    Panel.settingsTitle.Parent = Panel.settingsFrame

    Panel.settingsCloseButton = Instance.new("TextButton")
    Panel.settingsCloseButton.Name = "CloseSettings"
    Panel.settingsCloseButton.Size = UDim2.fromOffset(32, 32)
    Panel.settingsCloseButton.Position = UDim2.new(1, -42, 0, 8)
    Panel.settingsCloseButton.BackgroundColor3 = Panel.CONFIG.UI.Button
    Panel.settingsCloseButton.Text = "X"
    Panel.settingsCloseButton.TextColor3 = Panel.CONFIG.UI.White
    Panel.settingsCloseButton.TextSize = 16
    Panel.settingsCloseButton.Font = Enum.Font.Gotham
    Panel.settingsCloseButton.AutoButtonColor = false
    Panel.settingsCloseButton.ZIndex = 885
    Panel.settingsCloseButton.Parent = Panel.settingsFrame
    Panel.addCorner(Panel.settingsCloseButton, 7)
    Panel.addStroke(Panel.settingsCloseButton, Color3.fromRGB(255, 255, 255), 0.42, 1)

    Panel.settingsScroll = Instance.new("ScrollingFrame")
    Panel.settingsScroll.Name = "SettingsScroll"
    Panel.settingsScroll.Size = UDim2.new(1, -16, 1, -54)
    Panel.settingsScroll.Position = UDim2.fromOffset(8, 46)
    Panel.settingsScroll.BackgroundTransparency = 1
    Panel.settingsScroll.BorderSizePixel = 0
    Panel.settingsScroll.ScrollBarThickness = 4
    Panel.settingsScroll.ScrollBarImageColor3 = Panel.CONFIG.UI.Orange
    Panel.settingsScroll.CanvasSize = UDim2.fromOffset(0, 0)
    Panel.settingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
    Panel.settingsScroll.ZIndex = 881
    Panel.settingsScroll.Parent = Panel.settingsFrame

    Panel.settingsLayout = Instance.new("UIListLayout")
    Panel.settingsLayout.Padding = UDim.new(0, 8)
    Panel.settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    Panel.settingsLayout.Parent = Panel.settingsScroll
    Panel.addPadding(Panel.settingsScroll, 4, 4, 4, 8)

    Panel.settingsSectionIndex = 0
    Panel.createSettingsSection = function(title, description, height)
        Panel.settingsSectionIndex += 1

        local section = Instance.new("Frame")
        section.Name = "SettingsSection_" .. Panel.settingsSectionIndex
        section.Size = UDim2.new(1, -8, 0, height or 72)
        section.BackgroundColor3 = Panel.CONFIG.UI.Button
        section.BorderSizePixel = 0
        section.LayoutOrder = Panel.settingsSectionIndex
        section:SetAttribute("SettingsSection", true)
        section.ZIndex = 882
        section.Parent = Panel.settingsScroll
        Panel.addCorner(section, 8)
        Panel.addStroke(section, Color3.fromRGB(255, 255, 255), 0.72, 1)

        local accent = Instance.new("Frame")
        accent.Name = "OrangeAccent"
        accent.Size = UDim2.new(0, 3, 1, -16)
        accent.Position = UDim2.fromOffset(5, 8)
        accent.BackgroundColor3 = Panel.CONFIG.UI.Orange
        accent.BorderSizePixel = 0
        accent.ZIndex = 883
        accent.Parent = section
        Panel.addCorner(accent, 2)

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Name = "Title"
        titleLabel.Size = UDim2.new(1, -24, 0, 20)
        titleLabel.Position = UDim2.fromOffset(14, 7)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = title
        titleLabel.TextColor3 = Panel.CONFIG.UI.White
        titleLabel.TextSize = 13
        titleLabel.Font = Enum.Font.GothamMedium
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.ZIndex = 883
        titleLabel.Parent = section

        if description and description ~= "" then
            local descriptionLabel = Instance.new("TextLabel")
            descriptionLabel.Name = "Description"
            descriptionLabel.Size = UDim2.new(1, -24, 0, 22)
            descriptionLabel.Position = UDim2.fromOffset(14, 29)
            descriptionLabel.BackgroundTransparency = 1
            descriptionLabel.Text = description
            descriptionLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
            descriptionLabel.TextSize = 11
            descriptionLabel.Font = Enum.Font.Gotham
            descriptionLabel.TextXAlignment = Enum.TextXAlignment.Left
            descriptionLabel.TextYAlignment = Enum.TextYAlignment.Top
            descriptionLabel.TextWrapped = true
            descriptionLabel.ZIndex = 883
            descriptionLabel.Parent = section
        end

        return section
    end

    Panel.buildAppearanceSettings = function()
        Panel.Appearance = {
            ThemeName = "Cosmic",
            AccentName = "Orange",
            AccentColor = Color3.fromRGB(217, 95, 2),
            AccentHover = Color3.fromRGB(242, 119, 25),
            ShowStuds = true,
            CornerStyle = "Soft",
            CornerRadius = 8,
            ShowBorders = true,
            GradientEnabled = true,
            TextScale = 1,
            TextScaleLabel = "100%",
            AnimationSpeed = "Normal",
            BackgroundMode = "Solid",
            BackgroundTransparency = 0,
        }
        Panel.appearanceReadyForSave = false
        Panel.appearanceSaveGeneration = 0
        local HttpService = game:GetService("HttpService")
        local appearanceAttribute = "MegaPanelAppearanceV1"
        local appearanceStore = Panel.ReplicatedStorage:WaitForChild("MegaPanelAppearanceStore", 10)
        local savedAppearance
        local savedJson = Panel.LocalPlayer:GetAttribute(appearanceAttribute)
        if appearanceStore and appearanceStore:IsA("RemoteFunction") then
            local remoteLoadOk, remoteSavedJson = pcall(function()
                return appearanceStore:InvokeServer("Load")
            end)
            if remoteLoadOk and type(remoteSavedJson) == "string" then
                savedJson = remoteSavedJson
            elseif not remoteLoadOk then
                warn("[MegaPanel] Could not load saved appearance from the server:", remoteSavedJson)
            end
        end
        if type(savedJson) == "string" then
            local loadOk, result = pcall(function()
                return HttpService:JSONDecode(savedJson)
            end)
            if loadOk and type(result) == "table" then
                savedAppearance = result
            end
        end

        Panel.ThemePresets = {
            Cosmic = {
                Dark = Color3.fromRGB(6, 6, 8),
                Darker = Color3.fromRGB(0, 0, 0),
                Panel = Color3.fromRGB(8, 8, 10),
                Panel2 = Color3.fromRGB(17, 17, 20),
                Button = Color3.fromRGB(92, 92, 92),
                ButtonHover = Color3.fromRGB(112, 112, 112),
                Stud = Color3.fromRGB(112, 116, 124),
                Accent = Color3.fromRGB(217, 95, 2),
                AccentHover = Color3.fromRGB(242, 119, 25),
                AccentName = "Orange",
            },
            Arctic = {
                Dark = Color3.fromRGB(5, 10, 19),
                Darker = Color3.fromRGB(2, 7, 15),
                Panel = Color3.fromRGB(8, 18, 32),
                Panel2 = Color3.fromRGB(17, 34, 52),
                Button = Color3.fromRGB(43, 62, 82),
                ButtonHover = Color3.fromRGB(58, 83, 108),
                Stud = Color3.fromRGB(85, 157, 205),
                Accent = Color3.fromRGB(0, 174, 255),
                AccentHover = Color3.fromRGB(66, 197, 255),
                AccentName = "Cyan",
            },
            Toxic = {
                Dark = Color3.fromRGB(5, 13, 8),
                Darker = Color3.fromRGB(1, 8, 4),
                Panel = Color3.fromRGB(9, 23, 14),
                Panel2 = Color3.fromRGB(18, 39, 24),
                Button = Color3.fromRGB(43, 69, 49),
                ButtonHover = Color3.fromRGB(58, 91, 64),
                Stud = Color3.fromRGB(93, 177, 108),
                Accent = Color3.fromRGB(75, 220, 95),
                AccentHover = Color3.fromRGB(111, 240, 126),
                AccentName = "Lime",
            },
            Violet = {
                Dark = Color3.fromRGB(12, 7, 20),
                Darker = Color3.fromRGB(6, 3, 12),
                Panel = Color3.fromRGB(20, 12, 34),
                Panel2 = Color3.fromRGB(34, 22, 52),
                Button = Color3.fromRGB(69, 52, 91),
                ButtonHover = Color3.fromRGB(88, 67, 115),
                Stud = Color3.fromRGB(148, 112, 194),
                Accent = Color3.fromRGB(164, 105, 255),
                AccentHover = Color3.fromRGB(190, 145, 255),
                AccentName = "Violet",
            },
            Crimson = {
                Dark = Color3.fromRGB(17, 6, 9),
                Darker = Color3.fromRGB(9, 2, 4),
                Panel = Color3.fromRGB(31, 10, 15),
                Panel2 = Color3.fromRGB(48, 18, 24),
                Button = Color3.fromRGB(83, 43, 50),
                ButtonHover = Color3.fromRGB(108, 56, 65),
                Stud = Color3.fromRGB(190, 91, 103),
                Accent = Color3.fromRGB(235, 57, 78),
                AccentHover = Color3.fromRGB(255, 91, 108),
                AccentName = "Rose",
            },
            Sunset = {
                Dark = Color3.fromRGB(20, 10, 7),
                Darker = Color3.fromRGB(10, 5, 3),
                Panel = Color3.fromRGB(34, 17, 10),
                Panel2 = Color3.fromRGB(54, 28, 16),
                Button = Color3.fromRGB(92, 54, 35),
                ButtonHover = Color3.fromRGB(116, 68, 43),
                Stud = Color3.fromRGB(201, 129, 72),
                Accent = Color3.fromRGB(255, 153, 64),
                AccentHover = Color3.fromRGB(255, 181, 104),
                AccentName = "Amber",
            },
            Emerald = {
                Dark = Color3.fromRGB(4, 17, 16),
                Darker = Color3.fromRGB(2, 10, 10),
                Panel = Color3.fromRGB(8, 29, 27),
                Panel2 = Color3.fromRGB(13, 45, 41),
                Button = Color3.fromRGB(37, 75, 68),
                ButtonHover = Color3.fromRGB(49, 96, 87),
                Stud = Color3.fromRGB(75, 167, 146),
                Accent = Color3.fromRGB(52, 220, 170),
                AccentHover = Color3.fromRGB(92, 239, 195),
                AccentName = "Mint",
            },
        }

        Panel.AccentPresets = {
            {Name = "Orange", Short = "ORG", Color = Color3.fromRGB(217, 95, 2), Hover = Color3.fromRGB(242, 119, 25)},
            {Name = "Cyan", Short = "CYN", Color = Color3.fromRGB(0, 174, 255), Hover = Color3.fromRGB(66, 197, 255)},
            {Name = "Lime", Short = "LIME", Color = Color3.fromRGB(75, 220, 95), Hover = Color3.fromRGB(111, 240, 126)},
            {Name = "Violet", Short = "VIO", Color = Color3.fromRGB(164, 105, 255), Hover = Color3.fromRGB(190, 145, 255)},
            {Name = "Rose", Short = "ROSE", Color = Color3.fromRGB(235, 57, 105), Hover = Color3.fromRGB(255, 105, 140)},
            {Name = "Gold", Short = "GLD", Color = Color3.fromRGB(255, 198, 58), Hover = Color3.fromRGB(255, 218, 112)},
            {Name = "Mint", Short = "MINT", Color = Color3.fromRGB(52, 220, 170), Hover = Color3.fromRGB(92, 239, 195)},
            {Name = "Blue", Short = "BLUE", Color = Color3.fromRGB(83, 125, 255), Hover = Color3.fromRGB(123, 157, 255)},
            {Name = "Pink", Short = "PINK", Color = Color3.fromRGB(255, 92, 180), Hover = Color3.fromRGB(255, 137, 201)},
            {Name = "White", Short = "WHT", Color = Color3.fromRGB(225, 235, 255), Hover = Color3.fromRGB(255, 255, 255)},
        }

        if savedAppearance then
            if type(savedAppearance.ThemeName) == "string" and Panel.ThemePresets[savedAppearance.ThemeName] then
                Panel.Appearance.ThemeName = savedAppearance.ThemeName
            end
            if type(savedAppearance.AccentName) == "string" then
                Panel.Appearance.AccentName = savedAppearance.AccentName
            end
            if type(savedAppearance.AccentColor) == "table" then
                local c = savedAppearance.AccentColor
                if type(c.R) == "number" and type(c.G) == "number" and type(c.B) == "number" then
                    Panel.Appearance.AccentColor = Color3.new(
                        math.clamp(c.R, 0, 1),
                        math.clamp(c.G, 0, 1),
                        math.clamp(c.B, 0, 1)
                    )
                end
            end
            if type(savedAppearance.AccentHover) == "table" then
                local c = savedAppearance.AccentHover
                if type(c.R) == "number" and type(c.G) == "number" and type(c.B) == "number" then
                    Panel.Appearance.AccentHover = Color3.new(
                        math.clamp(c.R, 0, 1),
                        math.clamp(c.G, 0, 1),
                        math.clamp(c.B, 0, 1)
                    )
                end
            end
            for _, key in ipairs({"ShowStuds", "ShowBorders", "GradientEnabled"}) do
                if type(savedAppearance[key]) == "boolean" then
                    Panel.Appearance[key] = savedAppearance[key]
                end
            end
            if savedAppearance.CornerStyle == "Sharp" or savedAppearance.CornerStyle == "Soft"
                or savedAppearance.CornerStyle == "Round" or savedAppearance.CornerStyle == "Pill" then
                Panel.Appearance.CornerStyle = savedAppearance.CornerStyle
                local radii = {Sharp = 3, Soft = 8, Round = 14, Pill = 22}
                Panel.Appearance.CornerRadius = radii[savedAppearance.CornerStyle]
            end
            if savedAppearance.TextScale == 0.9 or savedAppearance.TextScale == 1 or savedAppearance.TextScale == 1.1 then
                Panel.Appearance.TextScale = savedAppearance.TextScale
                Panel.Appearance.TextScaleLabel = tostring(math.floor(savedAppearance.TextScale * 100 + 0.5)) .. "%"
            end
            if savedAppearance.AnimationSpeed == "Fast" or savedAppearance.AnimationSpeed == "Normal"
                or savedAppearance.AnimationSpeed == "Smooth" then
                Panel.Appearance.AnimationSpeed = savedAppearance.AnimationSpeed
            end
            local backgroundModes = {Solid = 0, Glass = 0.12, Airy = 0.24}
            if backgroundModes[savedAppearance.BackgroundMode] then
                Panel.Appearance.BackgroundMode = savedAppearance.BackgroundMode
                Panel.Appearance.BackgroundTransparency = backgroundModes[savedAppearance.BackgroundMode]
            end
            if type(savedAppearance.FeatureKeys) == "table" then
                for featureName, keyName in pairs(savedAppearance.FeatureKeys) do
                    if Panel.CONFIG.FeatureKeys[featureName] and type(keyName) == "string" then
                        local keyCode = Enum.KeyCode[keyName]
                        if keyCode then
                            Panel.CONFIG.FeatureKeys[featureName] = keyCode
                        end
                    end
                end
            end
        end

        Panel.scheduleAppearanceSave = function()
            if not Panel.appearanceReadyForSave then
                return
            end
            Panel.appearanceSaveGeneration += 1
            local generation = Panel.appearanceSaveGeneration
            task.delay(1.5, function()
                if generation ~= Panel.appearanceSaveGeneration or not Panel.LocalPlayer then
                    return
                end
                local a = Panel.Appearance
                local saved = {
                    ThemeName = a.ThemeName,
                    AccentName = a.AccentName,
                    AccentColor = {R = a.AccentColor.R, G = a.AccentColor.G, B = a.AccentColor.B},
                    AccentHover = {R = a.AccentHover.R, G = a.AccentHover.G, B = a.AccentHover.B},
                    ShowStuds = a.ShowStuds,
                    CornerStyle = a.CornerStyle,
                    ShowBorders = a.ShowBorders,
                    GradientEnabled = a.GradientEnabled,
                    TextScale = a.TextScale,
                    AnimationSpeed = a.AnimationSpeed,
                    BackgroundMode = a.BackgroundMode,
                    FeatureKeys = {},
                }
                for featureName, keyCode in pairs(Panel.CONFIG.FeatureKeys) do
                    saved.FeatureKeys[featureName] = keyCode.Name
                end
                local saveOk, encoded = pcall(function()
                    return HttpService:JSONEncode(saved)
                end)
                if saveOk then
                    Panel.LocalPlayer:SetAttribute(appearanceAttribute, encoded)
                    if appearanceStore and appearanceStore:IsA("RemoteFunction") then
                        task.spawn(function()
                            local remoteSaveOk, saved = pcall(function()
                                return appearanceStore:InvokeServer("Save", encoded)
                            end)
                            if not remoteSaveOk or saved ~= true then
                                warn("[MegaPanel] Server did not save appearance:", saved)
                            end
                        end)
                    else
                        warn("[MegaPanel] Persistent appearance saving is unavailable. Add MegaPanelAppearanceStore.server.lua to ServerScriptService.")
                    end
                else
                    warn("[MegaPanel] Could not encode appearance:", encoded)
                end
            end)
        end

        Panel.applyVisualSettings = function()
            local ui = Panel.CONFIG.UI
            local theme = Panel.ThemePresets[Panel.Appearance.ThemeName] or Panel.ThemePresets.Cosmic

            ui.Dark = theme.Dark
            ui.Darker = theme.Darker
            ui.Panel = theme.Panel
            ui.Panel2 = theme.Panel2
            ui.Button = theme.Button
            ui.ButtonHover = theme.ButtonHover
            ui.Stud = theme.Stud
            ui.Orange = Panel.Appearance.AccentColor
            ui.OrangeHover = Panel.Appearance.AccentHover

            local panels = {
                Panel.mainFrame,
                Panel.settingsFrame,
                Panel.localFrame,
                Panel.playerTPFrame,
                Panel.aimLabFrame,
            }

            for _, panel in ipairs(panels) do
                if panel and panel.Parent then
                    panel.BackgroundColor3 = ui.Dark
                    panel.BackgroundTransparency = Panel.Appearance.BackgroundTransparency

                    local cachedAppearance = Panel.panelAppearance and Panel.panelAppearance[panel]
                    local cachedPanelProperties = cachedAppearance and cachedAppearance.Properties[panel]
                    if cachedPanelProperties then
                        cachedPanelProperties.BackgroundTransparency = Panel.Appearance.BackgroundTransparency
                    end

                    for _, object in ipairs(panel:GetDescendants()) do
                        if object:IsA("UIGradient") then
                            object.Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0, ui.Panel2),
                                ColorSequenceKeypoint.new(0.42, ui.Dark),
                                ColorSequenceKeypoint.new(1, ui.Panel),
                            })
                            object.Transparency = NumberSequence.new(
                                Panel.Appearance.GradientEnabled and Panel.Appearance.BackgroundTransparency or 1
                            )
                        elseif object:IsA("UIStroke") then
                            object.Enabled = Panel.Appearance.ShowBorders
                        elseif object.Name == "ClassicStud" then
                            object.BackgroundColor3 = ui.Stud
                            object.Visible = Panel.Appearance.ShowStuds
                        elseif object.Name == "OrangeAccent" then
                            object.BackgroundColor3 = ui.Orange
                        elseif object.Name == "ThemeAccent" then
                            local themeName = object.Parent:GetAttribute("ThemeChoice")
                            local choiceTheme = Panel.ThemePresets[themeName]
                            if choiceTheme then
                                object.BackgroundColor3 = choiceTheme.Accent
                            end
                        elseif object:GetAttribute("SettingsSection") == true then
                            object.BackgroundColor3 = ui.Button
                        elseif object:IsA("TextButton") and object:GetAttribute("KeepThemeColor") ~= true then
                            object.BackgroundColor3 = object:GetAttribute("Active") == true and ui.Orange or ui.Button
                        end

                        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                            local baseSize = object:GetAttribute("BaseTextSize")
                            if not baseSize then
                                baseSize = object.TextSize
                                object:SetAttribute("BaseTextSize", baseSize)
                            end
                            object.TextSize = math.max(8, math.floor(baseSize * Panel.Appearance.TextScale + 0.5))
                        end

                        if object:IsA("UICorner") then
                            if object.Parent and (object.Parent.Name == "ClassicStud" or object.Parent.Name == "OrangeAccent") then
                                object.CornerRadius = UDim.new(0, 3)
                            else
                                object.CornerRadius = UDim.new(0, Panel.Appearance.CornerRadius)
                            end
                        end
                    end
                end
            end

            if Panel.targetStatus then
                Panel.targetStatus.BackgroundColor3 = ui.Darker
            end
            if Panel.aimLabStatus then
                Panel.aimLabStatus.BackgroundColor3 = ui.Darker
            end
            if Panel.aimLabTarget then
                Panel.aimLabTarget.BackgroundColor3 = ui.Darker
            end

            for _, titleLabel in ipairs({
                Panel.title,
                Panel.settingsTitle,
                Panel.localTitle,
                Panel.playerTPTitle,
                Panel.aimLabTitle,
            }) do
                if titleLabel then
                    titleLabel.TextColor3 = ui.Orange
                end
            end

            if Panel.versionLabel then Panel.versionLabel.TextColor3 = ui.Gray end
            if Panel.noteLabel then Panel.noteLabel.TextColor3 = ui.Gray end
            if Panel.aimLabHint then Panel.aimLabHint.TextColor3 = ui.Gray end
            if Panel.settingsScroll then Panel.settingsScroll.ScrollBarImageColor3 = ui.Orange end
            if Panel.aimLabFOVStroke then Panel.aimLabFOVStroke.Color = ui.Orange end
            if Panel.aimTargetMarkerStroke then Panel.aimTargetMarkerStroke.Color = ui.Orange end
        end

        Panel.refreshAppearanceControls = function()
            for themeName, button in pairs(Panel.themeButtons) do
                local isSelected = Panel.Appearance.ThemeName == themeName
                button.Text = (isSelected and "✓  " or "    ") .. string.upper(themeName)
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = isSelected and Panel.CONFIG.UI.Orange or Color3.fromRGB(255, 255, 255)
                    stroke.Transparency = isSelected and 0.08 or 0.55
                    stroke.Thickness = isSelected and 1.5 or 1
                end
            end

            for accentName, button in pairs(Panel.accentButtons) do
                local isSelected = Panel.Appearance.AccentName == accentName
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = isSelected and Panel.CONFIG.UI.White or Color3.fromRGB(255, 255, 255)
                    stroke.Transparency = isSelected and 0 or 0.65
                    stroke.Thickness = isSelected and 2 or 1
                end
            end

            for styleName, button in pairs(Panel.cornerButtons) do
                local isSelected = Panel.Appearance.CornerStyle == styleName
                button.Text = (isSelected and "✓ " or "") .. string.upper(styleName)
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = isSelected and Panel.CONFIG.UI.Orange or Color3.fromRGB(255, 255, 255)
                    stroke.Transparency = isSelected and 0.08 or 0.55
                    stroke.Thickness = isSelected and 1.5 or 1
                end
            end

            for optionName, button in pairs(Panel.textScaleButtons) do
                local selected = Panel.Appearance.TextScaleLabel == optionName
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = selected and Panel.CONFIG.UI.Orange or Color3.fromRGB(255, 255, 255)
                    stroke.Transparency = selected and 0.08 or 0.55
                    stroke.Thickness = selected and 1.5 or 1
                end
            end

            for optionName, button in pairs(Panel.animationButtons) do
                local selected = Panel.Appearance.AnimationSpeed == optionName
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = selected and Panel.CONFIG.UI.Orange or Color3.fromRGB(255, 255, 255)
                    stroke.Transparency = selected and 0.08 or 0.55
                    stroke.Thickness = selected and 1.5 or 1
                end
            end

            for optionName, button in pairs(Panel.backgroundButtons) do
                local selected = Panel.Appearance.BackgroundMode == optionName
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = selected and Panel.CONFIG.UI.Orange or Color3.fromRGB(255, 255, 255)
                    stroke.Transparency = selected and 0.08 or 0.55
                    stroke.Thickness = selected and 1.5 or 1
                end
            end

            Panel.themeStatusLabel.Text = "ACTIVE THEME: " .. string.upper(Panel.Appearance.ThemeName)
            Panel.accentStatusLabel.Text = "ACCENT: " .. string.upper(Panel.Appearance.AccentName)
            Panel.studsButton.Text = "STUD TEXTURE: " .. (Panel.Appearance.ShowStuds and "ON" or "OFF")
            Panel.gradientButton.Text = "GRADIENT: " .. (Panel.Appearance.GradientEnabled and "ON" or "OFF")
            Panel.bordersButton.Text = "BORDERS: " .. (Panel.Appearance.ShowBorders and "ON" or "OFF")
            Panel.textScaleStatus.Text = "TEXT SIZE: " .. Panel.Appearance.TextScaleLabel
            Panel.animationStatus.Text = "ANIMATION: " .. string.upper(Panel.Appearance.AnimationSpeed)
            Panel.backgroundStatus.Text = "BACKGROUND: " .. string.upper(Panel.Appearance.BackgroundMode)
            Panel.scheduleAppearanceSave()
        end

        Panel.setAppearanceTheme = function(themeName)
            local preset = Panel.ThemePresets[themeName]
            if not preset then
                return
            end

            Panel.Appearance.ThemeName = themeName
            Panel.Appearance.AccentName = preset.AccentName
            Panel.Appearance.AccentColor = preset.Accent
            Panel.Appearance.AccentHover = preset.AccentHover
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
            if Panel.CustomAccent then
                Panel.CustomAccent.Hue, Panel.CustomAccent.Saturation, Panel.CustomAccent.Value =
                    Color3.toHSV(preset.Accent)
                if Panel.refreshCustomAccentPicker then
                    Panel.refreshCustomAccentPicker()
                end
            end
        end

        Panel.setAppearanceAccent = function(accentName)
            for _, preset in ipairs(Panel.AccentPresets) do
                if preset.Name == accentName then
                    Panel.Appearance.AccentName = preset.Name
                    Panel.Appearance.AccentColor = preset.Color
                    Panel.Appearance.AccentHover = preset.Hover
                    Panel.applyVisualSettings()
                    Panel.refreshAppearanceControls()
                    if Panel.CustomAccent then
                        Panel.CustomAccent.Hue, Panel.CustomAccent.Saturation, Panel.CustomAccent.Value =
                            Color3.toHSV(preset.Color)
                        if Panel.refreshCustomAccentPicker then
                            Panel.refreshCustomAccentPicker()
                        end
                    end
                    return
                end
            end
        end

        Panel.setTextScale = function(scale, label)
            Panel.Appearance.TextScale = scale
            Panel.Appearance.TextScaleLabel = label
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
        end

        Panel.setAnimationSpeed = function(speedName)
            local options = {
                Fast = {Open = 0.24, Close = 0.18},
                Normal = {Open = 0.45, Close = 0.40},
                Smooth = {Open = 0.68, Close = 0.56},
            }
            local selected = options[speedName]
            if not selected then
                return
            end

            Panel.Appearance.AnimationSpeed = speedName
            Panel.PANEL_OPEN_INFO = TweenInfo.new(selected.Open, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            Panel.PANEL_CLOSE_INFO = TweenInfo.new(selected.Close, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            Panel.refreshAppearanceControls()
        end

        Panel.setBackgroundMode = function(modeName, transparency)
            Panel.Appearance.BackgroundMode = modeName
            Panel.Appearance.BackgroundTransparency = transparency
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
        end

        Panel.createSettingsChoice = function(parent, name, text, size, position)
            local button = Instance.new("TextButton")
            button.Name = name
            button.Size = size
            if position then
                button.Position = position
            end
            button.BackgroundColor3 = Panel.CONFIG.UI.Button
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.Text = text
            button.TextColor3 = Panel.CONFIG.UI.White
            button.TextSize = 11
            button.Font = Enum.Font.Gotham
            button.ZIndex = 884
            button.Parent = parent
            Panel.addCorner(button, 7)
            Panel.addStroke(button, Color3.fromRGB(255, 255, 255), 0.55, 1)
            Panel.addConnection(button.MouseEnter:Connect(function()
                Panel.TweenService:Create(button, TweenInfo.new(0.1), {
                    BackgroundColor3 = Panel.CONFIG.UI.ButtonHover,
                }):Play()
            end))
            Panel.addConnection(button.MouseLeave:Connect(function()
                Panel.TweenService:Create(button, TweenInfo.new(0.1), {
                    BackgroundColor3 = Panel.CONFIG.UI.Button,
                }):Play()
            end))
            return button
        end

        Panel.themeButtons = {}
        Panel.accentButtons = {}
        Panel.cornerButtons = {}
        Panel.textScaleButtons = {}
        Panel.animationButtons = {}
        Panel.backgroundButtons = {}

        Panel.themeSection = Panel.createSettingsSection(
            "COLOR OF PANELS",
            "Pick a complete color atmosphere for every panel.",
            222
        )

        Panel.themeStatusLabel = Instance.new("TextLabel")
        Panel.themeStatusLabel.Name = "ActiveTheme"
        Panel.themeStatusLabel.Size = UDim2.new(1, -24, 0, 14)
        Panel.themeStatusLabel.Position = UDim2.fromOffset(14, 53)
        Panel.themeStatusLabel.BackgroundTransparency = 1
        Panel.themeStatusLabel.TextColor3 = Panel.CONFIG.UI.Gray
        Panel.themeStatusLabel.TextSize = 10
        Panel.themeStatusLabel.Font = Enum.Font.Gotham
        Panel.themeStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
        Panel.themeStatusLabel.ZIndex = 883
        Panel.themeStatusLabel.Parent = Panel.themeSection

        Panel.themeGrid = Instance.new("Frame")
        Panel.themeGrid.Name = "ThemeGrid"
        Panel.themeGrid.Size = UDim2.new(1, -20, 0, 140)
        Panel.themeGrid.Position = UDim2.fromOffset(10, 74)
        Panel.themeGrid.BackgroundTransparency = 1
        Panel.themeGrid.ZIndex = 883
        Panel.themeGrid.Parent = Panel.themeSection

        Panel.themeGridLayout = Instance.new("UIGridLayout")
        Panel.themeGridLayout.CellSize = UDim2.new(0.5, -4, 0, 30)
        Panel.themeGridLayout.CellPadding = UDim2.fromOffset(6, 6)
        Panel.themeGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
        Panel.themeGridLayout.Parent = Panel.themeGrid

        Panel.themeOrder = {"Cosmic", "Arctic", "Toxic", "Violet", "Crimson", "Sunset", "Emerald"}
        for index, themeName in ipairs(Panel.themeOrder) do
            local selectedThemeName = themeName
            local button = Panel.createSettingsChoice(
                Panel.themeGrid,
                "Theme_" .. themeName,
                string.upper(themeName),
                UDim2.new(0.5, -4, 0, 30)
            )
            button.LayoutOrder = index
            button:SetAttribute("ThemeChoice", selectedThemeName)

            local marker = Instance.new("Frame")
            marker.Name = "ThemeAccent"
            marker.Size = UDim2.new(0, 3, 1, -10)
            marker.Position = UDim2.fromOffset(5, 5)
            marker.BackgroundColor3 = Panel.ThemePresets[themeName].Accent
            marker.BorderSizePixel = 0
            marker.ZIndex = 885
            marker.Parent = button
            Panel.addCorner(marker, 2)

            button.TextXAlignment = Enum.TextXAlignment.Left
            button.TextSize = 10
            button.Text = "   " .. string.upper(themeName)
            Panel.themeButtons[themeName] = button

            Panel.addConnection(button.MouseButton1Click:Connect(function()
                Panel.setAppearanceTheme(selectedThemeName)
            end))
        end

        Panel.accentSection = Panel.createSettingsSection(
            "ACCENT COLOR",
            "Choose a preset color, or fine-tune your own below.",
            174
        )

        Panel.accentStatusLabel = Instance.new("TextLabel")
        Panel.accentStatusLabel.Name = "ActiveAccent"
        Panel.accentStatusLabel.Size = UDim2.new(1, -24, 0, 14)
        Panel.accentStatusLabel.Position = UDim2.fromOffset(14, 53)
        Panel.accentStatusLabel.BackgroundTransparency = 1
        Panel.accentStatusLabel.TextColor3 = Panel.CONFIG.UI.Gray
        Panel.accentStatusLabel.TextSize = 10
        Panel.accentStatusLabel.Font = Enum.Font.Gotham
        Panel.accentStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
        Panel.accentStatusLabel.ZIndex = 883
        Panel.accentStatusLabel.Parent = Panel.accentSection

        for index, preset in ipairs(Panel.AccentPresets) do
            local selectedAccentName = preset.Name
            local button = Panel.createSettingsChoice(
                Panel.accentSection,
                "Accent_" .. preset.Name,
                "",
                UDim2.fromOffset(32, 38),
                UDim2.fromOffset(12 + (((index - 1) % 6) * 36), 76 + (math.floor((index - 1) / 6) * 44))
            )
            button.Text = preset.Short
            button.TextSize = 9
            button.TextYAlignment = Enum.TextYAlignment.Bottom
            button.TextColor3 = Panel.CONFIG.UI.White
            button:SetAttribute("AccentChoice", preset.Name)

            local dot = Instance.new("Frame")
            dot.Name = "ColorDot"
            dot.Size = UDim2.fromOffset(14, 14)
            dot.Position = UDim2.fromOffset(9, 4)
            dot.BackgroundColor3 = preset.Color
            dot.BorderSizePixel = 0
            dot.ZIndex = 885
            dot.Parent = button
            Panel.addCorner(dot, 7)

            Panel.accentButtons[preset.Name] = button
            Panel.addConnection(button.MouseButton1Click:Connect(function()
                Panel.setAppearanceAccent(selectedAccentName)
            end))
        end

        Panel.customAccentSection = Panel.createSettingsSection(
            "CUSTOM COLOR PICKER",
            "Drag the sliders to make a live accent color.",
            154
        )
        Panel.CustomAccent = {}
        Panel.CustomAccent.Hue, Panel.CustomAccent.Saturation, Panel.CustomAccent.Value =
            Color3.toHSV(Panel.Appearance.AccentColor)
        Panel.customAccentTracks = {}

        Panel.refreshCustomAccentPicker = function()
            if not Panel.CustomAccent then
                return
            end
            local hue = Panel.CustomAccent.Hue
            local saturation = Panel.CustomAccent.Saturation
            local value = Panel.CustomAccent.Value
            local color = Color3.fromHSV(hue, saturation, value)
            local hover = color:Lerp(Color3.new(1, 1, 1), 0.18)

            Panel.customAccentPreview.BackgroundColor3 = color

            local hueColor = Color3.fromHSV(hue, 1, 1)
            local tracks = Panel.customAccentTracks
            tracks.HueGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
                ColorSequenceKeypoint.new(0.34, Color3.fromHSV(0.34, 1, 1)),
                ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
                ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
                ColorSequenceKeypoint.new(0.84, Color3.fromHSV(0.84, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
            })
            tracks.SaturationGradient.Color = ColorSequence.new(Color3.fromHSV(hue, 0, value), Color3.fromHSV(hue, 1, value))
            tracks.ValueGradient.Color = ColorSequence.new(Color3.new(0, 0, 0), hueColor:Lerp(Color3.new(1, 1, 1), 1 - saturation))
            for name, amount in pairs({Hue = hue, Saturation = saturation, Value = value}) do
                local track = tracks[name]
                track.Thumb.Position = UDim2.new(amount, -5, 0.5, -7)
            end

        end

        local function setCustomAccentFromX(trackName, xPosition)
            local track = Panel.customAccentTracks[trackName]
            if not track then
                return
            end
            local width = math.max(track.Bar.AbsoluteSize.X, 1)
            local amount = math.clamp((xPosition - track.Bar.AbsolutePosition.X) / width, 0, 1)
            Panel.CustomAccent[trackName] = amount
            local color = Color3.fromHSV(
                Panel.CustomAccent.Hue,
                Panel.CustomAccent.Saturation,
                Panel.CustomAccent.Value
            )
            Panel.Appearance.AccentName = "Custom"
            Panel.Appearance.AccentColor = color
            Panel.Appearance.AccentHover = color:Lerp(Color3.new(1, 1, 1), 0.18)
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
            Panel.refreshCustomAccentPicker()
        end

        local function createCustomAccentTrack(name, yPosition)
            local row = Instance.new("Frame")
            row.Name = name .. "SliderRow"
            row.Size = UDim2.new(1, -24, 0, 22)
            row.Position = UDim2.fromOffset(12, yPosition)
            row.BackgroundTransparency = 1
            row.ZIndex = 884
            row.Parent = Panel.customAccentSection

            local label = Instance.new("TextLabel")
            label.Size = UDim2.fromOffset(62, 22)
            label.BackgroundTransparency = 1
            label.Text = string.upper(name)
            label.TextColor3 = Panel.CONFIG.UI.Gray
            label.TextSize = 9
            label.Font = Enum.Font.Gotham
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.ZIndex = 885
            label.Parent = row

            local bar = Instance.new("TextButton")
            bar.Name = "Track"
            bar.Size = UDim2.new(1, -82, 0, 10)
            bar.Position = UDim2.fromOffset(62, 6)
            bar.BackgroundColor3 = Panel.CONFIG.UI.Darker
            bar.BorderSizePixel = 0
            bar.Text = ""
            bar.AutoButtonColor = false
            bar.ZIndex = 885
            bar.Parent = row
            Panel.addCorner(bar, 5)

            local gradient = Instance.new("UIGradient")
            gradient.Parent = bar

            local thumb = Instance.new("Frame")
            thumb.Name = "Thumb"
            thumb.Size = UDim2.fromOffset(10, 14)
            thumb.BackgroundColor3 = Panel.CONFIG.UI.White
            thumb.BorderSizePixel = 0
            thumb.ZIndex = 887
            thumb.Parent = bar
            Panel.addCorner(thumb, 4)
            Panel.addStroke(thumb, Color3.fromRGB(0, 0, 0), 0.2, 1)

            Panel.customAccentTracks[name] = {
                Bar = bar,
                Thumb = thumb,
                Gradient = gradient,
            }
            if name == "Hue" then
                Panel.customAccentTracks.HueGradient = gradient
            elseif name == "Saturation" then
                Panel.customAccentTracks.SaturationGradient = gradient
            else
                Panel.customAccentTracks.ValueGradient = gradient
            end

            Panel.addConnection(bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    Panel.customAccentDragging = name
                    setCustomAccentFromX(name, input.Position.X)
                end
            end))
        end

        createCustomAccentTrack("Hue", 58)
        createCustomAccentTrack("Saturation", 84)
        createCustomAccentTrack("Value", 110)

        Panel.customAccentPreview = Instance.new("Frame")
        Panel.customAccentPreview.Name = "CustomAccentPreview"
        Panel.customAccentPreview.Size = UDim2.fromOffset(20, 20)
        Panel.customAccentPreview.Position = UDim2.new(1, -34, 0, 126)
        Panel.customAccentPreview.BorderSizePixel = 0
        Panel.customAccentPreview.ZIndex = 885
        Panel.customAccentPreview.Parent = Panel.customAccentSection
        Panel.addCorner(Panel.customAccentPreview, 6)
        Panel.addStroke(Panel.customAccentPreview, Color3.new(1, 1, 1), 0.4, 1)

        Panel.addConnection(Panel.UserInputService.InputChanged:Connect(function(input)
            if Panel.customAccentDragging and (
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            ) then
                setCustomAccentFromX(Panel.customAccentDragging, input.Position.X)
            end
        end))
        Panel.addConnection(Panel.UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                Panel.customAccentDragging = nil
            end
        end))
        Panel.refreshCustomAccentPicker()

        Panel.visualSection = Panel.createSettingsSection(
            "VISUAL STYLE",
            "Small details to make the panel feel yours.",
            170
        )

        Panel.studsButton = Panel.createSettingsChoice(
            Panel.visualSection,
            "StudTextureToggle",
            "STUD TEXTURE: ON",
            UDim2.new(1, -24, 0, 28),
            UDim2.fromOffset(12, 58)
        )
        Panel.studsButton.TextSize = 10
        Panel.addConnection(Panel.studsButton.MouseButton1Click:Connect(function()
            Panel.Appearance.ShowStuds = not Panel.Appearance.ShowStuds
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
        end))

        Panel.cornerLabel = Instance.new("TextLabel")
        Panel.cornerLabel.Name = "CornerStyleLabel"
        Panel.cornerLabel.Size = UDim2.new(1, -24, 0, 14)
        Panel.cornerLabel.Position = UDim2.fromOffset(14, 91)
        Panel.cornerLabel.BackgroundTransparency = 1
        Panel.cornerLabel.Text = "CORNER SHAPE"
        Panel.cornerLabel.TextColor3 = Panel.CONFIG.UI.Gray
        Panel.cornerLabel.TextSize = 10
        Panel.cornerLabel.Font = Enum.Font.Gotham
        Panel.cornerLabel.TextXAlignment = Enum.TextXAlignment.Left
        Panel.cornerLabel.ZIndex = 883
        Panel.cornerLabel.Parent = Panel.visualSection

        Panel.cornerOptions = {
            Sharp = {Radius = 3, Label = "SHARP"},
            Soft = {Radius = 8, Label = "SOFT"},
            Round = {Radius = 14, Label = "ROUND"},
            Pill = {Radius = 22, Label = "PILL"},
        }

        for index, styleName in ipairs({"Sharp", "Soft", "Round", "Pill"}) do
            local selectedStyleName = styleName
            local option = Panel.cornerOptions[selectedStyleName]
            local selectedOption = option
            local button = Panel.createSettingsChoice(
                Panel.visualSection,
                "Corner_" .. styleName,
                option.Label,
                UDim2.fromOffset(48, 26),
                UDim2.fromOffset(12 + ((index - 1) * 53), 110)
            )
            button:SetAttribute("CornerChoice", selectedStyleName)
            Panel.cornerButtons[selectedStyleName] = button
            Panel.addConnection(button.MouseButton1Click:Connect(function()
                Panel.Appearance.CornerStyle = selectedStyleName
                Panel.Appearance.CornerRadius = selectedOption.Radius
                Panel.applyVisualSettings()
                Panel.refreshAppearanceControls()
            end))
        end

        Panel.resetAppearanceButton = Panel.createSettingsChoice(
            Panel.visualSection,
            "ResetAppearance",
            "RESET APPEARANCE",
            UDim2.new(1, -24, 0, 26),
            UDim2.fromOffset(12, 140)
        )
        Panel.resetAppearanceButton.TextSize = 10
        Panel.addConnection(Panel.resetAppearanceButton.MouseButton1Click:Connect(function()
            Panel.Appearance.ThemeName = "Cosmic"
            Panel.Appearance.AccentName = "Orange"
            Panel.Appearance.AccentColor = Color3.fromRGB(217, 95, 2)
            Panel.Appearance.AccentHover = Color3.fromRGB(242, 119, 25)
            Panel.Appearance.ShowStuds = true
            Panel.Appearance.CornerStyle = "Soft"
            Panel.Appearance.CornerRadius = 8
            Panel.Appearance.ShowBorders = true
            Panel.Appearance.GradientEnabled = true
            Panel.Appearance.TextScale = 1
            Panel.Appearance.TextScaleLabel = "100%"
            Panel.Appearance.AnimationSpeed = "Normal"
            Panel.Appearance.BackgroundMode = "Solid"
            Panel.Appearance.BackgroundTransparency = 0
            Panel.CustomAccent.Hue, Panel.CustomAccent.Saturation, Panel.CustomAccent.Value =
                Color3.toHSV(Panel.Appearance.AccentColor)
            Panel.PANEL_OPEN_INFO = TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            Panel.PANEL_CLOSE_INFO = TweenInfo.new(0.40, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
            Panel.refreshCustomAccentPicker()
        end))

        Panel.effectsSection = Panel.createSettingsSection(
            "INTERFACE EFFECTS",
            "Control the decorative effects and outlines.",
            126
        )

        Panel.gradientButton = Panel.createSettingsChoice(
            Panel.effectsSection,
            "GradientToggle",
            "GRADIENT: ON",
            UDim2.new(1, -24, 0, 26),
            UDim2.fromOffset(12, 58)
        )
        Panel.addConnection(Panel.gradientButton.MouseButton1Click:Connect(function()
            Panel.Appearance.GradientEnabled = not Panel.Appearance.GradientEnabled
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
        end))

        Panel.bordersButton = Panel.createSettingsChoice(
            Panel.effectsSection,
            "BordersToggle",
            "BORDERS: ON",
            UDim2.new(1, -24, 0, 26),
            UDim2.fromOffset(12, 90)
        )
        Panel.addConnection(Panel.bordersButton.MouseButton1Click:Connect(function()
            Panel.Appearance.ShowBorders = not Panel.Appearance.ShowBorders
            Panel.applyVisualSettings()
            Panel.refreshAppearanceControls()
        end))

        Panel.textSection = Panel.createSettingsSection(
            "TEXT & READABILITY",
            "Adjust the size of text across all panels.",
            112
        )

        Panel.textScaleStatus = Instance.new("TextLabel")
        Panel.textScaleStatus.Name = "TextScaleStatus"
        Panel.textScaleStatus.Size = UDim2.new(1, -24, 0, 14)
        Panel.textScaleStatus.Position = UDim2.fromOffset(14, 53)
        Panel.textScaleStatus.BackgroundTransparency = 1
        Panel.textScaleStatus.TextColor3 = Panel.CONFIG.UI.Gray
        Panel.textScaleStatus.TextSize = 10
        Panel.textScaleStatus.Font = Enum.Font.Gotham
        Panel.textScaleStatus.TextXAlignment = Enum.TextXAlignment.Left
        Panel.textScaleStatus.ZIndex = 883
        Panel.textScaleStatus.Parent = Panel.textSection

        for index, option in ipairs({
            {Scale = 0.9, Label = "90%"},
            {Scale = 1, Label = "100%"},
            {Scale = 1.1, Label = "110%"},
        }) do
            local selectedScale = option.Scale
            local selectedLabel = option.Label
            local button = Panel.createSettingsChoice(
                Panel.textSection,
                "TextScale_" .. selectedLabel,
                selectedLabel,
                UDim2.fromOffset(62, 27),
                UDim2.fromOffset(12 + ((index - 1) * 70), 76)
            )
            Panel.textScaleButtons[selectedLabel] = button
            Panel.addConnection(button.MouseButton1Click:Connect(function()
                Panel.setTextScale(selectedScale, selectedLabel)
            end))
        end

        Panel.motionSection = Panel.createSettingsSection(
            "ANIMATION",
            "Choose how quickly panels open and close.",
            112
        )

        Panel.animationStatus = Instance.new("TextLabel")
        Panel.animationStatus.Name = "AnimationStatus"
        Panel.animationStatus.Size = UDim2.new(1, -24, 0, 14)
        Panel.animationStatus.Position = UDim2.fromOffset(14, 53)
        Panel.animationStatus.BackgroundTransparency = 1
        Panel.animationStatus.TextColor3 = Panel.CONFIG.UI.Gray
        Panel.animationStatus.TextSize = 10
        Panel.animationStatus.Font = Enum.Font.Gotham
        Panel.animationStatus.TextXAlignment = Enum.TextXAlignment.Left
        Panel.animationStatus.ZIndex = 883
        Panel.animationStatus.Parent = Panel.motionSection

        for index, speedName in ipairs({"Fast", "Normal", "Smooth"}) do
            local selectedSpeed = speedName
            local button = Panel.createSettingsChoice(
                Panel.motionSection,
                "Animation_" .. selectedSpeed,
                string.upper(selectedSpeed),
                UDim2.fromOffset(62, 27),
                UDim2.fromOffset(12 + ((index - 1) * 70), 76)
            )
            Panel.animationButtons[selectedSpeed] = button
            Panel.addConnection(button.MouseButton1Click:Connect(function()
                Panel.setAnimationSpeed(selectedSpeed)
            end))
        end

        Panel.backgroundSection = Panel.createSettingsSection(
            "BACKGROUND DEPTH",
            "Tune the opacity of the main panel surfaces.",
            112
        )

        Panel.backgroundStatus = Instance.new("TextLabel")
        Panel.backgroundStatus.Name = "BackgroundStatus"
        Panel.backgroundStatus.Size = UDim2.new(1, -24, 0, 14)
        Panel.backgroundStatus.Position = UDim2.fromOffset(14, 53)
        Panel.backgroundStatus.BackgroundTransparency = 1
        Panel.backgroundStatus.TextColor3 = Panel.CONFIG.UI.Gray
        Panel.backgroundStatus.TextSize = 10
        Panel.backgroundStatus.Font = Enum.Font.Gotham
        Panel.backgroundStatus.TextXAlignment = Enum.TextXAlignment.Left
        Panel.backgroundStatus.ZIndex = 883
        Panel.backgroundStatus.Parent = Panel.backgroundSection

        local backgroundOptions = {
            {Name = "Solid", Transparency = 0},
            {Name = "Glass", Transparency = 0.12},
            {Name = "Airy", Transparency = 0.24},
        }
        for index, option in ipairs(backgroundOptions) do
            local selectedMode = option.Name
            local selectedTransparency = option.Transparency
            local button = Panel.createSettingsChoice(
                Panel.backgroundSection,
                "Background_" .. selectedMode,
                string.upper(selectedMode),
                UDim2.fromOffset(62, 27),
                UDim2.fromOffset(12 + ((index - 1) * 70), 76)
            )
            Panel.backgroundButtons[selectedMode] = button
            Panel.addConnection(button.MouseButton1Click:Connect(function()
                Panel.setBackgroundMode(selectedMode, selectedTransparency)
            end))
        end

        Panel.refreshAppearanceControls()
        Panel.keybindDefinitions = {
            {Feature = "ToggleGui", Label = "Toggle panel"},
            {Feature = "Fly", Label = "Fly"},
            {Feature = "InfiniteJump", Label = "Infinite jump"},
            {Feature = "Noclip", Label = "Noclip"},
            {Feature = "Aimbot", Label = "Aimbot"},
            {Feature = "AutoShoot", Label = "Auto shoot"},
            {Feature = "NextTarget", Label = "Next target"},
            {Feature = "AimbotSettings", Label = "Aimbot settings"},
            {Feature = "Highlight", Label = "ESP"},
            {Feature = "AntiAFK", Label = "Anti-AFK"},
            {Feature = "FullBright", Label = "Full bright"},
            {Feature = "ClickTP", Label = "Click teleport"},
            {Feature = "PlayerTP", Label = "Player panel"},
            {Feature = "LocalPlayer", Label = "Local panel"},
        }
        Panel.featureKeyButtons = {}
        local keySectionHeight = 58 + (#Panel.keybindDefinitions * 31)
        Panel.keybindSection = Panel.createSettingsSection(
            "KEYBINDINGS",
            "Click a key, then press a new keyboard key. Escape cancels.",
            keySectionHeight
        )
        for index, definition in ipairs(Panel.keybindDefinitions) do
            local rowY = 54 + ((index - 1) * 31)
            local label = Instance.new("TextLabel")
            label.Name = "KeyLabel_" .. definition.Feature
            label.Size = UDim2.new(1, -104, 0, 25)
            label.Position = UDim2.fromOffset(14, rowY)
            label.BackgroundTransparency = 1
            label.Text = definition.Label
            label.TextColor3 = Panel.CONFIG.UI.White
            label.TextSize = 11
            label.Font = Enum.Font.Gotham
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.ZIndex = 884
            label.Parent = Panel.keybindSection

            local keyButton = Panel.createSettingsChoice(
                Panel.keybindSection,
                "Key_" .. definition.Feature,
                Panel.getKeyDisplay(Panel.CONFIG.FeatureKeys[definition.Feature]),
                UDim2.fromOffset(82, 25),
                UDim2.new(1, -94, 0, rowY)
            )
            Panel.featureKeyButtons[definition.Feature] = keyButton
            Panel.addConnection(keyButton.MouseButton1Click:Connect(function()
                if Panel.startKeyCapture then
                    Panel.startKeyCapture(definition.Feature)
                end
            end))
        end

        Panel.appearanceReadyForSave = true
    end

    Panel.buildAppearanceSettings()

    Panel.updateSettingsCanvas = function()
        if Panel.settingsScroll and Panel.settingsLayout then
            Panel.settingsScroll.CanvasSize = UDim2.fromOffset(0, Panel.settingsLayout.AbsoluteContentSize.Y + 16)
        end
    end
    Panel.addConnection(Panel.settingsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Panel.updateSettingsCanvas))
    Panel.updateSettingsCanvas()

    Panel.localFrame = Instance.new("Frame")
    Panel.localFrame.Name = "LocalPlayerPanel"
    Panel.localFrame.Size = UDim2.fromOffset(Panel.CONFIG.UI.LocalSize.X, Panel.CONFIG.UI.LocalSize.Y)
    Panel.localFrame.Position = Panel.CONFIG.UI.LocalPosition
    Panel.localFrame.BackgroundColor3 = Panel.CONFIG.UI.Panel
    Panel.localFrame.BorderSizePixel = 0
    Panel.localFrame.Visible = false
    Panel.localFrame.ZIndex = 900
    Panel.localFrame.Parent = Panel.gui
    Panel.addCorner(Panel.localFrame, Panel.CONFIG.UI.CornerRadius)
    Panel.applySciFiSurface(Panel.localFrame)
    Panel.localTitle = Instance.new("TextLabel")
    Panel.localTitle.Name = "LocalTitle"
    Panel.localTitle.Size = UDim2.new(1, -20, 0, 34)
    Panel.localTitle.Position = UDim2.fromOffset(10, 8)
    Panel.localTitle.BackgroundTransparency = 1
    Panel.localTitle.Text = "LOCAL PLAYER"
    Panel.localTitle.TextColor3 = Color3.fromRGB(217, 95, 2)
    Panel.localTitle.TextSize = 18
    Panel.localTitle.Font = Enum.Font.GothamBold
    Panel.localTitle.TextXAlignment = Enum.TextXAlignment.Left
    Panel.localTitle.ZIndex = 901
    Panel.localTitle.Parent = Panel.localFrame
    Panel.localScroll = Instance.new("ScrollingFrame")
    Panel.localScroll.Name = "Scroll"
    Panel.localScroll.Size = UDim2.new(1, -16, 1, -52)
    Panel.localScroll.Position = UDim2.fromOffset(8, 44)
    Panel.localScroll.BackgroundTransparency = 1
    Panel.localScroll.BorderSizePixel = 0
    Panel.localScroll.ScrollBarThickness = 5
    Panel.localScroll.CanvasSize = UDim2.fromOffset(0, 0)
    Panel.localScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
    Panel.localScroll.ZIndex = 901
    Panel.localScroll.Parent = Panel.localFrame
    Panel.localLayout = Instance.new("UIListLayout")
    Panel.localLayout.Padding = UDim.new(0, 8)
    Panel.localLayout.SortOrder = Enum.SortOrder.LayoutOrder
    Panel.localLayout.Parent = Panel.localScroll
    Panel.addPadding(Panel.localScroll, 4, 4, 4, 8)
    Panel.localButtonCount = 0
    Panel.createLocalButton = function(text, keyCode)
        Panel.localButtonCount += 1
        local button = Panel.createButton(Panel.localScroll, text, keyCode)
        button.Size = UDim2.new(1, -8, 0, 40)
        button.LayoutOrder = Panel.localButtonCount
        button.ZIndex = 902
        return button
    end
    Panel.createSectionHeader = function(text)
        Panel.localButtonCount += 1
        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, -8, 0, 22)
        header.BackgroundTransparency = 1
        header.Text = text
        header.TextColor3 = Color3.fromRGB(217, 95, 2)
        header.TextSize = 12
        header.Font = Enum.Font.GothamBold
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.LayoutOrder = Panel.localButtonCount
        header.ZIndex = 902
        header.Parent = Panel.localScroll
        return header
    end
    Panel.createNumberBox = function(placeholder, initialValue)
        Panel.localButtonCount += 1
        local container = Instance.new("Frame")
        container.Name = string.gsub(placeholder, "%s+", "") .. "Control"
        container.Size = UDim2.new(1, -8, 0, 56)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.LayoutOrder = Panel.localButtonCount
        container.ZIndex = 902
        container.Parent = Panel.localScroll
        local fieldLabel = Instance.new("TextLabel")
        fieldLabel.Name = "FieldLabel"
        fieldLabel.Size = UDim2.new(1, -8, 0, 14)
        fieldLabel.Position = UDim2.fromOffset(2, 0)
        fieldLabel.BackgroundTransparency = 1
        fieldLabel.Text = string.upper(placeholder)
        fieldLabel.TextColor3 = Panel.CONFIG.UI.Orange
        fieldLabel.TextSize = 10
        fieldLabel.Font = Enum.Font.GothamBold
        fieldLabel.TextXAlignment = Enum.TextXAlignment.Left
        fieldLabel.ZIndex = 903
        fieldLabel.Parent = container
        local box = Instance.new("TextBox")
        box.Name = string.gsub(placeholder, "%s+", "") .. "Input"
        box.Size = UDim2.new(1, -8, 0, 36)
        box.Position = UDim2.fromOffset(0, 16)
        box.BackgroundColor3 = Panel.CONFIG.UI.Darker
        box.TextColor3 = Panel.CONFIG.UI.White
        box.PlaceholderText = "Enter number"
        box.PlaceholderColor3 = Panel.CONFIG.UI.Gray
        box.Text = tostring(initialValue)
        box.TextSize = 13
        box.Font = Enum.Font.Gotham
        box.ClearTextOnFocus = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.ZIndex = 903
        box.Parent = container
        Panel.addCorner(box, 7)
        Panel.addStroke(box, Color3.fromRGB(255, 255, 255), 0.58, 1)
        Panel.addPadding(box, 10, 10, 0, 0)
        return box
    end
    Panel.walkSpeedToggle = Panel.createLocalButton("WalkSpeed: OFF", nil)
    Panel.walkSpeedInput = Panel.createNumberBox("WalkSpeed", Panel.state.WalkSpeed)
    Panel.jumpPowerToggle = Panel.createLocalButton("JumpPower: OFF", nil)
    Panel.jumpPowerInput = Panel.createNumberBox("JumpPower", Panel.state.JumpPower)
    Panel.separatorSlot = Instance.new("Frame")
    Panel.separatorSlot.Name = "Separator"
    Panel.separatorSlot.Size = UDim2.new(1, -8, 0, 14)
    Panel.separatorSlot.BackgroundTransparency = 1
    Panel.separatorSlot.LayoutOrder = Panel.localButtonCount + 1
    Panel.separatorSlot.ZIndex = 902
    Panel.separatorSlot.Parent = Panel.localScroll
    Panel.separator = Instance.new("Frame")
    Panel.separator.Size = UDim2.new(1, 0, 0, 1)
    Panel.separator.AnchorPoint = Vector2.new(0, 0.5)
    Panel.separator.Position = UDim2.fromScale(0, 0.5)
    Panel.separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Panel.separator.BackgroundTransparency = 0.68
    Panel.separator.BorderSizePixel = 0
    Panel.separator.ZIndex = 903
    Panel.separator.Parent = Panel.separatorSlot
    Panel.localButtonCount += 1
    Panel.flySpeedInput = Panel.createNumberBox("FlySpeed", Panel.state.FlySpeed)
    Panel.freecamSpeedInput = Panel.createNumberBox("Freecam Speed", Panel.state.FreecamSpeed)
    Panel.antiAFKButton = Panel.createLocalButton("Anti-AFK: OFF", Panel.CONFIG.FeatureKeys.AntiAFK)
    Panel.clickTPButton = Panel.createLocalButton("Click TP: OFF", Panel.CONFIG.FeatureKeys.ClickTP)
    Panel.fullBrightButton = Panel.createLocalButton("FullBright: OFF", Panel.CONFIG.FeatureKeys.FullBright)
    Panel.performanceHeader = Instance.new("TextLabel")
    Panel.performanceHeader.Name = "PerformanceHeader"
    Panel.performanceHeader.Size = UDim2.new(1, -8, 0, 22)
    Panel.performanceHeader.BackgroundTransparency = 1
    Panel.performanceHeader.Text = "PERFORMANCE"
    Panel.performanceHeader.TextColor3 = Panel.CONFIG.UI.White
    Panel.performanceHeader.TextSize = 12
    Panel.performanceHeader.Font = Enum.Font.GothamBold
    Panel.performanceHeader.TextXAlignment = Enum.TextXAlignment.Left
    Panel.localButtonCount += 1
    Panel.performanceHeader.LayoutOrder = Panel.localButtonCount
    Panel.performanceHeader.ZIndex = 902
    Panel.performanceHeader.Parent = Panel.localScroll
    Panel.performanceFrame = Instance.new("Frame")
    Panel.performanceFrame.Name = "Performance"
    Panel.performanceFrame.Size = UDim2.new(1, -8, 0, 42)
    Panel.performanceFrame.BackgroundColor3 = Panel.CONFIG.UI.Darker
    Panel.performanceFrame.BorderSizePixel = 0
    Panel.localButtonCount += 1
    Panel.performanceFrame.LayoutOrder = Panel.localButtonCount
    Panel.performanceFrame.ZIndex = 902
    Panel.performanceFrame.Parent = Panel.localScroll
    Panel.addCorner(Panel.performanceFrame, 7)
    Panel.addStroke(Panel.performanceFrame, Color3.fromRGB(255, 255, 255), 0.68, 1)
    Panel.fpsLabel = Instance.new("TextLabel")
    Panel.fpsLabel.Name = "FPS"
    Panel.fpsLabel.Size = UDim2.new(0.5, -4, 1, 0)
    Panel.fpsLabel.Position = UDim2.fromOffset(8, 0)
    Panel.fpsLabel.BackgroundTransparency = 1
    Panel.fpsLabel.Text = "FPS: --"
    Panel.fpsLabel.TextColor3 = Panel.CONFIG.UI.Green
    Panel.fpsLabel.TextSize = 12
    Panel.fpsLabel.Font = Enum.Font.GothamBold
    Panel.fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
    Panel.fpsLabel.ZIndex = 903
    Panel.fpsLabel.Parent = Panel.performanceFrame
    Panel.pingLabel = Instance.new("TextLabel")
    Panel.pingLabel.Name = "Ping"
    Panel.pingLabel.Size = UDim2.new(0.5, -8, 1, 0)
    Panel.pingLabel.Position = UDim2.new(0.5, 0, 0, 0)
    Panel.pingLabel.BackgroundTransparency = 1
    Panel.pingLabel.Text = "PING: --"
    Panel.pingLabel.TextColor3 = Panel.CONFIG.UI.Yellow
    Panel.pingLabel.TextSize = 12
    Panel.pingLabel.Font = Enum.Font.GothamBold
    Panel.pingLabel.TextXAlignment = Enum.TextXAlignment.Right
    Panel.pingLabel.ZIndex = 903
    Panel.pingLabel.Parent = Panel.performanceFrame
    Panel.PANEL_EMOTES = {
        {Key = "Panel_TakeTheL", Label = "Elka / Take The L", Id = 105367539610328},
        {Key = "Panel_ChillFloat", Label = "Siedzenie w powietrzu", Id = 134795656394655},
        {Key = "Panel_MM2FakeDead", Label = "MM2 Fake Dead", Id = 83548980186247},
    }
    Panel.activeEmoteTrack = nil
    Panel.activeEmoteAnimation = nil
    Panel.registerPanelEmotes = nil
    Panel.playPanelEmote = nil
    Panel.emoteHeader = Panel.createSectionHeader("ANIMATIONS / EMOTES")
    Panel.emoteHeader.LayoutOrder = Panel.localButtonCount
    for _, emote in ipairs(Panel.PANEL_EMOTES) do
        local selectedEmote = emote
        local button = Panel.createLocalButton(selectedEmote.Label, nil)
        Panel.addConnection(button.MouseButton1Click:Connect(function()
            Panel.safeCall("emote button " .. selectedEmote.Label, Panel.playPanelEmote, selectedEmote)
        end))
    end
    Panel.updateLocalCanvas = function()
        local contentHeight = Panel.localLayout.AbsoluteContentSize.Y + 16
        Panel.localScroll.CanvasSize = UDim2.fromOffset(0, contentHeight)
    end
    Panel.addConnection(Panel.localLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Panel.updateLocalCanvas))
    Panel.updateLocalCanvas()
    Panel.TELEPORT_COOLDOWN = 0.1
    Panel.lastTeleportAt = -math.huge
    Panel.consumeTeleportCooldown = function()
        local now = os.clock()
        if now - Panel.lastTeleportAt < Panel.TELEPORT_COOLDOWN then
            return false
        end
        Panel.lastTeleportAt = now
        return true
    end
    Panel.playerTPFrame = Instance.new("Frame")
    Panel.playerTPFrame.Name = "PlayerTPPanel"
    Panel.playerTPFrame.Size = UDim2.fromOffset(Panel.CONFIG.UI.PlayerTPSize.X, Panel.CONFIG.UI.PlayerTPSize.Y)
    Panel.playerTPFrame.Position = Panel.CONFIG.UI.PlayerTPPosition
    Panel.playerTPFrame.BackgroundColor3 = Panel.CONFIG.UI.Panel
    Panel.playerTPFrame.BorderSizePixel = 0
    Panel.playerTPFrame.Visible = false
    Panel.playerTPFrame.ZIndex = 850
    Panel.playerTPFrame.Parent = Panel.gui
    Panel.addCorner(Panel.playerTPFrame, Panel.CONFIG.UI.CornerRadius)
    Panel.applySciFiSurface(Panel.playerTPFrame)
    Panel.playerTPTitle = Instance.new("TextLabel")
    Panel.playerTPTitle.Name = "Title"
    Panel.playerTPTitle.Size = UDim2.new(1, -20, 0, 34)
    Panel.playerTPTitle.Position = UDim2.fromOffset(10, 8)
    Panel.playerTPTitle.BackgroundTransparency = 1
    Panel.playerTPTitle.Text = "PLAYER TELEPORT"
    Panel.playerTPTitle.TextColor3 = Color3.fromRGB(217, 95, 2)
    Panel.playerTPTitle.TextSize = 18
    Panel.playerTPTitle.Font = Enum.Font.GothamBold
    Panel.playerTPTitle.TextXAlignment = Enum.TextXAlignment.Left
    Panel.playerTPTitle.ZIndex = 851
    Panel.playerTPTitle.Parent = Panel.playerTPFrame
    Panel.playerTPScroll = Instance.new("ScrollingFrame")
    Panel.playerTPScroll.Name = "Scroll"
    Panel.playerTPScroll.Size = UDim2.new(1, -16, 1, -50)
    Panel.playerTPScroll.Position = UDim2.fromOffset(8, 44)
    Panel.playerTPScroll.BackgroundTransparency = 1
    Panel.playerTPScroll.BorderSizePixel = 0
    Panel.playerTPScroll.ScrollBarThickness = 5
    Panel.playerTPScroll.CanvasSize = UDim2.fromOffset(0, 0)
    Panel.playerTPScroll.ZIndex = 851
    Panel.playerTPScroll.Parent = Panel.playerTPFrame
    Panel.playerTPLayout = Instance.new("UIListLayout")
    Panel.playerTPLayout.Padding = UDim.new(0, 6)
    Panel.playerTPLayout.SortOrder = Enum.SortOrder.LayoutOrder
    Panel.playerTPLayout.Parent = Panel.playerTPScroll
    Panel.addPadding(Panel.playerTPScroll, 4, 4, 4, 8)
    Panel.aimLabFrame = Instance.new("Frame")
    Panel.aimLabFrame.Name = "AimLabPanel"
    Panel.aimLabFrame.Size = UDim2.fromOffset(292, 455)
    Panel.aimLabFrame.Position = UDim2.fromOffset(871, 120)
    Panel.aimLabFrame.BackgroundColor3 = Panel.CONFIG.UI.Panel
    Panel.aimLabFrame.BorderSizePixel = 0
    Panel.aimLabFrame.Visible = false
    Panel.aimLabFrame.ZIndex = 870
    Panel.aimLabFrame.Parent = Panel.gui
    Panel.addCorner(Panel.aimLabFrame, Panel.CONFIG.UI.CornerRadius)
    Panel.applySciFiSurface(Panel.aimLabFrame)

    Panel.aimLabTitle = Instance.new("TextLabel")
    Panel.aimLabTitle.Name = "Title"
    Panel.aimLabTitle.Size = UDim2.new(1, -54, 0, 34)
    Panel.aimLabTitle.Position = UDim2.fromOffset(12, 8)
    Panel.aimLabTitle.BackgroundTransparency = 1
    Panel.aimLabTitle.Text = "AIMBOT // TARGETING"
    Panel.aimLabTitle.TextColor3 = Panel.CONFIG.UI.Orange
    Panel.aimLabTitle.TextSize = 18
    Panel.aimLabTitle.Font = Enum.Font.GothamBold
    Panel.aimLabTitle.TextXAlignment = Enum.TextXAlignment.Left
    Panel.aimLabTitle.ZIndex = 1001
    Panel.aimLabTitle.Parent = Panel.aimLabFrame

    Panel.aimLabCloseButton = Instance.new("TextButton")
    Panel.aimLabCloseButton.Name = "Close"
    Panel.aimLabCloseButton.Size = UDim2.fromOffset(30, 30)
    Panel.aimLabCloseButton.Position = UDim2.new(1, -40, 0, 8)
    Panel.aimLabCloseButton.BackgroundColor3 = Panel.CONFIG.UI.Button
    Panel.aimLabCloseButton.BorderSizePixel = 0
    Panel.aimLabCloseButton.Text = "X"
    Panel.aimLabCloseButton.TextColor3 = Panel.CONFIG.UI.White
    Panel.aimLabCloseButton.TextSize = 14
    Panel.aimLabCloseButton.Font = Enum.Font.GothamBold
    Panel.aimLabCloseButton.ZIndex = 1002
    Panel.aimLabCloseButton.Parent = Panel.aimLabFrame
    Panel.addCorner(Panel.aimLabCloseButton, 7)
    Panel.addStroke(Panel.aimLabCloseButton, Color3.new(1, 1, 1), 0.55, 1)

    Panel.aimLabStatus = Instance.new("TextLabel")
    Panel.aimLabStatus.Name = "ModeStatus"
    Panel.aimLabStatus.Size = UDim2.new(1, -24, 0, 26)
    Panel.aimLabStatus.Position = UDim2.fromOffset(12, 48)
    Panel.aimLabStatus.BackgroundColor3 = Panel.CONFIG.UI.Darker
    Panel.aimLabStatus.BorderSizePixel = 0
    Panel.aimLabStatus.Text = "AIMBOT • READY"
    Panel.aimLabStatus.TextColor3 = Panel.CONFIG.UI.Green
    Panel.aimLabStatus.TextSize = 11
    Panel.aimLabStatus.Font = Enum.Font.GothamBold
    Panel.aimLabStatus.ZIndex = 1001
    Panel.aimLabStatus.Parent = Panel.aimLabFrame
    Panel.addCorner(Panel.aimLabStatus, 6)
    Panel.addStroke(Panel.aimLabStatus, Color3.new(1, 1, 1), 0.8, 1)

    Panel.aimLabTarget = Instance.new("TextLabel")
    Panel.aimLabTarget.Name = "TargetInfo"
    Panel.aimLabTarget.Size = UDim2.new(1, -24, 0, 38)
    Panel.aimLabTarget.Position = UDim2.fromOffset(12, 82)
    Panel.aimLabTarget.BackgroundColor3 = Panel.CONFIG.UI.Darker
    Panel.aimLabTarget.BorderSizePixel = 0
    Panel.aimLabTarget.Text = "TARGET: NONE"
    Panel.aimLabTarget.TextColor3 = Panel.CONFIG.UI.Gray
    Panel.aimLabTarget.TextSize = 12
    Panel.aimLabTarget.Font = Enum.Font.GothamBold
    Panel.aimLabTarget.TextXAlignment = Enum.TextXAlignment.Left
    Panel.aimLabTarget.ZIndex = 1001
    Panel.aimLabTarget.Parent = Panel.aimLabFrame
    Panel.addCorner(Panel.aimLabTarget, 6)
    Panel.addPadding(Panel.aimLabTarget, 10, 8, 0, 0)
    Panel.addStroke(Panel.aimLabTarget, Color3.new(1, 1, 1), 0.82, 1)

    Panel.aimLabMasterButton, Panel.aimLabMasterText = Panel.createButton(Panel.aimLabFrame, "AIMBOT: OFF", nil)
    Panel.aimLabMasterButton.Name = "AimAssistToggle"
    Panel.aimLabMasterButton.Position = UDim2.fromOffset(12, 130)

    Panel.aimLabFOVButton, Panel.aimLabFOVText = Panel.createButton(Panel.aimLabFrame, "FOV FILTER: ON", nil)
    Panel.aimLabFOVButton.Name = "FOVFilterToggle"
    Panel.aimLabFOVButton.Position = UDim2.fromOffset(12, 174)

    Panel.aimLabPriorityButton, Panel.aimLabPriorityText = Panel.createButton(Panel.aimLabFrame, "PRIORITY: SCREEN CENTER", nil)
    Panel.aimLabPriorityButton.Name = "TargetPriorityToggle"
    Panel.aimLabPriorityButton.Position = UDim2.fromOffset(12, 218)

    Panel.aimLabLineOfSightButton, Panel.aimLabLineOfSightText = Panel.createButton(Panel.aimLabFrame, "LINE OF SIGHT: ON", nil)
    Panel.aimLabLineOfSightButton.Name = "LineOfSightToggle"
    Panel.aimLabLineOfSightButton.Position = UDim2.fromOffset(12, 262)

    Panel.createAimLabValueLabel = function(name, text, position)
        local label = Instance.new("TextLabel")
        label.Name = name
        label.Size = UDim2.fromOffset(142, 24)
        label.Position = position
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Panel.CONFIG.UI.White
        label.TextSize = 11
        label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.ZIndex = 1002
        label.Parent = Panel.aimLabFrame
        return label
    end

    Panel.createAimLabStepButton = function(name, text, position)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Size = UDim2.fromOffset(38, 30)
        button.Position = position
        button.BackgroundColor3 = Panel.CONFIG.UI.Button
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = text
        button.TextColor3 = Panel.CONFIG.UI.White
        button.TextSize = 18
        button.Font = Enum.Font.GothamBold
        button.ZIndex = 1002
        button.Parent = Panel.aimLabFrame
        Panel.addCorner(button, 6)
        Panel.addStroke(button, Color3.new(1, 1, 1), 0.55, 1)
        Panel.addConnection(button.MouseEnter:Connect(function()
            Panel.TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundColor3 = Panel.CONFIG.UI.ButtonHover
            }):Play()
        end))
        Panel.addConnection(button.MouseLeave:Connect(function()
            Panel.TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundColor3 = Panel.CONFIG.UI.Button
            }):Play()
        end))
        return button
    end

    Panel.aimLabSmoothnessLabel = Panel.createAimLabValueLabel(
        "SmoothnessValue",
        "SMOOTHNESS: 100%",
        UDim2.fromOffset(75, 310)
    )
    Panel.aimLabSmoothnessDown = Panel.createAimLabStepButton(
        "SmoothnessDown",
        "−",
        UDim2.fromOffset(28, 307)
    )
    Panel.aimLabSmoothnessUp = Panel.createAimLabStepButton(
        "SmoothnessUp",
        "+",
        UDim2.fromOffset(226, 307)
    )

    Panel.aimLabFOVLabel = Panel.createAimLabValueLabel(
        "FOVRadiusValue",
        "FOV RADIUS: 190 PX",
        UDim2.fromOffset(75, 354)
    )
    Panel.aimLabFOVDown = Panel.createAimLabStepButton(
        "FOVRadiusDown",
        "−",
        UDim2.fromOffset(28, 351)
    )
    Panel.aimLabFOVUp = Panel.createAimLabStepButton(
        "FOVRadiusUp",
        "+",
        UDim2.fromOffset(226, 351)
    )

    Panel.aimLabRingButton, Panel.aimLabRingText = Panel.createButton(Panel.aimLabFrame, "FOV RING: ON", nil)
    Panel.aimLabRingButton.Name = "FOVRingToggle"
    Panel.aimLabRingButton.Position = UDim2.fromOffset(12, 394)

    Panel.aimLabHint = Instance.new("TextLabel")
    Panel.aimLabHint.Name = "Hint"
    Panel.aimLabHint.Size = UDim2.new(1, -24, 0, 14)
    Panel.aimLabHint.Position = UDim2.fromOffset(12, 438)
    Panel.aimLabHint.BackgroundTransparency = 1
    Panel.aimLabHint.Text = "X  Toggle  •  C  Next target  •  RightAlt  Settings"
    Panel.aimLabHint.TextColor3 = Panel.CONFIG.UI.Gray
    Panel.aimLabHint.TextSize = 9
    Panel.aimLabHint.Font = Enum.Font.Gotham
    Panel.aimLabHint.TextWrapped = true
    Panel.aimLabHint.ZIndex = 1001
    Panel.aimLabHint.Parent = Panel.aimLabFrame

    Panel.aimLabFOVCircle = Instance.new("Frame")
    Panel.aimLabFOVCircle.Name = "AimLabFOVCircle"
    Panel.aimLabFOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    Panel.aimLabFOVCircle.Size = UDim2.fromOffset(
        Panel.CONFIG.Aimbot.FOVRadius * 2,
        Panel.CONFIG.Aimbot.FOVRadius * 2
    )
    Panel.aimLabFOVCircle.BackgroundTransparency = 1
    Panel.aimLabFOVCircle.BorderSizePixel = 0
    Panel.aimLabFOVCircle.Visible = false
    Panel.aimLabFOVCircle.ZIndex = 950
    Panel.aimLabFOVCircle.Parent = Panel.gui
    Panel.addCorner(Panel.aimLabFOVCircle, 999)
    Panel.aimLabFOVStroke = Panel.addStroke(
        Panel.aimLabFOVCircle,
        Panel.CONFIG.UI.Orange,
        0.12,
        1.5
    )
    Panel.aimTargetMarker = Instance.new("Frame")
    Panel.aimTargetMarker.Name = "StudioNPCTargetMarker"
    Panel.aimTargetMarker.AnchorPoint = Vector2.new(0.5, 0.5)
    Panel.aimTargetMarker.Size = UDim2.fromOffset(16, 16)
    Panel.aimTargetMarker.BackgroundTransparency = 1
    Panel.aimTargetMarker.Visible = false
    Panel.aimTargetMarker.ZIndex = 960
    Panel.aimTargetMarker.Parent = Panel.gui
    Panel.addCorner(Panel.aimTargetMarker, 999)
    Panel.aimTargetMarkerStroke = Panel.addStroke(Panel.aimTargetMarker, Panel.CONFIG.UI.Orange, 0, 2)

    Panel.PANEL_OPEN_INFO = TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    Panel.PANEL_CLOSE_INFO = TweenInfo.new(0.40, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    Panel.panelAppearance = {}
    Panel.panelTweens = {}
    Panel.panelTargetVisibility = {}
    Panel.panelGeneration = {}
    Panel.capturePanelAppearance = function(panel)
        Panel.panelAppearance[panel] = Panel.panelAppearance[panel] or {Size = panel.Size, Properties = {}}
        local cache = Panel.panelAppearance[panel].Properties
        local function capture(instance)
            if cache[instance] then
                return
            end
            local values = {}
            if instance:IsA("GuiObject") then
                values.BackgroundTransparency = instance.BackgroundTransparency
                if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
                    values.TextTransparency = instance.TextTransparency
                    values.TextStrokeTransparency = instance.TextStrokeTransparency
                end
                if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
                    values.ImageTransparency = instance.ImageTransparency
                end
            elseif instance:IsA("UIStroke") then
                values.Transparency = instance.Transparency
            end
            if next(values) then
                cache[instance] = values
            end
        end
        capture(panel)
        for _, descendant in ipairs(panel:GetDescendants()) do
            capture(descendant)
        end
    end
    Panel.cancelPanelTweens = function(panel)
        local active = Panel.panelTweens[panel]
        if active then
            for _, tween in ipairs(active) do
                pcall(function()
                    tween:Cancel()
                end)
            end
        end
        Panel.panelTweens[panel] = {}
    end
    Panel.setPanelTransparency = function(panel, transparency)
        Panel.capturePanelAppearance(panel)
        for instance, originals in pairs(Panel.panelAppearance[panel].Properties) do
            if instance and instance.Parent then
                for property, originalValue in pairs(originals) do
                    if property == "BackgroundTransparency" or property == "TextTransparency"
                        or property == "TextStrokeTransparency" or property == "ImageTransparency"
                        or property == "Transparency" then
                        pcall(function()
                            instance[property] = transparency == 1 and 1 or originalValue
                        end)
                    end
                end
            end
        end
    end
    Panel.animatePanel = function(panel, shouldShow)
        if not panel or not panel.Parent then
            return
        end
        Panel.capturePanelAppearance(panel)
        Panel.panelTargetVisibility[panel] = shouldShow
        Panel.panelGeneration[panel] = (Panel.panelGeneration[panel] or 0) + 1
        local generation = Panel.panelGeneration[panel]
        Panel.cancelPanelTweens(panel)
        local info = Panel.panelAppearance[panel]
        local sizeTweenInfo = shouldShow and Panel.PANEL_OPEN_INFO or Panel.PANEL_CLOSE_INFO
        if shouldShow then
            if not panel.Visible then
                panel.Size = UDim2.fromOffset(0, 0)
                panel.Visible = true
                Panel.setPanelTransparency(panel, 1)
            end
        end
        local tweens = Panel.panelTweens[panel]
        local panelGoal = {Size = shouldShow and info.Size or UDim2.fromOffset(0, 0)}
        local sizeTween = Panel.TweenService:Create(panel, sizeTweenInfo, panelGoal)
        table.insert(tweens, sizeTween)
        for instance, originalValues in pairs(info.Properties) do
            if instance and instance.Parent then
                local goal = {}
                for property, originalValue in pairs(originalValues) do
                    if property == "BackgroundTransparency" or property == "TextTransparency"
                        or property == "TextStrokeTransparency" or property == "ImageTransparency"
                        or property == "Transparency" then
                        goal[property] = shouldShow and originalValue or 1
                    end
                end
                if next(goal) then
                    local tween = Panel.TweenService:Create(instance, sizeTweenInfo, goal)
                    table.insert(tweens, tween)
                    tween:Play()
                end
            end
        end
        sizeTween:Play()
        task.spawn(function()
            sizeTween.Completed:Wait()
            if Panel.panelGeneration[panel] ~= generation then
                return
            end
            if not shouldShow then
                panel.Visible = false
            end
        end)
    end
    Panel.togglePanel = function(panel)
        local showing = Panel.panelTargetVisibility[panel]
        if showing == nil then
            showing = panel.Visible
        end
        Panel.animatePanel(panel, not showing)
    end
    Panel.guiVisible = true
    Panel.localWasVisibleBeforeGuiHide = false
    Panel.playerTPWasVisibleBeforeGuiHide = false
    Panel.aimLabWasVisibleBeforeGuiHide = false
    Panel.settingsWasVisibleBeforeGuiHide = false
    Panel.toggleGuiVisibility = function()
        if Panel.guiVisible then
            Panel.guiVisible = false
            Panel.localWasVisibleBeforeGuiHide = Panel.panelTargetVisibility[Panel.localFrame] == true or Panel.localFrame.Visible
            Panel.playerTPWasVisibleBeforeGuiHide = Panel.panelTargetVisibility[Panel.playerTPFrame] == true or Panel.playerTPFrame.Visible
            Panel.aimLabWasVisibleBeforeGuiHide = Panel.panelTargetVisibility[Panel.aimLabFrame] == true or Panel.aimLabFrame.Visible
            Panel.settingsWasVisibleBeforeGuiHide = Panel.panelTargetVisibility[Panel.settingsFrame] == true or Panel.settingsFrame.Visible
            Panel.animatePanel(Panel.mainFrame, false)
            if Panel.localWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.localFrame, false)
            end
            if Panel.playerTPWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.playerTPFrame, false)
            end
            if Panel.aimLabWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.aimLabFrame, false)
            end
            if Panel.settingsWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.settingsFrame, false)
            end
            task.delay(Panel.PANEL_CLOSE_INFO.Time + 0.05, function()
                if not Panel.guiVisible and Panel.gui and Panel.gui.Parent then
                    Panel.gui.Enabled = false
                end
            end)
        else
            Panel.guiVisible = true
            Panel.gui.Enabled = true
            Panel.animatePanel(Panel.mainFrame, true)
            if Panel.localWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.localFrame, true)
            end
            if Panel.playerTPWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.playerTPFrame, true)
            end
            if Panel.aimLabWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.aimLabFrame, true)
            end
            if Panel.settingsWasVisibleBeforeGuiHide then
                Panel.animatePanel(Panel.settingsFrame, true)
            end
        end
    end
    Panel.getCharacterParts = function()
        Panel.Character = Panel.LocalPlayer.Character or Panel.LocalPlayer.CharacterAdded:Wait()
        if not Panel.Character then
            return false
        end
        Panel.Humanoid = Panel.Character:FindFirstChildOfClass("Humanoid")
        Panel.HumanoidRootPart = Panel.Character:FindFirstChild("HumanoidRootPart")
        return Panel.Humanoid ~= nil and Panel.HumanoidRootPart ~= nil
    end
    Panel.isCharacterReady = function()
        return Panel.Character
            and Panel.Character.Parent
            and Panel.Humanoid
            and Panel.Humanoid.Parent
            and Panel.HumanoidRootPart
            and Panel.HumanoidRootPart.Parent
    end
    Panel.registerPanelEmotes = function(emote)
        if not Panel.Humanoid or not Panel.Humanoid.Parent then
            return nil
        end

        -- GetAppliedDescription() is the supported Humanoid API. It returns a
        -- description snapshot; changing that snapshot does not register emotes
        -- on the server-owned character from a client LocalScript.
        local description = Panel.safeCall("get applied HumanoidDescription", function()
            return Panel.Humanoid:GetAppliedDescription()
        end)
        if not description then
            warn("[MegaPanel V14] Could not read the applied HumanoidDescription.")
            return nil
        end

        local emoteMap = Panel.safeCall("read HumanoidDescription emotes", function()
            return description:GetEmotes()
        end)
        if type(emoteMap) ~= "table" then
            warn("[MegaPanel V14] Could not read the current emote list.")
            return nil
        end

        for name, ids in pairs(emoteMap) do
            if type(ids) == "table" then
                for _, assetId in ipairs(ids) do
                    if tonumber(assetId) == emote.Id then
                        return name
                    end
                end
            end
        end

        warn(("[MegaPanel V14] '%s' (ID %s) is not in the current avatar emote catalog. A client LocalScript cannot add it to the server-owned character.")
            :format(emote.Label, tostring(emote.Id)))
        return nil
    end
    Panel.playPanelEmote = function(emote)
        if not Panel.isCharacterReady() then
            warn("[MegaPanel V14] Cannot play emote; character is not ready.")
            return
        end

        local requestHumanoid = Panel.Humanoid

        if Panel.activeEmoteTrack then
            pcall(function()
                Panel.activeEmoteTrack:Stop(0.12)
                Panel.activeEmoteTrack:Destroy()
            end)
            Panel.activeEmoteTrack = nil
        end

        if Panel.activeEmoteAnimation then
            Panel.activeEmoteAnimation:Destroy()
            Panel.activeEmoteAnimation = nil
        end

        local emoteName = Panel.registerPanelEmotes(emote)
        if not emoteName then
            return
        end

        local played = Panel.safeCall("play catalog emote " .. emote.Label, function()
            return requestHumanoid:PlayEmoteAsync(emoteName)
        end)

        if played ~= true then
            warn(("[MegaPanel V14] Roblox could not play '%s' (ID %s). Check the emote asset permissions and whether this experience allows user emotes.")
                :format(emote.Label, tostring(emote.Id)))
        end
    end
    Panel.snapshotGameMovementValues = function()
        if not Panel.isCharacterReady() then
            return
        end
        Panel.gameWalkSpeed = Panel.Humanoid.WalkSpeed
        Panel.gameJumpPower = Panel.Humanoid.JumpPower
        Panel.gameUseJumpPower = Panel.Humanoid.UseJumpPower
    end
    Panel.applyWalkSpeed = function()
        if not Panel.isCharacterReady() then
            return
        end
        if Panel.state.WalkSpeedEnabled then
            Panel.Humanoid.WalkSpeed = Panel.state.WalkSpeed
        else
            Panel.Humanoid.WalkSpeed = Panel.gameWalkSpeed
        end
    end
    Panel.setWalkSpeed = function(value)
        value = tonumber(value)
        if not value then
            Panel.walkSpeedInput.Text = tostring(Panel.state.WalkSpeed)
            return
        end
        value = math.clamp(value, Panel.CONFIG.WalkSpeed.Min, Panel.CONFIG.WalkSpeed.Max)
        Panel.state.WalkSpeed = value
        Panel.walkSpeedInput.Text = tostring(value)
        Panel.state.WalkSpeedEnabled = true
        Panel.setButtonState(Panel.walkSpeedToggle, true, "WalkSpeed: ON")
        Panel.applyWalkSpeed()
    end
    Panel.applyJumpPower = function()
        if not Panel.isCharacterReady() then
            return
        end
        if Panel.state.JumpPowerEnabled then
            Panel.Humanoid.UseJumpPower = true
            Panel.Humanoid.JumpPower = Panel.state.JumpPower
        else
            Panel.Humanoid.UseJumpPower = Panel.gameUseJumpPower
            Panel.Humanoid.JumpPower = Panel.gameJumpPower
        end
    end
    Panel.setJumpPower = function(value)
        value = tonumber(value)
        if not value then
            Panel.jumpPowerInput.Text = tostring(Panel.state.JumpPower)
            return
        end
        value = math.clamp(value, Panel.CONFIG.JumpPower.Min, Panel.CONFIG.JumpPower.Max)
        Panel.state.JumpPower = value
        Panel.jumpPowerInput.Text = tostring(value)
        Panel.state.JumpPowerEnabled = true
        Panel.setButtonState(Panel.jumpPowerToggle, true, "JumpPower: ON")
        Panel.applyJumpPower()
    end
    Panel.startFreecam = function()
        local camera = workspace.CurrentCamera
        if not camera then return end
        if Panel.state.Flying then
            Panel.stopFlying()
        end
        Panel.freecamSavedCamera = camera
        Panel.freecamCamera = camera
        Panel.freecamSavedType = camera.CameraType
        Panel.freecamSavedSubject = camera.CameraSubject
        Panel.freecamSavedCFrame = camera.CFrame
        Panel.freecamSavedFOV = camera.FieldOfView
        Panel.freecamSavedMouseBehavior = Panel.UserInputService.MouseBehavior
        local look = camera.CFrame.LookVector
        Panel.freecamYaw = math.atan2(-look.X, -look.Z)
        Panel.freecamPitch = math.asin(math.clamp(look.Y, -1, 1))
        Panel.state.Freecam = true
        camera.CameraSubject = nil
        camera.CameraType = Enum.CameraType.Scriptable
        Panel.UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        Panel.setButtonState(Panel.freecamButton, true, "Freecam: ON (O)")
    end
    Panel.stopFreecam = function()
        Panel.state.Freecam = false
        local camera = workspace.CurrentCamera
        if camera then
            camera.CameraType = Panel.freecamSavedType or Enum.CameraType.Custom
            camera.CameraSubject = Panel.freecamSavedSubject or Panel.Humanoid
            if Panel.freecamSavedCFrame then camera.CFrame = Panel.freecamSavedCFrame end
            if Panel.freecamSavedFOV then camera.FieldOfView = Panel.freecamSavedFOV end
        end
        if Panel.freecamSavedMouseBehavior then
            Panel.UserInputService.MouseBehavior = Panel.freecamSavedMouseBehavior
        else
            Panel.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
        Panel.freecamCamera = nil
        Panel.freecamSavedCamera = nil
        Panel.setButtonState(Panel.freecamButton, false, "Freecam: OFF (O)")
    end
    Panel.toggleFreecam = function()
        if Panel.state.Freecam then
            Panel.stopFreecam()
        else
            Panel.startFreecam()
        end
    end
    Panel.updateFreecam = function(deltaTime)
        if not Panel.state.Freecam then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        -- Keep the camera detached from the character if Roblox replaces CurrentCamera.
        if camera ~= Panel.freecamCamera then
            Panel.freecamCamera = camera
            camera.CameraSubject = nil
            camera.CameraType = Enum.CameraType.Scriptable
        end
        if Panel.UserInputService:GetFocusedTextBox() then return end
        local mouseDelta = Panel.UserInputService:GetMouseDelta()
        Panel.freecamYaw -= mouseDelta.X * 0.0025
        Panel.freecamPitch = math.clamp(Panel.freecamPitch - mouseDelta.Y * 0.0025, math.rad(-89), math.rad(89))
        local rotation = CFrame.fromOrientation(Panel.freecamPitch, Panel.freecamYaw, 0)
        local move = Vector3.zero
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rotation.LookVector end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rotation.LookVector end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rotation.RightVector end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rotation.RightVector end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
        local position = camera.CFrame.Position
        if move.Magnitude > 0 then
            position += move.Unit * Panel.state.FreecamSpeed * deltaTime
        end
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.new(position) * rotation
        camera.Focus = CFrame.new(position + rotation.LookVector * 12)
    end
    Panel.setFlySpeed = function(value)
        value = tonumber(value)
        if not value then
            Panel.flySpeedInput.Text = tostring(Panel.state.FlySpeed)
            return
        end
        value = math.clamp(value, Panel.CONFIG.Fly.MinSpeed, Panel.CONFIG.Fly.MaxSpeed)
        Panel.state.FlySpeed = value
        Panel.flySpeedInput.Text = tostring(value)
    end
    Panel.addConnection(Panel.walkSpeedInput.FocusLost:Connect(function()
        Panel.safeCall("WalkSpeed input", Panel.setWalkSpeed, Panel.walkSpeedInput.Text)
    end))
    Panel.addConnection(Panel.jumpPowerInput.FocusLost:Connect(function()
        Panel.safeCall("JumpPower input", Panel.setJumpPower, Panel.jumpPowerInput.Text)
    end))
    Panel.addConnection(Panel.flySpeedInput.FocusLost:Connect(function()
        Panel.safeCall("FlySpeed input", Panel.setFlySpeed, Panel.flySpeedInput.Text)
    end))
    Panel.addConnection(Panel.freecamSpeedInput.FocusLost:Connect(function()
        Panel.safeCall("Freecam speed input", function(value)
            local speed = tonumber(value)
            if not speed then speed = Panel.state.FreecamSpeed end
            Panel.state.FreecamSpeed = math.clamp(speed, 1, 1000)
            Panel.freecamSpeedInput.Text = tostring(Panel.state.FreecamSpeed)
        end, Panel.freecamSpeedInput.Text)
    end))
    Panel.addConnection(Panel.walkSpeedToggle.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle WalkSpeed", function()
            Panel.state.WalkSpeedEnabled = not Panel.state.WalkSpeedEnabled
            Panel.setButtonState(Panel.walkSpeedToggle, Panel.state.WalkSpeedEnabled, "WalkSpeed: " .. (Panel.state.WalkSpeedEnabled and "ON" or "OFF"))
            Panel.applyWalkSpeed()
        end)
    end))
    Panel.addConnection(Panel.jumpPowerToggle.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle JumpPower", function()
            Panel.state.JumpPowerEnabled = not Panel.state.JumpPowerEnabled
            Panel.setButtonState(Panel.jumpPowerToggle, Panel.state.JumpPowerEnabled, "JumpPower: " .. (Panel.state.JumpPowerEnabled and "ON" or "OFF"))
            Panel.applyJumpPower()
        end)
    end))
    Panel.setInfiniteJump = function(enabled)
        Panel.state.InfiniteJump = enabled
        Panel.setButtonState(Panel.infiniteJumpButton, enabled, "Infinite Jump: " .. (enabled and "ON" or "OFF"))
    end
    Panel.addConnection(Panel.UserInputService.JumpRequest:Connect(function()
        if not Panel.state.InfiniteJump or not Panel.isCharacterReady() then
            return
        end
        Panel.safeCall("Infinite Jump", function()
            Panel.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end))
    Panel.addConnection(Panel.infiniteJumpButton.MouseButton1Click:Connect(function()
        Panel.setInfiniteJump(not Panel.state.InfiniteJump)
    end))
    Panel.noclipOriginal = {}
    Panel.applyNoclipToCharacter = function()
        if not Panel.isCharacterReady() then
            return
        end
        for _, instance in ipairs(Panel.Character:GetDescendants()) do
            if instance:IsA("BasePart") then
                if Panel.noclipOriginal[instance] == nil then
                    Panel.noclipOriginal[instance] = instance.CanCollide
                end
                instance.CanCollide = false
            end
        end
    end
    Panel.stopNoclip = function()
        if Panel.noclipConnection then
            Panel.disconnectConnection(Panel.noclipConnection)
            Panel.noclipConnection = nil
        end
        for instance, originalValue in pairs(Panel.noclipOriginal) do
            if instance and instance.Parent then
                instance.CanCollide = originalValue
            end
        end
        table.clear(Panel.noclipOriginal)
    end
    Panel.setNoclip = function(enabled)
        local testControl = Panel.ReplicatedStorage:FindFirstChild("MegaPanelAppearanceStore")
        if testControl and testControl:IsA("RemoteFunction") then
            local requestOk, allowed = pcall(function()
                return testControl:InvokeServer("SetNoclip", enabled)
            end)
            if not requestOk or allowed ~= true then
                Panel.state.Noclip = false
                Panel.stopNoclip()
                Panel.setButtonState(Panel.noclipButton, false, "Noclip: SERVER BLOCKED")
                warn("[MegaPanel] Noclip was rejected by the server. In a published game, the server must mark this tester with the MegaPanelTester attribute.")
                return
            end
        else
            warn("[MegaPanel] Noclip is client-side only because MegaPanelAppearanceStore.server.lua is missing.")
        end
        Panel.state.Noclip = enabled
        if enabled then
            Panel.applyNoclipToCharacter()
            if not Panel.noclipConnection then
                Panel.noclipConnection = Panel.RunService.Stepped:Connect(function()
                    if Panel.state.Noclip then
                        Panel.applyNoclipToCharacter()
                    end
                end)
                Panel.addConnection(Panel.noclipConnection)
            end
        else
            Panel.stopNoclip()
        end
        Panel.setButtonState(Panel.noclipButton, enabled, "Noclip: " .. (enabled and "ON" or "OFF"))
    end
    Panel.addConnection(Panel.noclipButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle Noclip", function()
            Panel.setNoclip(not Panel.state.Noclip)
        end)
    end))
    Panel.flyAttachment = nil
    Panel.flyVelocity = nil
    Panel.flyOrientation = nil
    Panel.flyOldAutoRotate = nil
    Panel.flyOldPlatformStand = nil
    Panel.flyControllerRoot = nil
    Panel.flyVehicleMode = false
    Panel.getVehicleControllerRoot = function()
        if not Panel.Humanoid or not Panel.Humanoid.Parent then
            return nil
        end
        local seatPart = Panel.Humanoid.SeatPart
        if not seatPart or not seatPart:IsA("BasePart") then
            return nil
        end
        local root = seatPart.AssemblyRootPart
        if not root or not root.Parent then
            return nil
        end
        if root == Panel.HumanoidRootPart then
            return nil
        end
        if root.Anchored then
            return nil
        end
        return root
    end
    Panel.destroyFlyControllers = function()
        if Panel.flyVelocity then
            Panel.safeCall("destroy fly velocity", function()
                Panel.flyVelocity:Destroy()
            end)
            Panel.flyVelocity = nil
        end
        if Panel.flyOrientation then
            Panel.safeCall("destroy fly orientation", function()
                Panel.flyOrientation:Destroy()
            end)
            Panel.flyOrientation = nil
        end
        if Panel.flyAttachment then
            Panel.safeCall("destroy fly attachment", function()
                Panel.flyAttachment:Destroy()
            end)
            Panel.flyAttachment = nil
        end
        Panel.flyControllerRoot = nil
        Panel.flyVehicleMode = false
    end
    Panel.createFlyControllers = function(root, vehicleMode)
        if not root or not root.Parent then
            return false
        end
        if root.Anchored then
            return false
        end
        Panel.destroyFlyControllers()
        Panel.flyControllerRoot = root
        Panel.flyVehicleMode = vehicleMode
        Panel.flyAttachment = Instance.new("Attachment")
        Panel.flyAttachment.Name = "MegaPanelV13_FlyAttachment"
        Panel.flyAttachment.Parent = root
        Panel.flyVelocity = Instance.new("LinearVelocity")
        Panel.flyVelocity.Name = "MegaPanelV13_LinearVelocity"
        Panel.flyVelocity.Attachment0 = Panel.flyAttachment
        Panel.flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
        Panel.flyVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        Panel.flyVelocity.ForceLimitsEnabled = false
        Panel.flyVelocity.VectorVelocity = Vector3.zero
        Panel.flyVelocity.Parent = root
        Panel.flyOrientation = Instance.new("AlignOrientation")
        Panel.flyOrientation.Name = "MegaPanelV13_AlignOrientation"
        Panel.flyOrientation.Attachment0 = Panel.flyAttachment
        Panel.flyOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        Panel.flyOrientation.RigidityEnabled = true
        Panel.flyOrientation.Responsiveness = 200
        Panel.flyOrientation.MaxTorque = math.huge
        Panel.flyOrientation.Parent = root
        return true
    end
    Panel.stopFlying = function()
        Panel.state.Flying = false
        Panel.destroyFlyControllers()
        if Panel.Humanoid and Panel.Humanoid.Parent then
            if Panel.flyOldAutoRotate ~= nil then
                Panel.Humanoid.AutoRotate = Panel.flyOldAutoRotate
            else
                Panel.Humanoid.AutoRotate = true
            end
            if Panel.flyOldPlatformStand ~= nil then
                Panel.Humanoid.PlatformStand = Panel.flyOldPlatformStand
            else
                Panel.Humanoid.PlatformStand = false
            end
            Panel.applyWalkSpeed()
        end
        Panel.flyOldAutoRotate = nil
        Panel.flyOldPlatformStand = nil
        Panel.setButtonState(Panel.flyButton, false, "Flying: OFF")
    end
    Panel.startFlying = function()
        if not Panel.isCharacterReady() then
            return
        end
        if Panel.state.Flying then
            local vehicleRoot = Panel.getVehicleControllerRoot()
            if Panel.flyVehicleMode and vehicleRoot and vehicleRoot ~= Panel.flyControllerRoot then
                if not Panel.createFlyControllers(vehicleRoot, true) then
                    Panel.stopFlying()
                end
            elseif not Panel.flyVehicleMode and not vehicleRoot and Panel.flyControllerRoot ~= Panel.HumanoidRootPart then
                if not Panel.createFlyControllers(Panel.HumanoidRootPart, false) then
                    Panel.stopFlying()
                end
            end
            return
        end
        Panel.state.Flying = true
        Panel.flyOldAutoRotate = Panel.Humanoid.AutoRotate
        Panel.flyOldPlatformStand = Panel.Humanoid.PlatformStand
        local vehicleRoot = Panel.getVehicleControllerRoot()
        if vehicleRoot then
            Panel.Humanoid.AutoRotate = false
            if not Panel.createFlyControllers(vehicleRoot, true) then
                Panel.state.Flying = false
                Panel.Humanoid.AutoRotate = Panel.flyOldAutoRotate
                Panel.flyOldAutoRotate = nil
                Panel.flyOldPlatformStand = nil
                return
            end
        else
            Panel.Humanoid.AutoRotate = false
            Panel.Humanoid.PlatformStand = true
            if not Panel.createFlyControllers(Panel.HumanoidRootPart, false) then
                Panel.state.Flying = false
                Panel.Humanoid.AutoRotate = Panel.flyOldAutoRotate
                Panel.Humanoid.PlatformStand = Panel.flyOldPlatformStand
                Panel.flyOldAutoRotate = nil
                Panel.flyOldPlatformStand = nil
                return
            end
        end
        Panel.setButtonState(Panel.flyButton, true, "Flying: ON")
    end
    Panel.updateFlyControllerMode = function()
        if not Panel.state.Flying or not Panel.isCharacterReady() then
            return
        end
        local vehicleRoot = Panel.getVehicleControllerRoot()
        if vehicleRoot then
            if not Panel.flyVehicleMode or Panel.flyControllerRoot ~= vehicleRoot then
                if Panel.Humanoid then
                    Panel.Humanoid.PlatformStand = false
                    Panel.Humanoid.AutoRotate = false
                end
                if not Panel.createFlyControllers(vehicleRoot, true) then
                    Panel.stopFlying()
                end
            end
        else
            if Panel.flyVehicleMode then
                Panel.destroyFlyControllers()
                if Panel.Humanoid then
                    Panel.Humanoid.AutoRotate = false
                    Panel.Humanoid.PlatformStand = true
                end
                if not Panel.createFlyControllers(Panel.HumanoidRootPart, false) then
                    Panel.stopFlying()
                end
            end
        end
    end
    Panel.updateFly = function()
        if not Panel.state.Flying then
            return
        end
        if not Panel.isCharacterReady() then
            return
        end
        if Panel.UserInputService:GetFocusedTextBox() then
            if Panel.flyVelocity then
                Panel.flyVelocity.VectorVelocity = Vector3.zero
            end
            return
        end
        Panel.updateFlyControllerMode()
        if not Panel.flyVelocity or not Panel.flyOrientation or not Panel.flyControllerRoot then
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then
            return
        end
        local movement = Vector3.zero
        local forward = camera.CFrame.LookVector
        local right = camera.CFrame.RightVector
        local up = Vector3.yAxis
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.W) then
            movement += forward
        end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.S) then
            movement -= forward
        end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.D) then
            movement += right
        end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.A) then
            movement -= right
        end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            movement += up
        end
        if Panel.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            movement -= up
        end
        if movement.Magnitude > 0 then
            movement = movement.Unit * Panel.state.FlySpeed
        end
        Panel.safeCall("update fly velocity", function()
            if Panel.flyVelocity and Panel.flyVelocity.Parent then
                Panel.flyVelocity.VectorVelocity = movement
            end
        end)
        local look = camera.CFrame.LookVector
        if look.Magnitude > 0 then
            Panel.safeCall("update fly orientation", function()
                if Panel.flyOrientation and Panel.flyOrientation.Parent then
                    Panel.flyOrientation.CFrame = CFrame.lookAt(Vector3.zero, look)
                end
            end)
        end
    end
    Panel.addConnection(Panel.freecamButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle Freecam", Panel.toggleFreecam)
    end))
    Panel.addConnection(Panel.flyButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle Fly", function()
            if Panel.state.Flying then
                Panel.stopFlying()
            else
                Panel.startFlying()
            end
        end)
    end))
    Panel.originalLighting = nil
    Panel.lastFullBrightUpdate = 0
    Panel.startFullBright = function()
        if Panel.originalLighting then
            return
        end
        Panel.originalLighting = {
            Brightness = Panel.Lighting.Brightness,
            ClockTime = Panel.Lighting.ClockTime,
            FogEnd = Panel.Lighting.FogEnd,
            Ambient = Panel.Lighting.Ambient,
            OutdoorAmbient = Panel.Lighting.OutdoorAmbient,
        }
        Panel.setButtonState(Panel.fullBrightButton, true, "FullBright: ON")
    end
    Panel.stopFullBright = function()
        if not Panel.originalLighting then
            return
        end
        Panel.safeCall("restore lighting", function()
            Panel.Lighting.Brightness = Panel.originalLighting.Brightness
            Panel.Lighting.ClockTime = Panel.originalLighting.ClockTime
            Panel.Lighting.FogEnd = Panel.originalLighting.FogEnd
            Panel.Lighting.Ambient = Panel.originalLighting.Ambient
            Panel.Lighting.OutdoorAmbient = Panel.originalLighting.OutdoorAmbient
        end)
        Panel.originalLighting = nil
        Panel.setButtonState(Panel.fullBrightButton, false, "FullBright: OFF")
    end
    Panel.updateFullBright = function()
        if not Panel.state.FullBright then
            return
        end
        if os.clock() - Panel.lastFullBrightUpdate < Panel.CONFIG.FullBright.RefreshInterval then
            return
        end
        Panel.lastFullBrightUpdate = os.clock()
        Panel.Lighting.Brightness = 2
        Panel.Lighting.ClockTime = 14
        Panel.Lighting.FogEnd = 100000
        Panel.Lighting.Ambient = Color3.new(1, 1, 1)
        Panel.Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end
    Panel.setFullBright = function(enabled)
        Panel.state.FullBright = enabled
        if enabled then
            Panel.startFullBright()
        else
            Panel.stopFullBright()
        end
    end
    Panel.addConnection(Panel.fullBrightButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle FullBright", function()
            Panel.setFullBright(not Panel.state.FullBright)
        end)
    end))
    Panel.highlightFolder = Instance.new("Folder")
    Panel.highlightFolder.Name = "MegaPanelV13_Highlights"
    Panel.highlightFolder.Parent = workspace
    Panel.highlights = {}
    Panel.lastPlayerHighlightRefresh = 0
    Panel.lastTrainingHighlightRefresh = 0
    Panel.lastPlayerHighlightInfoRefresh = 0





    Panel.getTargetHumanoid = function(player)
        local character = player.Character
        if not character then
            return nil
        end
        return character:FindFirstChildOfClass("Humanoid")
    end





    -- Roblox Teams plus common game-specific team/faction attributes.
    Panel.TeamAttributeNames = {
        "TeamId",
        "Team",
        "TeamName",
        "FactionId",
        "Faction",
        "FactionName",
    }
    Panel.getPlayerTeamAttribute = function(player, attributeName)
        if not player then
            return nil
        end

        local value = player:GetAttribute(attributeName)
        if value ~= nil then
            return value
        end

        local character = player.Character
        if character then
            return character:GetAttribute(attributeName)
        end

        return nil
    end
    Panel.sameTeamAttributeValue = function(first, second)
        if first == nil or second == nil or typeof(first) ~= typeof(second) then
            return false
        end

        if type(first) == "string" then
            return string.lower(first) == string.lower(second)
        end

        return first == second
    end
    Panel.isTeammate = function(player)
        local localPlayer = Panel.LocalPlayer
        if not player or not localPlayer then
            return false
        end
        if player == localPlayer then
            return true
        end

        -- Prefer Roblox's actual Team objects whenever both players have one.
        if not localPlayer.Neutral and not player.Neutral
            and localPlayer.Team and player.Team then
            return localPlayer.Team == player.Team
        end

        -- Some experiences use custom attributes instead of the Teams service.
        for _, attributeName in ipairs(Panel.TeamAttributeNames) do
            local localValue = Panel.getPlayerTeamAttribute(localPlayer, attributeName)
            local targetValue = Panel.getPlayerTeamAttribute(player, attributeName)
            if localValue ~= nil and targetValue ~= nil then
                return Panel.sameTeamAttributeValue(localValue, targetValue)
            end
        end

        -- TeamColor is a fallback for experiences that assign colors without
        -- a matching Team object. Neutral players are deliberately excluded.
        if not localPlayer.Neutral and not player.Neutral
            and localPlayer.TeamColor and player.TeamColor then
            return localPlayer.TeamColor == player.TeamColor
        end

        -- Neutral players have no standard team, so they are not treated as allies.
        return false
    end
    Panel.isEnemyPlayer = function(player)
        return player ~= nil
            and player ~= Panel.LocalPlayer
            and not Panel.isTeammate(player)
    end
    Panel.getHighlightColor = function(player)
        if Panel.isTeammate(player) then
            return Panel.CONFIG.UI.Green
        end
        return Panel.CONFIG.UI.Red
    end
    Panel.getOrCreateInfoGui = function(player, character)
        local info = Panel.highlights[player]
        if not info then
            info = {}
            Panel.highlights[player] = info
        end
        local head = character:FindFirstChild("Head")
        if not head then
            if info.billboard then
                info.billboard.Enabled = false
            end
            return info
        end
        if not info.billboard or not info.billboard.Parent then
            local billboard = Instance.new("BillboardGui")
            billboard.Name = "MegaPanelV13_PlayerInfo_" .. tostring(player.UserId)
            billboard.AlwaysOnTop = true
            billboard.LightInfluence = 0
            billboard.Size = UDim2.fromOffset(Panel.CONFIG.Highlight.BillboardSize.X, Panel.CONFIG.Highlight.BillboardSize.Y)
            billboard.StudsOffset = Panel.CONFIG.Highlight.StudsOffset
            billboard.MaxDistance = 100000
            billboard.Enabled = Panel.state.Highlight
            billboard.Adornee = head
            billboard.Parent = Panel.PlayerGui
            local label = Instance.new("TextLabel")
            label.Name = "Info"
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundTransparency = 1
            label.TextColor3 = Panel.CONFIG.UI.White
            label.TextStrokeTransparency = 0.15
            label.TextStrokeColor3 = Color3.new(0, 0, 0)
            label.TextSize = 14
            label.Font = Enum.Font.GothamBold
            label.TextXAlignment = Enum.TextXAlignment.Center
            label.TextYAlignment = Enum.TextYAlignment.Center
            label.RichText = false
            label.Parent = billboard
            info.billboard = billboard
            info.label = label
        end
        info.billboard.Adornee = head
        info.billboard.Enabled = Panel.state.Highlight
        return info
    end
    Panel.updatePlayerInfo = function(player)
        if player == Panel.LocalPlayer then
            return
        end
        local info = Panel.highlights[player]
        if not info then
            return
        end
        local character = player.Character
        local humanoid = Panel.getTargetHumanoid(player)
        local head = character and character:FindFirstChild("Head")
        if not character or not humanoid or humanoid.Health <= 0 or not head then
            if info.highlight then
                info.highlight.Enabled = false
            end
            if info.billboard then
                info.billboard.Enabled = false
            end
            return
        end
        if info.label then
            local nickname = player.DisplayName
            if not nickname or nickname == "" then
                nickname = player.Name
            end
            info.label.Text = string.format("%s\nHP: %.0f / %.0f", nickname, math.max(0, humanoid.Health), math.max(0, humanoid.MaxHealth))
            info.label.TextColor3 = Panel.getHighlightColor(player)
        end
        if info.billboard then
            info.billboard.Adornee = head
            info.billboard.Enabled = Panel.state.Highlight
        end
    end
    Panel.createOrUpdateHighlight = function(player)
        if player == Panel.LocalPlayer then
            return
        end
        local character = player.Character
        local humanoid = Panel.getTargetHumanoid(player)
        local head = character and character:FindFirstChild("Head")
        local info = Panel.highlights[player]
        if not info then
            info = {}
            Panel.highlights[player] = info
        end
        if not Panel.state.Highlight then
            return
        end
        if not character or not humanoid or humanoid.Health <= 0 or not head then
            if info.highlight then
                Panel.safeCall("release invalid highlight", function()
                    info.highlight:Destroy()
                end)
                info.highlight = nil
            end
            if info.billboard then
                info.billboard.Enabled = false
            end
            return
        end
        local highlight = info.highlight
        if not highlight or not highlight.Parent then
            highlight = Instance.new("Highlight")
            highlight.Name = "MegaPanelV13_Player_" .. tostring(player.UserId)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillTransparency = Panel.CONFIG.Highlight.FillTransparency
            highlight.OutlineTransparency = Panel.CONFIG.Highlight.OutlineTransparency
            highlight.Parent = Panel.highlightFolder
            info.highlight = highlight
        end
        local color = Panel.getHighlightColor(player)
        highlight.Adornee = character
        highlight.FillColor = color
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.Enabled = true
        Panel.getOrCreateInfoGui(player, character)
        Panel.updatePlayerInfo(player)
    end
    Panel.removeHighlight = function(player)
        local info = Panel.highlights[player]
        if not info then
            return
        end
        if info.highlight then
            Panel.safeCall("remove highlight", function()
                info.highlight:Destroy()
            end)
        end
        if info.billboard then
            Panel.safeCall("remove highlight info", function()
                info.billboard:Destroy()
            end)
        end
        Panel.highlights[player] = nil
    end
    Panel.refreshPlayerHighlights = function(force)
        if not Panel.state.Highlight then
            return
        end
        local now = os.clock()
        if not force and now - Panel.lastPlayerHighlightRefresh < Panel.CONFIG.Highlight.RefreshInterval then
            return
        end
        Panel.lastPlayerHighlightRefresh = now
        for _, player in ipairs(Panel.Players:GetPlayers()) do
            if player ~= Panel.LocalPlayer then
                Panel.safeCall("refresh highlight for " .. player.Name, Panel.createOrUpdateHighlight, player)
            end
        end
        for player, info in pairs(Panel.highlights) do
            if not player.Parent then
                Panel.removeHighlight(player)
            elseif not player.Character then
                if info.highlight then
                    info.highlight.Enabled = false
                end
                if info.billboard then
                    info.billboard.Enabled = false
                end
            end
        end
    end
    Panel.updatePlayerHighlightInfo = function(force)
        if not Panel.state.Highlight then
            return
        end
        local now = os.clock()
        if not force and now - Panel.lastPlayerHighlightInfoRefresh < Panel.CONFIG.Highlight.InfoRefreshInterval then
            return
        end
        Panel.lastPlayerHighlightInfoRefresh = now
        for player in pairs(Panel.highlights) do
            Panel.safeCall("update player highlight info for " .. player.Name, Panel.updatePlayerInfo, player)
        end
    end
    Panel.addConnection(Panel.highlightButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle Highlight", function()
            Panel.setHighlight(not Panel.state.Highlight)
        end)
    end))
    Panel.refreshPlayerTeamHighlights = function(player)
        if Panel.state.Highlight then
            Panel.safeCall("team highlight refresh for " .. player.Name, Panel.refreshHighlights, true)
        end

        if player == Panel.LocalPlayer and Panel.state.Aimbot and Panel.chooseTarget then
            Panel.safeCall("retarget after local team change", Panel.chooseTarget)
        end
    end
    Panel.hookTeamAttributeEvents = function(player, instance)
        if not instance then
            return
        end

        for _, attributeName in ipairs(Panel.TeamAttributeNames) do
            local connection = instance:GetAttributeChangedSignal(attributeName):Connect(function()
                Panel.refreshPlayerTeamHighlights(player)
            end)

            if instance == player then
                Panel.addPlayerConnection(player, connection)
            else
                Panel.addInstanceConnection(instance, connection)
            end
        end
    end
    Panel.hookPlayerHighlightEvents = function(player)
        if player == Panel.LocalPlayer then
            return
        end

        Panel.addPlayerConnection(player, player.CharacterAdded:Connect(function(character)
            Panel.hookTeamAttributeEvents(player, character)
            task.defer(function()
                if Panel.state.Highlight then
                    Panel.safeCall("character highlight rebuild", Panel.refreshHighlights, true)
                end
            end)
        end))
        Panel.addPlayerConnection(player, player.CharacterRemoving:Connect(function(character)
            Panel.disconnectInstanceConnections(character)
        end))

        for _, propertyName in ipairs({"Team", "TeamColor", "Neutral"}) do
            Panel.addPlayerConnection(player, player:GetPropertyChangedSignal(propertyName):Connect(function()
                Panel.refreshPlayerTeamHighlights(player)
            end))
        end

        Panel.hookTeamAttributeEvents(player, player)
        if player.Character then
            Panel.hookTeamAttributeEvents(player, player.Character)
        end
    end
    Panel.addConnection(Panel.Players.PlayerAdded:Connect(function(player)
        Panel.hookPlayerHighlightEvents(player)
        task.defer(Panel.updateLocalCanvas)
    end))
    Panel.addConnection(Panel.Players.PlayerRemoving:Connect(function(player)
        Panel.disconnectPlayerConnections(player)
        Panel.removeHighlight(player)
        task.defer(Panel.updateLocalCanvas)
    end))
    for _, player in ipairs(Panel.Players:GetPlayers()) do
        Panel.hookPlayerHighlightEvents(player)
    end

    -- The local player's own team changes must refresh ally/enemy colors and aim targets too.
    Panel.hookLocalPlayerTeamEvents = function()
        local localPlayer = Panel.LocalPlayer

        for _, propertyName in ipairs({"Team", "TeamColor", "Neutral"}) do
            Panel.addPlayerConnection(localPlayer, localPlayer:GetPropertyChangedSignal(propertyName):Connect(function()
                Panel.refreshPlayerTeamHighlights(localPlayer)
            end))
        end

        Panel.hookTeamAttributeEvents(localPlayer, localPlayer)
        if localPlayer.Character then
            Panel.hookTeamAttributeEvents(localPlayer, localPlayer.Character)
        end

        Panel.addPlayerConnection(localPlayer, localPlayer.CharacterAdded:Connect(function(character)
            Panel.hookTeamAttributeEvents(localPlayer, character)
            task.defer(function()
                Panel.refreshPlayerTeamHighlights(localPlayer)
            end)
        end))
        Panel.addPlayerConnection(localPlayer, localPlayer.CharacterRemoving:Connect(function(character)
            Panel.disconnectInstanceConnections(character)
        end))
    end
    Panel.hookLocalPlayerTeamEvents()




    Panel.getTrainingTargetModels = function()
        local models = {}
        local seen = {}

        local function addCandidate(instance)
            local model = instance
            if not model:IsA("Model") then
                model = instance:FindFirstAncestorOfClass("Model")
            end

            if not model or seen[model] then
                return
            end
            seen[model] = true

            if model == Panel.Character or not model:IsDescendantOf(workspace) then
                return
            end

            -- This test tool never targets live player characters.
            if Panel.Players:GetPlayerFromCharacter(model) then
                return
            end

            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head")
            if humanoid and humanoid.Health > 0 and head and head:IsA("BasePart") then
                table.insert(models, model)
            end
        end

        local targetFolder = workspace:FindFirstChild(Panel.CONFIG.Aimbot.TargetFolder)
        if targetFolder then
            for _, descendant in ipairs(targetFolder:GetDescendants()) do
                if descendant:IsA("Model") then
                    addCandidate(descendant)
                end
            end
        end

        for _, taggedInstance in ipairs(Panel.CollectionService:GetTagged(Panel.CONFIG.Aimbot.TargetTag)) do
            addCandidate(taggedInstance)
        end

        return models
    end

    Panel.trainingHighlights = {}
    Panel.clearTrainingHighlight = function(model)
        local info = Panel.trainingHighlights[model]
        if not info then
            return
        end
        if info.highlight then
            info.highlight:Destroy()
        end
        if info.billboard then
            info.billboard:Destroy()
        end
        Panel.trainingHighlights[model] = nil
    end
    Panel.refreshTrainingHighlights = function(force)
        if not Panel.state.Highlight then
            return
        end
        local now = os.clock()
        if not force and now - Panel.lastTrainingHighlightRefresh < Panel.CONFIG.Highlight.RefreshInterval then
            return
        end
        Panel.lastTrainingHighlightRefresh = now

        local active = {}
        for _, model in ipairs(Panel.getTrainingTargetModels()) do
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head")
            if humanoid and humanoid.Health > 0 and head and head:IsA("BasePart") then
                active[model] = true
                local info = Panel.trainingHighlights[model]
                if not info then
                    info = {}
                    Panel.trainingHighlights[model] = info
                end
                if not info.highlight or not info.highlight.Parent then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "MegaPanel_StudioNPC_ESP"
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.FillTransparency = Panel.CONFIG.Highlight.FillTransparency
                    highlight.OutlineTransparency = Panel.CONFIG.Highlight.OutlineTransparency
                    highlight.Parent = Panel.highlightFolder
                    info.highlight = highlight
                end
                info.highlight.Adornee = model
                info.highlight.FillColor = Panel.CONFIG.UI.Orange
                info.highlight.OutlineColor = Panel.CONFIG.UI.White
                info.highlight.Enabled = true

                if not info.billboard or not info.billboard.Parent then
                    local billboard = Instance.new("BillboardGui")
                    billboard.Name = "MegaPanel_StudioNPC_Info"
                    billboard.AlwaysOnTop = true
                    billboard.LightInfluence = 0
                    billboard.Size = UDim2.fromOffset(Panel.CONFIG.Highlight.BillboardSize.X, Panel.CONFIG.Highlight.BillboardSize.Y)
                    billboard.StudsOffset = Panel.CONFIG.Highlight.StudsOffset
                    billboard.MaxDistance = 1500
                    billboard.Parent = Panel.PlayerGui
                    local label = Instance.new("TextLabel")
                    label.Name = "Info"
                    label.Size = UDim2.fromScale(1, 1)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = Panel.CONFIG.UI.White
                    label.TextStrokeTransparency = 0.15
                    label.TextStrokeColor3 = Color3.new(0, 0, 0)
                    label.TextSize = 14
                    label.Font = Enum.Font.Gotham
                    label.TextXAlignment = Enum.TextXAlignment.Center
                    label.TextYAlignment = Enum.TextYAlignment.Center
                    label.Parent = billboard
                    info.billboard = billboard
                    info.label = label
                end
                info.billboard.Adornee = head
                info.billboard.Enabled = true
                info.label.Text = string.format("%s\nHP: %.0f / %.0f", model.Name, math.max(0, humanoid.Health), math.max(0, humanoid.MaxHealth))
            end
        end

        for model in pairs(Panel.trainingHighlights) do
            if not active[model] then
                Panel.clearTrainingHighlight(model)
            end
        end
    end
    -- Public ESP functions dispatch to both independent implementations.
    -- Player and training-target state stays separate, so neither refresh can
    -- overwrite or clean up the other's instances.
    Panel.refreshHighlights = function(force)
        if not Panel.state.Highlight then
            return
        end
        Panel.refreshPlayerHighlights(force)
        Panel.refreshTrainingHighlights(force)
    end
    Panel.updateHighlightInfo = function(force)
        if not Panel.state.Highlight then
            return
        end
        Panel.updatePlayerHighlightInfo(force)
        -- Training labels are updated in refreshTrainingHighlights.
    end
    Panel.setHighlight = function(enabled)
        Panel.state.Highlight = enabled
        if enabled then
            Panel.refreshHighlights(true)
            Panel.updateHighlightInfo(true)
        else
            for _, info in pairs(Panel.highlights) do
                if info.highlight then
                    Panel.safeCall("release player highlight", function()
                        info.highlight:Destroy()
                    end)
                    info.highlight = nil
                end
                if info.billboard then
                    info.billboard.Enabled = false
                end
            end
            for model in pairs(Panel.trainingHighlights) do
                Panel.safeCall("clear training highlight", Panel.clearTrainingHighlight, model)
            end
        end
        Panel.setButtonState(Panel.highlightButton, enabled, "ESP: " .. (enabled and "ON" or "OFF"))
    end

    Panel.hasTrainingTargetLineOfSight = function(model, head, camera)
        if not model or not model.Parent or not head or not head.Parent or not camera then
            return false
        end

        local origin = camera.CFrame.Position
        local direction = head.Position - origin
        if direction.Magnitude <= 0.001 then
            return false
        end

        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = {Panel.Character}
        raycastParams.IgnoreWater = true

        local result = workspace:Raycast(origin, direction, raycastParams)
        return result == nil or result.Instance:IsDescendantOf(model)
    end

    Panel.getValidPlayerTargets = function(camera)
        local targets = {}
        camera = camera or workspace.CurrentCamera
        if not camera then
            return targets
        end

        local viewportCenter = camera.ViewportSize * 0.5
        local cameraPosition = camera.CFrame.Position

        for _, player in ipairs(Panel.Players:GetPlayers()) do
            local model = player.Character
            local humanoid = model and model:FindFirstChildOfClass("Humanoid")
            local head = model and model:FindFirstChild("Head")

            if Panel.isEnemyPlayer(player)
                and model
                and model:IsDescendantOf(workspace)
                and humanoid
                and humanoid.Health > 0
                and head
                and head:IsA("BasePart") then
                local screenPosition, onScreen = camera:WorldToViewportPoint(head.Position)

                if onScreen and screenPosition.Z > 0 then
                    local screenOffset = Vector2.new(screenPosition.X, screenPosition.Y) - viewportCenter
                    local screenDistance = screenOffset.Magnitude
                    local worldDistance = (head.Position - cameraPosition).Magnitude
                    local insideFOV = screenDistance <= Panel.CONFIG.Aimbot.FOVRadius
                    local withinRange = worldDistance <= Panel.CONFIG.Aimbot.MaxDistance
                    local visible = Panel.hasTrainingTargetLineOfSight(model, head, camera)

                    if insideFOV and withinRange and visible then
                        table.insert(targets, {
                            Model = model,
                            Head = head,
                            ScreenDistance = screenDistance,
                            WorldDistance = worldDistance,
                        })
                    end
                end
            end
        end

        table.sort(targets, function(a, b)
            local aPrimary
            local bPrimary

            if Panel.CONFIG.Aimbot.TargetPriority == "DISTANCE" then
                aPrimary = a.WorldDistance
                bPrimary = b.WorldDistance
            else
                aPrimary = a.ScreenDistance
                bPrimary = b.ScreenDistance
            end

            if aPrimary == bPrimary then
                return a.WorldDistance < b.WorldDistance
            end
            return aPrimary < bPrimary
        end)

        return targets
    end

    Panel.setCurrentTarget = function(model)
        local targetPlayer = model and Panel.Players:GetPlayerFromCharacter(model)
        if model and (
            not model.Parent
            or model == Panel.Character
            or not targetPlayer
            or not Panel.isEnemyPlayer(targetPlayer)
        ) then
            model = nil
        end
        if Panel.state.CurrentTarget == model then
            return
        end

        Panel.state.CurrentTarget = model
        local currentTargetPlayer = model and Panel.Players:GetPlayerFromCharacter(model)
        local targetName = currentTargetPlayer and currentTargetPlayer.DisplayName
            or (model and model.Name or "NONE")

        Panel.aimLabTarget.Text = "TARGET: " .. targetName
        Panel.aimLabTarget.TextColor3 = model and Panel.CONFIG.UI.Yellow or Panel.CONFIG.UI.Gray
        Panel.targetStatus.Text = "TARGET: " .. targetName
        Panel.targetStatus.TextColor3 = model and Panel.CONFIG.UI.Yellow or Panel.CONFIG.UI.Gray

        Panel.refreshAimLabUI()
    end

    Panel.chooseTarget = function()
        local targets = Panel.getValidPlayerTargets(workspace.CurrentCamera)
        Panel.state.TargetIndex = 1
        Panel.setCurrentTarget(targets[1] and targets[1].Model or nil)
    end

    Panel.nextTarget = function()
        local targets = Panel.getValidPlayerTargets(workspace.CurrentCamera)
        if #targets == 0 then
            Panel.state.TargetIndex = 1
            Panel.setCurrentTarget(nil)
            return
        end

        local currentIndex = 0
        for index, target in ipairs(targets) do
            if target.Model == Panel.state.CurrentTarget then
                currentIndex = index
                break
            end
        end

        local nextIndex = currentIndex % #targets + 1
        Panel.state.TargetIndex = nextIndex
        Panel.setCurrentTarget(targets[nextIndex].Model)
    end

    Panel.refreshAimLabUI = function()
        local hasTarget = Panel.state.CurrentTarget ~= nil and Panel.state.CurrentTarget.Parent ~= nil
        if not Panel.state.Aimbot then
            Panel.aimLabStatus.Text = "AIMBOT • READY"
            Panel.aimLabStatus.TextColor3 = Panel.CONFIG.UI.Green
        elseif hasTarget then
            Panel.aimLabStatus.Text = "AIMBOT • LOCKED"
            Panel.aimLabStatus.TextColor3 = Panel.CONFIG.UI.Green
        else
            Panel.aimLabStatus.Text = "AIMBOT • SEARCHING TARGET"
            Panel.aimLabStatus.TextColor3 = Panel.CONFIG.UI.Yellow
        end

        Panel.setButtonState(
            Panel.aimbotButton,
            Panel.state.Aimbot,
            "Aimbot: " .. (Panel.state.Aimbot and "ON" or "OFF")
        )
        Panel.setButtonState(
            Panel.aimLabMasterButton,
            Panel.state.Aimbot,
            "AIMBOT: " .. (Panel.state.Aimbot and "ON" or "OFF")
        )
        Panel.setButtonState(
            Panel.aimLabFOVButton,
            true,
            "FOV FILTER: ON"
        )
        Panel.setButtonState(
            Panel.aimLabPriorityButton,
            Panel.CONFIG.Aimbot.TargetPriority == "SCREEN",
            "PRIORITY: " .. (Panel.CONFIG.Aimbot.TargetPriority == "SCREEN" and "SCREEN CENTER" or "DISTANCE")
        )
        Panel.setButtonState(
            Panel.aimLabLineOfSightButton,
            true,
            "LINE OF SIGHT: REQUIRED"
        )
        Panel.setButtonState(
            Panel.aimLabRingButton,
            Panel.CONFIG.Aimbot.ShowFOV,
            "FOV RING: " .. (Panel.CONFIG.Aimbot.ShowFOV and "ON" or "OFF")
        )

        Panel.aimLabSmoothnessLabel.Text = string.format(
            "SMOOTHNESS: %d%%",
            math.floor(Panel.CONFIG.Aimbot.Smoothness * 100 + 0.5)
        )
        Panel.aimLabFOVLabel.Text = "FOV RADIUS: " .. tostring(Panel.CONFIG.Aimbot.FOVRadius) .. " PX"

        local diameter = Panel.CONFIG.Aimbot.FOVRadius * 2
        Panel.aimLabFOVCircle.Size = UDim2.fromOffset(diameter, diameter)
        Panel.aimLabFOVCircle.Visible = Panel.state.Aimbot and Panel.CONFIG.Aimbot.ShowFOV
    end

    Panel.updateAimLabFOVPosition = function()
        local camera = workspace.CurrentCamera
        if not Panel.state.Aimbot or not Panel.CONFIG.Aimbot.ShowFOV or not camera or not Panel.gui.Enabled then
            Panel.aimLabFOVCircle.Visible = false
            return
        end

        Panel.aimLabFOVCircle.Visible = true
        Panel.aimLabFOVCircle.Position = UDim2.fromOffset(
            camera.ViewportSize.X * 0.5,
            camera.ViewportSize.Y * 0.5
        )
    end

    Panel.createAimLabControlConnection = function(button, label, callback)
        Panel.addConnection(button.MouseButton1Click:Connect(function()
            Panel.safeCall(label, callback)
            Panel.refreshAimLabUI()
            if Panel.state.Aimbot then
                Panel.chooseTarget()
            end
        end))
    end

    Panel.setAimbot = function(enabled)
        Panel.state.Aimbot = enabled
        if enabled then
            Panel.chooseTarget()
        else
            Panel.setCurrentTarget(nil)
            Panel.aimTargetMarker.Visible = false
            if Panel.state.AutoShoot and Panel.setAutoShoot then
                Panel.setAutoShoot(false)
            end
        end
        Panel.refreshAimLabUI()
        if not enabled then
            Panel.aimLabFOVCircle.Visible = false
        end
    end

    Panel.updateAimbot = function(deltaTime)
        if not Panel.state.Aimbot then
            Panel.aimTargetMarker.Visible = false
            return
        end
        if Panel.UserInputService:GetFocusedTextBox() or not Panel.isCharacterReady() then
            Panel.setCurrentTarget(nil)
            Panel.aimTargetMarker.Visible = false
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then
            Panel.setCurrentTarget(nil)
            Panel.aimTargetMarker.Visible = false
            return
        end

        local targets = Panel.getValidPlayerTargets(camera)
        local selectedTarget = nil
        for _, target in ipairs(targets) do
            if target.Model == Panel.state.CurrentTarget then
                selectedTarget = target
                break
            end
        end
        if not selectedTarget then
            selectedTarget = targets[1]
            Panel.setCurrentTarget(selectedTarget and selectedTarget.Model or nil)
        end
        if not selectedTarget then
            Panel.aimTargetMarker.Visible = false
            return
        end

        local position, onScreen = camera:WorldToViewportPoint(selectedTarget.Head.Position)
        if not onScreen or position.Z <= 0 then
            Panel.aimTargetMarker.Visible = false
            return
        end
        local smoothness = math.clamp(Panel.CONFIG.Aimbot.Smoothness, 0.05, 1)
        local frameScale = math.max((deltaTime or (1 / 60)) * 60, 0)
        local alpha = 1 - math.pow(1 - smoothness, frameScale)
        local targetCamera = CFrame.lookAt(camera.CFrame.Position, selectedTarget.Head.Position)
        camera.CFrame = camera.CFrame:Lerp(targetCamera, alpha)
        local aimedPosition, aimedOnScreen = camera:WorldToViewportPoint(selectedTarget.Head.Position)
        if not aimedOnScreen or aimedPosition.Z <= 0 then
            Panel.aimTargetMarker.Visible = false
            return
        end
        Panel.aimTargetMarker.Position = UDim2.fromOffset(aimedPosition.X, aimedPosition.Y)
        Panel.aimTargetMarker.Visible = true
    end

    Panel.findAutoShootTarget = function()
        if not Panel.state.Aimbot then
            return nil
        end

        local currentTarget = Panel.state.CurrentTarget
        if not currentTarget then
            return nil
        end

        for _, target in ipairs(Panel.getValidPlayerTargets(workspace.CurrentCamera)) do
            if target.Model == currentTarget then
                return currentTarget
            end
        end
        return nil
    end
    Panel.stopAutoShootInput = function()
        if Panel.autoShootActiveTool and Panel.autoShootActiveTool.Parent then
            Panel.safeCall("stop Auto Shoot tool", function()
                Panel.autoShootActiveTool:Deactivate()
            end)
        end
        Panel.autoShootActiveTool = nil
    end
    Panel.setAutoShoot = function(enabled)
        if enabled and not Panel.state.Aimbot then
            Panel.state.AutoShoot = false
            Panel.stopAutoShootInput()
            Panel.setButtonState(Panel.autoShootButton, false, "Auto Shoot: ENABLE AIMBOT")
            return
        end
        if enabled then
            local hasEquippedTool = false
            if Panel.Character then
                for _, child in ipairs(Panel.Character:GetChildren()) do
                    if child:IsA("Tool") then
                        hasEquippedTool = true
                        break
                    end
                end
            end
            if not hasEquippedTool then
                Panel.state.AutoShoot = false
                Panel.stopAutoShootInput()
                Panel.setButtonState(Panel.autoShootButton, false, "Auto Shoot: EQUIP TOOL")
                return
            end
        end
        Panel.state.AutoShoot = enabled
        if not enabled then
            Panel.stopAutoShootInput()
        end
        Panel.setButtonState(Panel.autoShootButton, enabled, "Auto Shoot: " .. (enabled and "ON" or "OFF"))
    end
    Panel.updateAutoShoot = function()
        if not Panel.state.AutoShoot
            or not Panel.state.Aimbot
            or not Panel.isCharacterReady() then
            Panel.stopAutoShootInput()
            return
        end
        if Panel.mouseIsOverOurGui and Panel.mouseIsOverOurGui() then
            Panel.stopAutoShootInput()
            return
        end

        local model = Panel.findAutoShootTarget()
        local humanoid = model and model:FindFirstChildOfClass("Humanoid")
        if not model or not humanoid or humanoid.Health <= 0 then
            Panel.stopAutoShootInput()
            return
        end

        local tool
        for _, child in ipairs(Panel.Character:GetChildren()) do
            if child:IsA("Tool") then
                tool = child
                break
            end
        end
        if not tool then
            Panel.stopAutoShootInput()
            return
        end

        local now = os.clock()
        if now < (Panel.autoShootNextTime or 0) then
            return
        end
        Panel.autoShootNextTime = now + 0.12
        Panel.autoShootActiveTool = tool
        Panel.safeCall("activate Studio test tool", function()
            tool:Activate()
            task.delay(0.04, function()
                if tool.Parent then
                    pcall(function()
                        tool:Deactivate()
                    end)
                end
            end)
        end)
    end

    Panel.addConnection(Panel.aimbotButton.MouseButton1Click:Connect(function()
        Panel.setAimbot(not Panel.state.Aimbot)
    end))
    Panel.addConnection(Panel.autoShootButton.MouseButton1Click:Connect(function()
        Panel.setAutoShoot(not Panel.state.AutoShoot)
    end))
    Panel.addConnection(Panel.aimLabButton.MouseButton1Click:Connect(function()
        Panel.togglePanel(Panel.aimLabFrame)
    end))
    Panel.addConnection(Panel.aimLabCloseButton.MouseButton1Click:Connect(function()
        Panel.togglePanel(Panel.aimLabFrame)
    end))
    Panel.addConnection(Panel.aimLabMasterButton.MouseButton1Click:Connect(function()
        Panel.setAimbot(not Panel.state.Aimbot)
    end))
    Panel.createAimLabControlConnection(Panel.aimLabFOVButton, "Aimbot FOV filter", function()
        Panel.CONFIG.Aimbot.UseFOV = true
    end)
    Panel.createAimLabControlConnection(Panel.aimLabPriorityButton, "Aimbot target priority", function()
        Panel.CONFIG.Aimbot.TargetPriority = Panel.CONFIG.Aimbot.TargetPriority == "SCREEN" and "DISTANCE" or "SCREEN"
    end)
    Panel.createAimLabControlConnection(Panel.aimLabLineOfSightButton, "Aimbot line of sight", function()
        Panel.CONFIG.Aimbot.RequireLineOfSight = true
    end)
    Panel.createAimLabControlConnection(Panel.aimLabRingButton, "Aimbot FOV ring", function()
        Panel.CONFIG.Aimbot.ShowFOV = not Panel.CONFIG.Aimbot.ShowFOV
    end)
    Panel.addConnection(Panel.aimLabSmoothnessDown.MouseButton1Click:Connect(function()
        Panel.CONFIG.Aimbot.Smoothness = math.clamp(
            math.floor((Panel.CONFIG.Aimbot.Smoothness - Panel.CONFIG.Aimbot.SmoothnessStep) * 100 + 0.5) / 100,
            Panel.CONFIG.Aimbot.MinSmoothness,
            Panel.CONFIG.Aimbot.MaxSmoothness
        )
        Panel.refreshAimLabUI()
    end))
    Panel.addConnection(Panel.aimLabSmoothnessUp.MouseButton1Click:Connect(function()
        Panel.CONFIG.Aimbot.Smoothness = math.clamp(
            math.floor((Panel.CONFIG.Aimbot.Smoothness + Panel.CONFIG.Aimbot.SmoothnessStep) * 100 + 0.5) / 100,
            Panel.CONFIG.Aimbot.MinSmoothness,
            Panel.CONFIG.Aimbot.MaxSmoothness
        )
        Panel.refreshAimLabUI()
    end))
    Panel.addConnection(Panel.aimLabFOVDown.MouseButton1Click:Connect(function()
        Panel.CONFIG.Aimbot.FOVRadius = math.clamp(
            Panel.CONFIG.Aimbot.FOVRadius - Panel.CONFIG.Aimbot.FOVStep,
            Panel.CONFIG.Aimbot.MinFOVRadius,
            Panel.CONFIG.Aimbot.MaxFOVRadius
        )
        Panel.refreshAimLabUI()
        if Panel.state.Aimbot then
            Panel.chooseTarget()
        end
    end))
    Panel.addConnection(Panel.aimLabFOVUp.MouseButton1Click:Connect(function()
        Panel.CONFIG.Aimbot.FOVRadius = math.clamp(
            Panel.CONFIG.Aimbot.FOVRadius + Panel.CONFIG.Aimbot.FOVStep,
            Panel.CONFIG.Aimbot.MinFOVRadius,
            Panel.CONFIG.Aimbot.MaxFOVRadius
        )
        Panel.refreshAimLabUI()
        if Panel.state.Aimbot then
            Panel.chooseTarget()
        end
    end))
    Panel.refreshAimLabUI()
    Panel.createPlayerTPButton = function(player)
        if player == Panel.LocalPlayer then
            return
        end
        local button = Instance.new("TextButton")
        button.Name = "TP_" .. tostring(player.UserId)
        button.LayoutOrder = player.UserId
        button.Size = UDim2.new(1, -8, 0, 36)
        button.BackgroundColor3 = Panel.CONFIG.UI.Button
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = player.Name
        button.TextColor3 = Color3.new(1, 1, 1)
        local appearance = Panel.Appearance
        local textScale = appearance and appearance.TextScale or 1
        button:SetAttribute("BaseTextSize", 12)
        button.TextSize = math.max(8, math.floor(12 * textScale + 0.5))
        button.Font = Enum.Font.GothamBold
        button.TextTruncate = Enum.TextTruncate.AtEnd
        button.ZIndex = 852
        button.Parent = Panel.playerTPScroll
        Panel.addCorner(button, appearance and appearance.CornerRadius or 7)
        local playerButtonStroke = Panel.addStroke(button, Color3.fromRGB(255, 255, 255), 0.72, 1)
        if appearance then
            playerButtonStroke.Enabled = appearance.ShowBorders
        end
        Panel.addInstanceConnection(button, button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Panel.CONFIG.UI.ButtonHover
        end))
        Panel.addInstanceConnection(button, button.MouseLeave:Connect(function()
            button.BackgroundColor3 = Panel.CONFIG.UI.Button
        end))
        Panel.addInstanceConnection(button, button.MouseButton1Click:Connect(function()
            Panel.safeCall("teleport to " .. player.Name, function()
                if not Panel.isCharacterReady() then
                    return
                end
                local targetCharacter = player.Character
                if not targetCharacter then
                    return
                end
                local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
                if not targetRoot then
                    return
                end
                if not Panel.consumeTeleportCooldown() then
                    return
                end
                Panel.HumanoidRootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            end)
        end))
    end
    Panel.updatePlayerTPList = function()
        for _, child in ipairs(Panel.playerTPScroll:GetChildren()) do
            if child:IsA("TextButton") then
                Panel.disconnectInstanceConnections(child)
                child:Destroy()
            end
        end
        for _, player in ipairs(Panel.Players:GetPlayers()) do
            Panel.createPlayerTPButton(player)
        end
        Panel.playerTPScroll.CanvasSize = UDim2.fromOffset(0, Panel.playerTPLayout.AbsoluteContentSize.Y + 16)
    end
    Panel.addConnection(Panel.playerTPLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Panel.playerTPScroll.CanvasSize = UDim2.fromOffset(0, Panel.playerTPLayout.AbsoluteContentSize.Y + 16)
    end))
    Panel.addConnection(Panel.Players.PlayerAdded:Connect(function()
        task.defer(Panel.updatePlayerTPList)
    end))
    Panel.addConnection(Panel.Players.PlayerRemoving:Connect(function()
        task.defer(Panel.updatePlayerTPList)
    end))
    Panel.updatePlayerTPList()
    Panel.toggleSidePanel = function(panel)
        Panel.togglePanel(panel)
    end

    Panel.addConnection(Panel.playerTPButton.MouseButton1Click:Connect(function()
        Panel.toggleSidePanel(Panel.playerTPFrame)
    end))
    Panel.addConnection(Panel.localPlayerButton.MouseButton1Click:Connect(function()
        Panel.toggleSidePanel(Panel.localFrame)
    end))
    Panel.addConnection(Panel.settingsButton.MouseButton1Click:Connect(function()
        Panel.toggleSidePanel(Panel.settingsFrame)
    end))
    Panel.addConnection(Panel.settingsCloseButton.MouseButton1Click:Connect(function()
        Panel.animatePanel(Panel.settingsFrame, false)
    end))
    Panel.mouse = Panel.LocalPlayer:GetMouse()
    Panel.mouseIsOverOurGui = function()
        local guiObjects = Panel.PlayerGui:GetGuiObjectsAtPosition(Panel.mouse.X, Panel.mouse.Y)
        for _, object in ipairs(guiObjects) do
            if object:IsDescendantOf(Panel.gui) then
                return true
            end
        end
        return false
    end
    Panel.doClickTP = function()
        if not Panel.state.ClickTP or not Panel.isCharacterReady() then
            return
        end
        if Panel.mouseIsOverOurGui() then
            return
        end
        if not Panel.mouse.Hit or not Panel.consumeTeleportCooldown() then
            return
        end
        Panel.safeCall("Click TP", function()
            Panel.HumanoidRootPart.CFrame = CFrame.new(Panel.mouse.Hit.Position + Vector3.new(0, 3, 0))
        end)
    end
    Panel.addConnection(Panel.mouse.Button1Down:Connect(function()
        Panel.doClickTP()
    end))
    Panel.setClickTP = function(enabled)
        Panel.state.ClickTP = enabled
        Panel.setButtonState(Panel.clickTPButton, enabled, "Click TP: " .. (enabled and "ON" or "OFF"))
    end
    Panel.addConnection(Panel.clickTPButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle Click TP", function()
            Panel.setClickTP(not Panel.state.ClickTP)
        end)
    end))
    Panel.antiAFKConnection = nil
    Panel.stopAntiAFK = function()
        Panel.state.AntiAFK = false
        if Panel.antiAFKConnection then
            Panel.disconnectConnection(Panel.antiAFKConnection)
            Panel.antiAFKConnection = nil
        end
        Panel.setButtonState(Panel.antiAFKButton, false, "Anti-AFK: OFF")
    end
    Panel.startAntiAFK = function()
        Panel.state.AntiAFK = false
        Panel.setButtonState(Panel.antiAFKButton, false, "Anti-AFK: UNAVAILABLE")
        warn("[MegaPanel] Roblox LocalScripts cannot create VirtualInput. Anti-AFK input simulation is unavailable.")
    end
    Panel.setAntiAFK = function(enabled)
        if enabled then
            Panel.startAntiAFK()
        else
            Panel.stopAntiAFK()
        end
    end
    Panel.addConnection(Panel.antiAFKButton.MouseButton1Click:Connect(function()
        Panel.safeCall("toggle Anti-AFK", function()
            Panel.setAntiAFK(not Panel.state.AntiAFK)
        end)
    end))
    Panel.makeDraggable = function(handle, target)
        local dragging = false
        local dragStart
        local startPosition
        local activeInput
        Panel.addConnection(handle.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            dragging = true
            dragStart = input.Position
            startPosition = target.Position
            activeInput = input
            local changedConnection
            changedConnection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    activeInput = nil
                    Panel.disconnectConnection(changedConnection)
                    changedConnection = nil
                end
            end)
            Panel.addConnection(changedConnection)
        end))
        Panel.addConnection(handle.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                activeInput = input
            end
        end))
        Panel.addConnection(Panel.UserInputService.InputChanged:Connect(function(input)
            if not dragging or input ~= activeInput then
                return
            end
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end))
    end
    Panel.makeDraggable(Panel.title, Panel.mainFrame)
    Panel.makeDraggable(Panel.localTitle, Panel.localFrame)
    Panel.makeDraggable(Panel.playerTPTitle, Panel.playerTPFrame)
    Panel.makeDraggable(Panel.aimLabTitle, Panel.aimLabFrame)
    Panel.makeDraggable(Panel.settingsTitle, Panel.settingsFrame)
    Panel.setupMovementWatchers = function()
        if not Panel.Humanoid then
            return
        end
        if Panel.walkSpeedChangedConnection then
            Panel.disconnectConnection(Panel.walkSpeedChangedConnection)
        end
        if Panel.jumpPowerChangedConnection then
            Panel.disconnectConnection(Panel.jumpPowerChangedConnection)
        end
        Panel.walkSpeedChangedConnection = Panel.Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if not Panel.state.WalkSpeedEnabled and Panel.Humanoid and Panel.Humanoid.Parent then
                Panel.gameWalkSpeed = Panel.Humanoid.WalkSpeed
            end
        end)
        Panel.jumpPowerChangedConnection = Panel.Humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if not Panel.state.JumpPowerEnabled and Panel.Humanoid and Panel.Humanoid.Parent then
                Panel.gameJumpPower = Panel.Humanoid.JumpPower
            end
        end)
        Panel.addConnection(Panel.walkSpeedChangedConnection)
        Panel.addConnection(Panel.jumpPowerChangedConnection)
    end
    Panel.setupCharacter = function(newCharacter)
        if Panel.state.Flying then
            Panel.destroyFlyControllers()
        end
        if not newCharacter or Panel.destroyed then
            return false
        end
        local newHumanoid = newCharacter:FindFirstChildOfClass("Humanoid")
            or newCharacter:WaitForChild("Humanoid", Panel.CONFIG.Character.PartTimeout)
        local newRootPart = newCharacter:FindFirstChild("HumanoidRootPart")
            or newCharacter:WaitForChild("HumanoidRootPart", Panel.CONFIG.Character.PartTimeout)
        if Panel.destroyed or Panel.LocalPlayer.Character ~= newCharacter or not newHumanoid or not newRootPart then
            warn("[MegaPanel V14] Character setup skipped because the Humanoid or HumanoidRootPart was unavailable.")
            return false
        end
        Panel.Character = newCharacter
        Panel.Humanoid = newHumanoid
        Panel.HumanoidRootPart = newRootPart
        Panel.gameWalkSpeed = Panel.Humanoid.WalkSpeed
        Panel.gameJumpPower = Panel.Humanoid.JumpPower
        Panel.gameUseJumpPower = Panel.Humanoid.UseJumpPower
        if Panel.state.WalkSpeedEnabled then
            Panel.Humanoid.WalkSpeed = Panel.state.WalkSpeed
        end
        if Panel.state.JumpPowerEnabled then
            Panel.Humanoid.UseJumpPower = true
            Panel.Humanoid.JumpPower = Panel.state.JumpPower
        end
        if Panel.state.Noclip then
            table.clear(Panel.noclipOriginal)
            Panel.applyNoclipToCharacter()
        end
        if Panel.humanoidDiedConnection then
            Panel.disconnectConnection(Panel.humanoidDiedConnection)
        end
        Panel.humanoidDiedConnection = Panel.Humanoid.Died:Connect(function()
            if Panel.state.Flying then
                Panel.stopFlying()
            end
        end)
        Panel.addConnection(Panel.humanoidDiedConnection)
        task.defer(function()
            if Panel.state.Highlight then
                Panel.safeCall("post-respawn highlight refresh", Panel.refreshHighlights)
            end
        end)
        return true
    end
    Panel.addConnection(Panel.LocalPlayer.CharacterAdded:Connect(function(newCharacter)
        Panel.safeCall("CharacterAdded setup", function()
            local shouldFlyAgain = Panel.state.Flying
            local shouldNoclipAgain = Panel.state.Noclip
            if Panel.state.Flying then
                Panel.stopFlying()
            end
            table.clear(Panel.noclipOriginal)
            if not Panel.setupCharacter(newCharacter) then
                return
            end
            Panel.setupMovementWatchers()
            if shouldNoclipAgain then
                Panel.state.Noclip = true
                Panel.setButtonState(Panel.noclipButton, true, "Noclip: ON")
                Panel.applyNoclipToCharacter()
            end
            if shouldFlyAgain then
                task.defer(function()
                    if Panel.isCharacterReady() then
                        Panel.startFlying()
                    end
                end)
            end
        end)
    end))
    Panel.addConnection(Panel.LocalPlayer.CharacterRemoving:Connect(function(oldCharacter)
        if oldCharacter ~= Panel.Character then
            return
        end
        Panel.destroyFlyControllers()
        table.clear(Panel.noclipOriginal)
        if Panel.humanoidDiedConnection then
            Panel.disconnectConnection(Panel.humanoidDiedConnection)
            Panel.humanoidDiedConnection = nil
        end
        Panel.Character = nil
        Panel.Humanoid = nil
        Panel.HumanoidRootPart = nil
    end))
    Panel.lastNoclipUpdate = 0
    Panel.fpsFrames = 0
    Panel.fpsTimer = 0
    Panel.pingTimer = 0
    Panel.RunService:BindToRenderStep(
        "MegaPanelV13_Render",
        Enum.RenderPriority.Camera.Value + 1,
        function(deltaTime)
            if not Panel.gui.Parent then
                return
            end
            Panel.fpsFrames += 1
            Panel.fpsTimer += deltaTime
            Panel.pingTimer += deltaTime
            if Panel.fpsTimer >= 0.5 then
                local fpsValue = math.floor((Panel.fpsFrames / Panel.fpsTimer) + 0.5)
                Panel.fpsFrames = 0
                Panel.fpsTimer = 0
                Panel.fpsLabel.Text = "FPS: " .. fpsValue
            end
            if Panel.pingTimer >= 0.5 then
                Panel.pingTimer = 0
                Panel.safeCall("update Ping", function()
                    local ping = Panel.LocalPlayer:GetNetworkPing()
                    if typeof(ping) == "number" then
                        local pingMS = math.floor(ping * 1000 + 0.5)
                        Panel.pingLabel.Text = "PING: " .. pingMS .. " ms"
                    end
                end)
            end
            Panel.updateFly()
            Panel.updateFreecam(deltaTime)
            Panel.updateAimLabFOVPosition()
            Panel.updateAimbot(deltaTime)
            Panel.updateAutoShoot()
            if Panel.state.Highlight then
                Panel.refreshHighlights(false)
                Panel.updateHighlightInfo(false)
            end
            Panel.updateFullBright()
            if Panel.isCharacterReady() then
                if Panel.state.WalkSpeedEnabled and not Panel.state.Flying then
                    Panel.Humanoid.WalkSpeed = Panel.state.WalkSpeed
                end
                if Panel.state.JumpPowerEnabled and not Panel.state.Flying then
                    Panel.Humanoid.UseJumpPower = true
                    Panel.Humanoid.JumpPower = Panel.state.JumpPower
                end
            end
        end
    )
    Panel.featureActionNames = {
        ToggleGui = "MegaPanelV13_ToggleGui",
        Fly = "MegaPanelV13_Fly",
        Freecam = "MegaPanelV14_Freecam",
        InfiniteJump = "MegaPanelV13_InfiniteJump",
        Noclip = "MegaPanelV13_Noclip",
        Aimbot = "MegaPanelV13_Aimbot",
        AutoShoot = "MegaPanelV14_AutoShoot",
        NextTarget = "MegaPanelV13_NextTarget",
        AimbotSettings = "MegaPanelV14_AimLab",
        Highlight = "MegaPanelV13_Highlight",
        AntiAFK = "MegaPanelV13_AFKAlert",
        FullBright = "MegaPanelV13_FullBright",
        ClickTP = "MegaPanelV13_ClickTP",
        PlayerTP = "MegaPanelV13_PlayerTP",
        LocalPlayer = "MegaPanelV13_LocalPlayer",
    }
    Panel.keyCallbacks = {}
    Panel.bindKey = function(actionName, keyCode, callback)
        if not keyCode then
            return
        end
        Panel.keyCallbacks[actionName] = callback
        if not table.find(Panel.ActionNames, actionName) then
            table.insert(Panel.ActionNames, actionName)
        end
        Panel.ContextActionService:UnbindAction(actionName)
        Panel.ContextActionService:BindAction(
            actionName,
            function(_, inputState)
                if Panel.destroyed then
                    return Enum.ContextActionResult.Pass
                end
                if inputState ~= Enum.UserInputState.Begin then
                    return Enum.ContextActionResult.Pass
                end
                if Panel.pendingKeybind then
                    return Enum.ContextActionResult.Pass
                end
                if keyCode ~= Panel.CONFIG.FeatureKeys.ToggleGui
                    and Panel.UserInputService:GetFocusedTextBox() then
                    return Enum.ContextActionResult.Pass
                end
                Panel.safeCall("hotkey " .. actionName, callback)
                return Enum.ContextActionResult.Sink
            end,
            false,
            keyCode
        )
    end
    Panel.refreshFeatureKeyDisplay = function(featureName)
        local keyCode = Panel.CONFIG.FeatureKeys[featureName]
        local display = keyCode and Panel.getKeyDisplay(keyCode) or "NONE"
        local keyButton = Panel.featureKeyButtons and Panel.featureKeyButtons[featureName]
        if keyButton and keyButton.Parent then
            keyButton.Text = display
        end
        local mainLabel = Panel.mainHotkeyLabels and Panel.mainHotkeyLabels[featureName]
        if mainLabel and mainLabel.Parent then
            mainLabel.Text = display
        end
    end
    Panel.setFeatureKey = function(featureName, keyCode)
        local actionName = Panel.featureActionNames[featureName]
        if not actionName or not keyCode or not Panel.keyCallbacks[actionName] then
            return false
        end
        for otherFeature, otherKey in pairs(Panel.CONFIG.FeatureKeys) do
            if otherFeature ~= featureName and otherKey == keyCode then
                return false
            end
        end
        Panel.CONFIG.FeatureKeys[featureName] = keyCode
        Panel.bindKey(actionName, keyCode, Panel.keyCallbacks[actionName])
        Panel.refreshFeatureKeyDisplay(featureName)
        Panel.scheduleAppearanceSave()
        return true
    end
    Panel.startKeyCapture = function(featureName)
        if not Panel.CONFIG.FeatureKeys[featureName] then
            return
        end
        Panel.pendingKeybind = featureName
        local button = Panel.featureKeyButtons and Panel.featureKeyButtons[featureName]
        if button then
            button.Text = "PRESS KEY"
        end
    end
    Panel.addConnection(Panel.UserInputService.InputBegan:Connect(function(input)
        local featureName = Panel.pendingKeybind
        if not featureName or input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local keyCode = input.KeyCode
        if keyCode == Enum.KeyCode.Unknown then
            return
        end
        if keyCode == Enum.KeyCode.Escape then
            Panel.pendingKeybind = nil
            Panel.refreshFeatureKeyDisplay(featureName)
            return
        end
        if not Panel.setFeatureKey(featureName, keyCode) then
            local button = Panel.featureKeyButtons and Panel.featureKeyButtons[featureName]
            if button then
                button.Text = "KEY USED"
            end
            return
        end
        task.defer(function()
            if Panel.pendingKeybind == featureName then
                Panel.pendingKeybind = nil
                Panel.refreshFeatureKeyDisplay(featureName)
            end
        end)
    end))
    Panel.bindKey("MegaPanelV13_ToggleGui", Panel.CONFIG.FeatureKeys.ToggleGui, function()
        Panel.toggleGuiVisibility()
    end)
    Panel.bindKey("MegaPanelV14_Freecam", Panel.CONFIG.FeatureKeys.Freecam, function()
        Panel.toggleFreecam()
    end)
    Panel.bindKey("MegaPanelV13_Fly", Panel.CONFIG.FeatureKeys.Fly, function()
        if Panel.state.Flying then
            Panel.stopFlying()
        else
            Panel.startFlying()
        end
    end)
    Panel.bindKey("MegaPanelV13_InfiniteJump", Panel.CONFIG.FeatureKeys.InfiniteJump, function()
        Panel.setInfiniteJump(not Panel.state.InfiniteJump)
    end)
    Panel.bindKey("MegaPanelV13_Noclip", Panel.CONFIG.FeatureKeys.Noclip, function()
        Panel.setNoclip(not Panel.state.Noclip)
    end)
    Panel.bindKey("MegaPanelV13_Aimbot", Panel.CONFIG.FeatureKeys.Aimbot, function()
        Panel.setAimbot(not Panel.state.Aimbot)
    end)
    Panel.bindKey("MegaPanelV14_AutoShoot", Panel.CONFIG.FeatureKeys.AutoShoot, function()
        Panel.setAutoShoot(not Panel.state.AutoShoot)
    end)
    Panel.bindKey("MegaPanelV13_NextTarget", Panel.CONFIG.FeatureKeys.NextTarget, function()
        if Panel.state.Aimbot then
            Panel.nextTarget()
        end
    end)
    Panel.bindKey("MegaPanelV14_AimLab", Panel.CONFIG.FeatureKeys.AimbotSettings, function()
        Panel.togglePanel(Panel.aimLabFrame)
    end)
    Panel.bindKey("MegaPanelV13_Highlight", Panel.CONFIG.FeatureKeys.Highlight, function()
        Panel.setHighlight(not Panel.state.Highlight)
    end)
    Panel.bindKey("MegaPanelV13_AFKAlert", Panel.CONFIG.FeatureKeys.AntiAFK, function()
        Panel.setAntiAFK(not Panel.state.AntiAFK)
    end)
    Panel.bindKey("MegaPanelV13_FullBright", Panel.CONFIG.FeatureKeys.FullBright, function()
        Panel.setFullBright(not Panel.state.FullBright)
    end)
    Panel.bindKey("MegaPanelV13_ClickTP", Panel.CONFIG.FeatureKeys.ClickTP, function()
        Panel.setClickTP(not Panel.state.ClickTP)
    end)
    Panel.bindKey("MegaPanelV13_PlayerTP", Panel.CONFIG.FeatureKeys.PlayerTP, function()
        Panel.toggleSidePanel(Panel.playerTPFrame)
    end)
    Panel.bindKey("MegaPanelV13_LocalPlayer", Panel.CONFIG.FeatureKeys.LocalPlayer, function()
        Panel.toggleSidePanel(Panel.localFrame)
    end)
    for featureName in pairs(Panel.CONFIG.FeatureKeys) do
        Panel.refreshFeatureKeyDisplay(featureName)
    end
    Panel.getCharacterParts()
    Panel.snapshotGameMovementValues()
    Panel.setupCharacter(Panel.Character)
    Panel.setupMovementWatchers()
    Panel.safeCall("initial highlight refresh", Panel.refreshHighlights)
    Panel.setButtonState(Panel.infiniteJumpButton, Panel.state.InfiniteJump, "Infinite Jump: " .. (Panel.state.InfiniteJump and "ON" or "OFF"))
    Panel.setButtonState(Panel.flyButton, Panel.state.Flying, "Fly: " .. (Panel.state.Flying and "ON" or "OFF"))
    Panel.setButtonState(Panel.freecamButton, Panel.state.Freecam, "Freecam: " .. (Panel.state.Freecam and "ON (O)" or "OFF (O)"))
    Panel.setButtonState(Panel.aimbotButton, Panel.state.Aimbot, "Aimbot: " .. (Panel.state.Aimbot and "ON" or "OFF"))
    Panel.setButtonState(Panel.autoShootButton, Panel.state.AutoShoot, "Auto Shoot: " .. (Panel.state.AutoShoot and "ON" or "OFF"))
    Panel.refreshAimLabUI()
    Panel.setButtonState(Panel.noclipButton, Panel.state.Noclip, "Noclip: " .. (Panel.state.Noclip and "ON" or "OFF"))
    Panel.setButtonState(Panel.highlightButton, Panel.state.Highlight, "ESP: " .. (Panel.state.Highlight and "ON" or "OFF"))
    Panel.setButtonState(Panel.walkSpeedToggle, Panel.state.WalkSpeedEnabled, "WalkSpeed: " .. (Panel.state.WalkSpeedEnabled and "ON" or "OFF"))
    Panel.setButtonState(Panel.jumpPowerToggle, Panel.state.JumpPowerEnabled, "JumpPower: " .. (Panel.state.JumpPowerEnabled and "ON" or "OFF"))
    Panel.setButtonState(Panel.antiAFKButton, Panel.state.AntiAFK, "Anti-AFK: " .. (Panel.state.AntiAFK and "ON" or "OFF"))
    Panel.setButtonState(Panel.clickTPButton, Panel.state.ClickTP, "Click TP: " .. (Panel.state.ClickTP and "ON" or "OFF"))
    Panel.setButtonState(Panel.fullBrightButton, Panel.state.FullBright, "FullBright: " .. (Panel.state.FullBright and "ON" or "OFF"))
    Panel.applyVisualSettings()
    Panel.refreshAppearanceControls()
    Panel.cleanup = function()
        if Panel.destroyed then
            return
        end
        Panel.destroyed = true
        Panel.state.InfiniteJump = false
        Panel.state.Aimbot = false
        Panel.state.AutoShoot = false
        Panel.stopAutoShootInput()
        Panel.state.CurrentTarget = nil
        Panel.aimLabFOVCircle.Visible = false
        Panel.aimTargetMarker.Visible = false
        Panel.state.Noclip = false
        Panel.state.ClickTP = false
        Panel.state.Highlight = false
        Panel.state.WalkSpeedEnabled = false
        Panel.state.JumpPowerEnabled = false
        Panel.applyWalkSpeed()
        Panel.applyJumpPower()
        if Panel.activeEmoteTrack then
            pcall(function()
                Panel.activeEmoteTrack:Stop(0.1)
                Panel.activeEmoteTrack:Destroy()
            end)
            Panel.activeEmoteTrack = nil
        end
        if Panel.activeEmoteAnimation then
            Panel.activeEmoteAnimation:Destroy()
            Panel.activeEmoteAnimation = nil
        end
        if Panel.state.Flying then
            Panel.stopFlying()
        end
        if Panel.state.Freecam then
            Panel.stopFreecam()
        end
        if Panel.state.AntiAFK then
            Panel.stopAntiAFK()
        end
        if Panel.originalLighting then
            Panel.state.FullBright = false
            Panel.stopFullBright()
        end
        Panel.stopNoclip()
        Panel.RunService:UnbindFromRenderStep("MegaPanelV13_Render")
        for _, actionName in ipairs(Panel.ActionNames) do
            Panel.ContextActionService:UnbindAction(actionName)
        end
        table.clear(Panel.ActionNames)
        for player, info in pairs(Panel.highlights) do
            if info and info.highlight then
                Panel.safeCall("cleanup highlight", function()
                    info.highlight:Destroy()
                end)
            end
            if info and info.billboard then
                Panel.safeCall("cleanup highlight info", function()
                    info.billboard:Destroy()
                end)
            end
            Panel.highlights[player] = nil
        end
        for model in pairs(Panel.trainingHighlights or {}) do
            Panel.safeCall("cleanup Studio NPC ESP", Panel.clearTrainingHighlight, model)
        end
        if Panel.highlightFolder then
            Panel.safeCall("cleanup highlight folder", function()
                Panel.highlightFolder:Destroy()
        end)
        end
        Panel.cleanupConnections()
        if Panel.gui then
            Panel.safeCall("cleanup GUI", function()
                Panel.gui:Destroy()
            end)
        end
        if Panel.shutdownFunction then
            local oldShutdownFunction = Panel.shutdownFunction
            Panel.shutdownFunction = nil
            task.defer(function()
                if oldShutdownFunction.Parent then
                    oldShutdownFunction:Destroy()
                end
            end)
        end
    end
    Panel.shutdownFunction = Instance.new("BindableFunction")
    Panel.shutdownFunction.Name = "MegaPanelV13_Shutdown"
    Panel.shutdownFunction.OnInvoke = function()
        Panel.cleanup()
        return true
    end
    Panel.shutdownFunction.Parent = Panel.PlayerGui
    Panel.addConnection(Panel.closeButton.MouseButton1Click:Connect(function()
        Panel.guiVisible = false
        Panel.animatePanel(Panel.mainFrame, false)
        if Panel.localFrame.Visible then
            Panel.animatePanel(Panel.localFrame, false)
        end
        if Panel.playerTPFrame.Visible then
            Panel.animatePanel(Panel.playerTPFrame, false)
        end
        if Panel.aimLabFrame.Visible then
            Panel.animatePanel(Panel.aimLabFrame, false)
        end
        if Panel.settingsFrame.Visible then
            Panel.animatePanel(Panel.settingsFrame, false)
        end
        Panel.aimLabFOVCircle.Visible = false
        task.delay(Panel.PANEL_CLOSE_INFO.Time + 0.05, Panel.cleanup)
    end))
    print("[MegaPanel V14 Cosmic] loaded successfully.")
    print("[MegaPanel V14 Cosmic] F1 = GUI")
    print("[MegaPanel V14 Cosmic] X = Aimbot")
    print("[MegaPanel V14 Cosmic] C = Next Target")
    print("[MegaPanel V14 Cosmic] H = ESP")
    print("[MegaPanel V14 Cosmic] K = Anti-AFK")

end

local bootSucceeded, bootError = xpcall(Panel.initialize, function(err)
    return debug.traceback(tostring(err), 2)
end)

if bootSucceeded then
    if Panel.bootGui and Panel.bootGui.Parent then
        Panel.bootGui:Destroy()
    end
    print("[MegaPanel] Initialization completed.")
else
    warn("[MegaPanel] INITIALIZATION FAILED:\n" .. tostring(bootError))
    if Panel.bootLabel and Panel.bootLabel.Parent then
        Panel.bootLabel.Text = "MEGA PANEL ERROR: " .. string.sub(tostring(bootError), 1, 260)
        Panel.bootLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
        Panel.bootFrame.Size = UDim2.fromOffset(560, 100)
    end
end
