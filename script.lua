local _MP = {}
-- Module-level values share one namespace to stay below Luau's 200 local-register limit.
_MP.Players = game:GetService("Players")
_MP.UserInputService = game:GetService("UserInputService")
_MP.RunService = game:GetService("RunService")
_MP.TweenService = game:GetService("TweenService")
_MP.Lighting = game:GetService("Lighting")
_MP.ContextActionService = game:GetService("ContextActionService")
_MP.CollectionService = game:GetService("CollectionService")
warn("[MegaPanel] Boot checkpoint 1: script started")
-- This panel is a client-side Studio test LocalScript.
if not _MP.RunService:IsClient() then
    warn("[MegaPanel] This file must run as a LocalScript on the client.")
    return
end

_MP.LocalPlayer = _MP.Players.LocalPlayer
if not _MP.LocalPlayer then
    warn("[MegaPanel] Players.LocalPlayer is unavailable. Put this LocalScript in StarterPlayerScripts.")
    return
end
warn("[MegaPanel] Boot checkpoint 2: LocalPlayer found")

_MP.PlayerGui = _MP.LocalPlayer:WaitForChild("PlayerGui", 10)
if not _MP.PlayerGui then
    warn("[MegaPanel] PlayerGui did not become available within 10 seconds.")
    return
end
warn("[MegaPanel] Boot checkpoint 3: PlayerGui found")
_MP.bootGui = Instance.new("ScreenGui")
_MP.bootGui.Name = "MegaPanelBootDiagnostics"
_MP.bootGui.ResetOnSpawn = false
_MP.bootGui.IgnoreGuiInset = true
_MP.bootGui.DisplayOrder = 2147483647
_MP.bootFrame = Instance.new("Frame")
_MP.bootFrame.Name = "Status"
_MP.bootFrame.Size = UDim2.fromOffset(430, 52)
_MP.bootFrame.Position = UDim2.fromOffset(12, 12)
_MP.bootFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
_MP.bootFrame.BorderSizePixel = 0
_MP.bootFrame.ZIndex = 1000
_MP.bootFrame.Parent = _MP.bootGui
_MP.bootLabel = Instance.new("TextLabel")
_MP.bootLabel.Size = UDim2.new(1, -20, 1, -12)
_MP.bootLabel.Position = UDim2.fromOffset(10, 6)
_MP.bootLabel.BackgroundTransparency = 1
_MP.bootLabel.Text = "MEGA PANEL: INITIALIZING..."
_MP.bootLabel.TextColor3 = Color3.fromRGB(255, 170, 60)
_MP.bootLabel.TextSize = 14
_MP.bootLabel.Font = Enum.Font.GothamBold
_MP.bootLabel.TextXAlignment = Enum.TextXAlignment.Left
_MP.bootLabel.TextWrapped = true
_MP.bootLabel.ZIndex = 1001
_MP.bootLabel.Parent = _MP.bootFrame
_MP.bootGui.Parent = _MP.PlayerGui
warn("[MegaPanel] Diagnostic bootstrap UI is visible.")

_MP.initialize = function()
    _MP.milion = 1000000
    _MP.CONFIG = {
        UI = {
            DisplayOrder = 2147483647,
            MainSize = Vector2.new(250, 590),
            LocalSize = Vector2.new(315, 555),
            PlayerTPSize = Vector2.new(235, 325),
            MainPosition = UDim2.fromOffset(20, 140),
            LocalPosition = UDim2.fromOffset(285, 120),
            PlayerTPPosition = UDim2.fromOffset(285, 150),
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
            Gray = Color3.fromRGB(177, 177, 177),
            Green = Color3.fromRGB(60, 220, 110),
            Red = Color3.fromRGB(235, 70, 70),
            Yellow = Color3.fromRGB(255, 225, 60),
            BlueGray = Color3.fromRGB(95, 105, 115),
        },
        WalkSpeed = {
            DefaultCustom = 50,
            Min = 1,
            Max = _MP.milion,
        },
        JumpPower = {
            DefaultCustom = 50,
            Min = 0,
            Max = _MP.milion,
        },
        Fly = {
            DefaultSpeed = 100,
            MinSpeed = 10,
            MaxSpeed = _MP.milion,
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
        Bhop = {
            Interval = 0.1,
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
            InfiniteJump = Enum.KeyCode.Z,
            Noclip = Enum.KeyCode.T,
            Bhop = Enum.KeyCode.B,
            Aimbot = Enum.KeyCode.X,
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
    _MP.safeCall = function(label, callback, ...)
        local ok, result = pcall(callback, ...)
        if not ok then
            warn("[MegaPanel V13] " .. tostring(label) .. " failed:", result)
            return nil
        end
        return result
    end
    _MP.state = {
        InfiniteJump = false,
        Flying = false,
        Noclip = false,
        Bhop = false,
        Aimbot = false,
        Highlight = true,
        FullBright = false,
        ClickTP = false,
        AntiAFK = false,
        WalkSpeedEnabled = false,
        JumpPowerEnabled = false,
        WalkSpeed = _MP.CONFIG.WalkSpeed.DefaultCustom,
        JumpPower = _MP.CONFIG.JumpPower.DefaultCustom,
        FlySpeed = _MP.CONFIG.Fly.DefaultSpeed,
        TargetIndex = 1,
        CurrentTarget = nil,
    }
    _MP.Character = nil
    _MP.Humanoid = nil
    _MP.HumanoidRootPart = nil
    _MP.gameWalkSpeed = 16
    _MP.gameJumpPower = 50
    _MP.gameUseJumpPower = true
    _MP.humanoidDiedConnection = nil
    _MP.walkSpeedChangedConnection = nil
    _MP.jumpPowerChangedConnection = nil
    _MP.Connections = {}
    _MP.PlayerConnections = {}
    _MP.InstanceConnections = {}
    _MP.ActionNames = {}
    _MP.destroyed = false
    _MP.shutdownFunction = nil
    _MP.addConnection = function(connection)
        if connection then
            table.insert(_MP.Connections, connection)
        end
        return connection
    end
    _MP.disconnectConnection = function(connection)
        if not connection then
            return
        end

        if connection.Connected then
            connection:Disconnect()
        end

        for index = #_MP.Connections, 1, -1 do
            if _MP.Connections[index] == connection then
                table.remove(_MP.Connections, index)
            end
        end
    end
    _MP.addInstanceConnection = function(instance, connection)
        if not instance or not connection then
            return connection
        end

        local instanceList = _MP.InstanceConnections[instance]
        if not instanceList then
            instanceList = {}
            _MP.InstanceConnections[instance] = instanceList
        end

        table.insert(instanceList, connection)
        return _MP.addConnection(connection)
    end
    _MP.disconnectInstanceConnections = function(instance)
        local instanceList = _MP.InstanceConnections[instance]
        if not instanceList then
            return
        end

        for index = #instanceList, 1, -1 do
            _MP.disconnectConnection(instanceList[index])
        end

        _MP.InstanceConnections[instance] = nil
    end
    _MP.addPlayerConnection = function(player, connection)
        if not player or not connection then
            return connection
        end

        local playerList = _MP.PlayerConnections[player]
        if not playerList then
            playerList = {}
            _MP.PlayerConnections[player] = playerList
        end

        table.insert(playerList, connection)
        return _MP.addConnection(connection)
    end
    _MP.disconnectPlayerConnections = function(player)
        local playerList = _MP.PlayerConnections[player]
        if not playerList then
            return
        end

        for index = #playerList, 1, -1 do
            _MP.disconnectConnection(playerList[index])
        end

        _MP.PlayerConnections[player] = nil
    end
    _MP.cleanupConnections = function()
        while #_MP.Connections > 0 do
            local connection = table.remove(_MP.Connections)
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end

        table.clear(_MP.PlayerConnections)
        table.clear(_MP.InstanceConnections)
    end
    _MP.existingShutdownFunction = _MP.PlayerGui:FindFirstChild("MegaPanelV13_Shutdown")
    if _MP.existingShutdownFunction then
        if _MP.existingShutdownFunction:IsA("BindableFunction") then
            _MP.safeCall("cleanup previous panel instance", function()
                _MP.existingShutdownFunction:Invoke()
            end)
        end
        if _MP.existingShutdownFunction.Parent then
            _MP.existingShutdownFunction:Destroy()
        end
    end
    _MP.RunService:UnbindFromRenderStep("MegaPanelV13_Render")
    for _, actionName in ipairs({
        "MegaPanelV13_ToggleGui",
        "MegaPanelV13_Fly",
        "MegaPanelV13_InfiniteJump",
        "MegaPanelV13_Noclip",
        "MegaPanelV13_Bhop",
        "MegaPanelV13_Aimbot",
        "MegaPanelV13_NextTarget",
        "MegaPanelV13_Highlight",
        "MegaPanelV13_AFKAlert",
        "MegaPanelV13_FullBright",
        "MegaPanelV13_ClickTP",
        "MegaPanelV13_PlayerTP",
        "MegaPanelV13_LocalPlayer",
        "MegaPanelV14_AimLab",
    }) do
        _MP.ContextActionService:UnbindAction(actionName)
    end
    _MP.existingGui = _MP.PlayerGui:FindFirstChild("MegaPanelV13")
    if _MP.existingGui then
        _MP.safeCall("destroy old GUI", function()
            _MP.existingGui:Destroy()
        end)
    end
    _MP.addCorner = function(instance, radius)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius or _MP.CONFIG.UI.CornerRadius)
        corner.Parent = instance
        return corner
    end
    _MP.addStroke = function(instance, color, transparency, thickness)
        local stroke = Instance.new("UIStroke")
        stroke.Color = color or Color3.new(1, 1, 1)
        stroke.Transparency = transparency or 0
        stroke.Thickness = thickness or 1
        stroke.Parent = instance
        return stroke
    end
    _MP.addPadding = function(instance, left, right, top, bottom)
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, left or 0)
        padding.PaddingRight = UDim.new(0, right or 0)
        padding.PaddingTop = UDim.new(0, top or 0)
        padding.PaddingBottom = UDim.new(0, bottom or 0)
        padding.Parent = instance
        return padding
    end
    _MP.getKeyDisplay = function(keyCode)
        local display = _MP.safeCall("get key display", function()
            return _MP.UserInputService:GetStringForKeyCode(keyCode)
        end)
        if display and display ~= "" then
            return string.upper(display)
        end
        local raw = tostring(keyCode):gsub("Enum.KeyCode.", "")
        return string.upper(raw)
    end
    _MP.applySciFiSurface = function(frame)
        frame.BackgroundColor3 = _MP.CONFIG.UI.Dark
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
        _MP.addStroke(frame, Color3.fromRGB(255, 255, 255), 0.12, 1.25)
        local width = math.max(frame.Size.X.Offset, 180)
        local height = math.max(frame.Size.Y.Offset, 100)
        local spacing = 36
        for y = 12, height - 12, spacing do
            for x = 12, width - 12, spacing do
                local stud = Instance.new("Frame")
                stud.Name = "ClassicStud"
                stud.Size = UDim2.fromOffset(6, 6)
                stud.Position = UDim2.fromOffset(x, y)
                stud.BackgroundColor3 = _MP.CONFIG.UI.Stud
                stud.BackgroundTransparency = 0.91
                stud.BorderSizePixel = 0
                stud.ZIndex = frame.ZIndex
                stud.Parent = frame
                _MP.addCorner(stud, 3)
                _MP.addStroke(stud, Color3.fromRGB(255, 255, 255), 0.92, 1)
            end
        end
    end
    _MP.gui = Instance.new("ScreenGui")
    _MP.gui.Name = "MegaPanelV13"
    _MP.gui.ResetOnSpawn = false
    _MP.gui.IgnoreGuiInset = true
    _MP.gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    _MP.gui.DisplayOrder = _MP.CONFIG.UI.DisplayOrder
    _MP.gui.Enabled = true
    _MP.gui.Parent = _MP.PlayerGui
    warn("[MegaPanel] Boot checkpoint 4: ScreenGui parented to PlayerGui")
    _MP.mainFrame = Instance.new("Frame")
    _MP.mainFrame.Name = "MainPanel"
    _MP.mainFrame.Size = UDim2.fromOffset(_MP.CONFIG.UI.MainSize.X, _MP.CONFIG.UI.MainSize.Y)
    _MP.mainFrame.Position = _MP.CONFIG.UI.MainPosition
    _MP.mainFrame.BackgroundColor3 = _MP.CONFIG.UI.Panel
    _MP.mainFrame.BorderSizePixel = 0
    _MP.mainFrame.ZIndex = 1000
    _MP.mainFrame.Visible = true
    _MP.mainFrame.Parent = _MP.gui
    warn("[MegaPanel] Boot checkpoint 5: main frame parented; panel should be visible")
    _MP.addCorner(_MP.mainFrame, _MP.CONFIG.UI.CornerRadius)
    _MP.applySciFiSurface(_MP.mainFrame)
    _MP.title = Instance.new("TextLabel")
    _MP.title.Name = "Title"
    _MP.title.Size = UDim2.new(1, -54, 0, 38)
    _MP.title.Position = UDim2.fromOffset(12, 8)
    _MP.title.BackgroundTransparency = 1
    _MP.title.Text = "MEGA PANEL V14"
    _MP.title.TextColor3 = Color3.fromRGB(217, 95, 2)
    _MP.title.TextSize = 20
    _MP.title.Font = Enum.Font.GothamBold
    _MP.title.TextXAlignment = Enum.TextXAlignment.Left
    _MP.title.ZIndex = 1001
    _MP.title.Parent = _MP.mainFrame
    _MP.versionLabel = Instance.new("TextLabel")
    _MP.versionLabel.Name = "VersionLabel"
    _MP.versionLabel.Size = UDim2.new(1, -24, 0, 20)
    _MP.versionLabel.Position = UDim2.fromOffset(12, 43)
    _MP.versionLabel.BackgroundTransparency = 1
    _MP.versionLabel.Text = "COSMIC • V14 • LOCAL"
    _MP.versionLabel.TextColor3 = _MP.CONFIG.UI.Gray
    _MP.versionLabel.TextSize = 11
    _MP.versionLabel.Font = Enum.Font.Gotham
    _MP.versionLabel.TextXAlignment = Enum.TextXAlignment.Left
    _MP.versionLabel.ZIndex = 1001
    _MP.versionLabel.Parent = _MP.mainFrame
    _MP.closeButton = Instance.new("TextButton")
    _MP.closeButton.Name = "Close"
    _MP.closeButton.Size = UDim2.fromOffset(32, 32)
    _MP.closeButton.Position = UDim2.new(1, -42, 0, 8)
    _MP.closeButton.BackgroundColor3 = _MP.CONFIG.UI.Button
    _MP.closeButton.Text = "X"
    _MP.closeButton.TextColor3 = Color3.new(1, 1, 1)
    _MP.closeButton.TextSize = 16
    _MP.closeButton.Font = Enum.Font.GothamBold
    _MP.closeButton.AutoButtonColor = false
    _MP.closeButton.ZIndex = 1005
    _MP.closeButton.Parent = _MP.mainFrame
    _MP.addCorner(_MP.closeButton, 7)
    _MP.addStroke(_MP.closeButton, Color3.fromRGB(255, 255, 255), 0.42, 1)
    _MP.targetStatus = Instance.new("TextLabel")
    _MP.targetStatus.Name = "TargetStatus"
    _MP.targetStatus.Size = UDim2.new(1, -24, 0, 28)
    _MP.targetStatus.Position = UDim2.fromOffset(12, 72)
    _MP.targetStatus.BackgroundColor3 = _MP.CONFIG.UI.Darker
    _MP.targetStatus.Text = "TARGET: NONE"
    _MP.targetStatus.TextColor3 = _MP.CONFIG.UI.Gray
    _MP.targetStatus.TextSize = 12
    _MP.targetStatus.Font = Enum.Font.GothamBold
    _MP.targetStatus.TextXAlignment = Enum.TextXAlignment.Left
    _MP.targetStatus.ZIndex = 1001
    _MP.targetStatus.Parent = _MP.mainFrame
    _MP.addCorner(_MP.targetStatus, 7)
    _MP.addStroke(_MP.targetStatus, Color3.fromRGB(255, 255, 255), 0.78, 1)
    _MP.addPadding(_MP.targetStatus, 10, 8, 0, 0)
    _MP.buttonIndex = 0
    _MP.createButton = function(parent, text, keyCode)
        _MP.buttonIndex += 1
        local button = Instance.new("TextButton")
        button.Name = "Button_" .. _MP.buttonIndex
        button.Size = UDim2.new(1, -24, 0, 40)
        button.BackgroundColor3 = _MP.CONFIG.UI.Button
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.ZIndex = 1001
        button.Parent = parent
        _MP.addCorner(button, _MP.CONFIG.UI.ButtonCornerRadius)
        _MP.addStroke(button, Color3.fromRGB(255, 255, 255), 0.56, 1)
        local edgeAccent = Instance.new("Frame")
        edgeAccent.Name = "OrangeAccent"
        edgeAccent.Size = UDim2.new(0, 3, 1, -12)
        edgeAccent.Position = UDim2.fromOffset(4, 6)
        edgeAccent.BackgroundColor3 = _MP.CONFIG.UI.Orange
        edgeAccent.BorderSizePixel = 0
        edgeAccent.ZIndex = 1002
        edgeAccent.Parent = button
        _MP.addCorner(edgeAccent, 2)
        local buttonText = Instance.new("TextLabel")
        buttonText.Name = "Text"
        buttonText.Size = UDim2.new(1, keyCode and -68 or -20, 1, 0)
        buttonText.Position = UDim2.fromOffset(10, 0)
        buttonText.BackgroundTransparency = 1
        buttonText.Text = text
        buttonText.TextColor3 = _MP.CONFIG.UI.White
        buttonText.TextStrokeColor3 = _MP.CONFIG.UI.Orange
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
            keySlot.BackgroundColor3 = _MP.CONFIG.UI.Darker
            keySlot.BackgroundTransparency = 0.12
            keySlot.Text = _MP.getKeyDisplay(keyCode)
            keySlot.TextColor3 = _MP.CONFIG.UI.White
            keySlot.TextSize = 10
            keySlot.Font = Enum.Font.GothamBold
            keySlot.TextXAlignment = Enum.TextXAlignment.Center
            keySlot.TextYAlignment = Enum.TextYAlignment.Center
            keySlot.ZIndex = 1003
            keySlot.Parent = button
            _MP.addCorner(keySlot, 6)
            _MP.addStroke(keySlot, Color3.fromRGB(255, 255, 255), 0.55, 1)
        end
        _MP.addConnection(button.MouseEnter:Connect(function()
            if not button.Parent then
                return
            end
            _MP.TweenService:Create(
                button,
                TweenInfo.new(0.12),
                {BackgroundColor3 = button:GetAttribute("Active") and _MP.CONFIG.UI.OrangeHover or _MP.CONFIG.UI.ButtonHover}
            ):Play()
        end))
        _MP.addConnection(button.MouseLeave:Connect(function()
            if not button.Parent then
                return
            end
            _MP.TweenService:Create(
                button,
                TweenInfo.new(0.12),
                {BackgroundColor3 = button:GetAttribute("Active") and _MP.CONFIG.UI.Orange or _MP.CONFIG.UI.Button}
            ):Play()
        end))
        return button, buttonText
    end
    _MP.setButtonState = function(button, enabled, customLabel)
        if not button or not button.Parent then
            return
        end
        button:SetAttribute("Active", enabled)
        local label = button:FindFirstChild("Text")
        if label then
            label.Text = customLabel
        end
        _MP.TweenService:Create(
            button,
            TweenInfo.new(0.12),
            {BackgroundColor3 = enabled and _MP.CONFIG.UI.Orange or _MP.CONFIG.UI.Button}
        ):Play()
    end
    _MP.createMainButton = function(text, keyCode)
        local button = _MP.createButton(_MP.mainFrame, text, keyCode)
        button.Position = UDim2.fromOffset(12, 108 + ((_MP.buttonIndex - 1) * 46))
        return button
    end
    _MP.infiniteJumpButton = _MP.createMainButton("Inf. Jump: OFF", _MP.CONFIG.FeatureKeys.InfiniteJump)
    _MP.flyButton = _MP.createMainButton("Flying: OFF", _MP.CONFIG.FeatureKeys.Fly)
    _MP.aimbotButton = _MP.createMainButton("Aim Assist: OFF", _MP.CONFIG.FeatureKeys.Aimbot)
    _MP.noclipButton = _MP.createMainButton("Noclip: OFF", _MP.CONFIG.FeatureKeys.Noclip)
    _MP.bhopButton = _MP.createMainButton("Bhop: OFF", _MP.CONFIG.FeatureKeys.Bhop)
    _MP.highlightButton = _MP.createMainButton("Highlight: ON", _MP.CONFIG.FeatureKeys.Highlight)
    _MP.playerTPButton = _MP.createMainButton("Player TP", _MP.CONFIG.FeatureKeys.PlayerTP)
    _MP.localPlayerButton = _MP.createMainButton("LocalPlayer", _MP.CONFIG.FeatureKeys.LocalPlayer)
    _MP.aimLabButton = _MP.createMainButton("Aim Lab Settings", _MP.CONFIG.FeatureKeys.AimbotSettings)
    _MP.noteLabel = Instance.new("TextLabel")
    _MP.noteLabel.Name = "Note"
    _MP.noteLabel.Size = UDim2.new(1, -24, 0, 50)
    _MP.noteLabel.Position = UDim2.new(0, 12, 1, -58)
    _MP.noteLabel.BackgroundTransparency = 1
    _MP.noteLabel.Text = "C = next target\nF1 = show / hide panel"
    _MP.noteLabel.TextColor3 = _MP.CONFIG.UI.Gray
    _MP.noteLabel.TextSize = 11
    _MP.noteLabel.Font = Enum.Font.Gotham
    _MP.noteLabel.TextXAlignment = Enum.TextXAlignment.Left
    _MP.noteLabel.TextYAlignment = Enum.TextYAlignment.Bottom
    _MP.noteLabel.ZIndex = 1001
    _MP.noteLabel.Parent = _MP.mainFrame
    _MP.localFrame = Instance.new("Frame")
    _MP.localFrame.Name = "LocalPlayerPanel"
    _MP.localFrame.Size = UDim2.fromOffset(_MP.CONFIG.UI.LocalSize.X, _MP.CONFIG.UI.LocalSize.Y)
    _MP.localFrame.Position = _MP.CONFIG.UI.LocalPosition
    _MP.localFrame.BackgroundColor3 = _MP.CONFIG.UI.Panel
    _MP.localFrame.BorderSizePixel = 0
    _MP.localFrame.Visible = false
    _MP.localFrame.ZIndex = 900
    _MP.localFrame.Parent = _MP.gui
    _MP.addCorner(_MP.localFrame, _MP.CONFIG.UI.CornerRadius)
    _MP.applySciFiSurface(_MP.localFrame)
    _MP.localTitle = Instance.new("TextLabel")
    _MP.localTitle.Name = "LocalTitle"
    _MP.localTitle.Size = UDim2.new(1, -20, 0, 34)
    _MP.localTitle.Position = UDim2.fromOffset(10, 8)
    _MP.localTitle.BackgroundTransparency = 1
    _MP.localTitle.Text = "LOCAL PLAYER"
    _MP.localTitle.TextColor3 = Color3.fromRGB(217, 95, 2)
    _MP.localTitle.TextSize = 18
    _MP.localTitle.Font = Enum.Font.GothamBold
    _MP.localTitle.TextXAlignment = Enum.TextXAlignment.Left
    _MP.localTitle.ZIndex = 901
    _MP.localTitle.Parent = _MP.localFrame
    _MP.localScroll = Instance.new("ScrollingFrame")
    _MP.localScroll.Name = "Scroll"
    _MP.localScroll.Size = UDim2.new(1, -16, 1, -52)
    _MP.localScroll.Position = UDim2.fromOffset(8, 44)
    _MP.localScroll.BackgroundTransparency = 1
    _MP.localScroll.BorderSizePixel = 0
    _MP.localScroll.ScrollBarThickness = 5
    _MP.localScroll.CanvasSize = UDim2.fromOffset(0, 0)
    _MP.localScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
    _MP.localScroll.ZIndex = 901
    _MP.localScroll.Parent = _MP.localFrame
    _MP.localLayout = Instance.new("UIListLayout")
    _MP.localLayout.Padding = UDim.new(0, 8)
    _MP.localLayout.SortOrder = Enum.SortOrder.LayoutOrder
    _MP.localLayout.Parent = _MP.localScroll
    _MP.addPadding(_MP.localScroll, 4, 4, 4, 8)
    _MP.localButtonCount = 0
    _MP.createLocalButton = function(text, keyCode)
        _MP.localButtonCount += 1
        local button = _MP.createButton(_MP.localScroll, text, keyCode)
        button.Size = UDim2.new(1, -8, 0, 40)
        button.LayoutOrder = _MP.localButtonCount
        button.ZIndex = 902
        return button
    end
    _MP.createSectionHeader = function(text)
        _MP.localButtonCount += 1
        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, -8, 0, 22)
        header.BackgroundTransparency = 1
        header.Text = text
        header.TextColor3 = Color3.fromRGB(217, 95, 2)
        header.TextSize = 12
        header.Font = Enum.Font.GothamBold
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.LayoutOrder = _MP.localButtonCount
        header.ZIndex = 902
        header.Parent = _MP.localScroll
        return header
    end
    _MP.createNumberBox = function(placeholder, initialValue)
        _MP.localButtonCount += 1
        local container = Instance.new("Frame")
        container.Name = string.gsub(placeholder, "%s+", "") .. "Control"
        container.Size = UDim2.new(1, -8, 0, 56)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.LayoutOrder = _MP.localButtonCount
        container.ZIndex = 902
        container.Parent = _MP.localScroll
        local fieldLabel = Instance.new("TextLabel")
        fieldLabel.Name = "FieldLabel"
        fieldLabel.Size = UDim2.new(1, -8, 0, 14)
        fieldLabel.Position = UDim2.fromOffset(2, 0)
        fieldLabel.BackgroundTransparency = 1
        fieldLabel.Text = string.upper(placeholder)
        fieldLabel.TextColor3 = _MP.CONFIG.UI.Orange
        fieldLabel.TextSize = 10
        fieldLabel.Font = Enum.Font.GothamBold
        fieldLabel.TextXAlignment = Enum.TextXAlignment.Left
        fieldLabel.ZIndex = 903
        fieldLabel.Parent = container
        local box = Instance.new("TextBox")
        box.Name = string.gsub(placeholder, "%s+", "") .. "Input"
        box.Size = UDim2.new(1, -8, 0, 36)
        box.Position = UDim2.fromOffset(0, 16)
        box.BackgroundColor3 = _MP.CONFIG.UI.Darker
        box.TextColor3 = _MP.CONFIG.UI.White
        box.PlaceholderText = "Enter number"
        box.PlaceholderColor3 = _MP.CONFIG.UI.Gray
        box.Text = tostring(initialValue)
        box.TextSize = 13
        box.Font = Enum.Font.Gotham
        box.ClearTextOnFocus = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.ZIndex = 903
        box.Parent = container
        _MP.addCorner(box, 7)
        _MP.addStroke(box, Color3.fromRGB(255, 255, 255), 0.58, 1)
        _MP.addPadding(box, 10, 10, 0, 0)
        return box
    end
    _MP.walkSpeedToggle = _MP.createLocalButton("WalkSpeed: OFF", nil)
    _MP.walkSpeedInput = _MP.createNumberBox("WalkSpeed", _MP.state.WalkSpeed)
    _MP.jumpPowerToggle = _MP.createLocalButton("JumpPower: OFF", nil)
    _MP.jumpPowerInput = _MP.createNumberBox("JumpPower", _MP.state.JumpPower)
    _MP.separatorSlot = Instance.new("Frame")
    _MP.separatorSlot.Name = "Separator"
    _MP.separatorSlot.Size = UDim2.new(1, -8, 0, 14)
    _MP.separatorSlot.BackgroundTransparency = 1
    _MP.separatorSlot.LayoutOrder = _MP.localButtonCount + 1
    _MP.separatorSlot.ZIndex = 902
    _MP.separatorSlot.Parent = _MP.localScroll
    _MP.separator = Instance.new("Frame")
    _MP.separator.Size = UDim2.new(1, 0, 0, 1)
    _MP.separator.AnchorPoint = Vector2.new(0, 0.5)
    _MP.separator.Position = UDim2.fromScale(0, 0.5)
    _MP.separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    _MP.separator.BackgroundTransparency = 0.68
    _MP.separator.BorderSizePixel = 0
    _MP.separator.ZIndex = 903
    _MP.separator.Parent = _MP.separatorSlot
    _MP.localButtonCount += 1
    _MP.flySpeedInput = _MP.createNumberBox("FlySpeed", _MP.state.FlySpeed)
    _MP.antiAFKButton = _MP.createLocalButton("Anti-AFK: OFF", _MP.CONFIG.FeatureKeys.AntiAFK)
    _MP.clickTPButton = _MP.createLocalButton("Click TP: OFF", _MP.CONFIG.FeatureKeys.ClickTP)
    _MP.fullBrightButton = _MP.createLocalButton("FullBright: OFF", _MP.CONFIG.FeatureKeys.FullBright)
    _MP.performanceHeader = Instance.new("TextLabel")
    _MP.performanceHeader.Name = "PerformanceHeader"
    _MP.performanceHeader.Size = UDim2.new(1, -8, 0, 22)
    _MP.performanceHeader.BackgroundTransparency = 1
    _MP.performanceHeader.Text = "PERFORMANCE"
    _MP.performanceHeader.TextColor3 = _MP.CONFIG.UI.White
    _MP.performanceHeader.TextSize = 12
    _MP.performanceHeader.Font = Enum.Font.GothamBold
    _MP.performanceHeader.TextXAlignment = Enum.TextXAlignment.Left
    _MP.localButtonCount += 1
    _MP.performanceHeader.LayoutOrder = _MP.localButtonCount
    _MP.performanceHeader.ZIndex = 902
    _MP.performanceHeader.Parent = _MP.localScroll
    _MP.performanceFrame = Instance.new("Frame")
    _MP.performanceFrame.Name = "Performance"
    _MP.performanceFrame.Size = UDim2.new(1, -8, 0, 42)
    _MP.performanceFrame.BackgroundColor3 = _MP.CONFIG.UI.Darker
    _MP.performanceFrame.BorderSizePixel = 0
    _MP.localButtonCount += 1
    _MP.performanceFrame.LayoutOrder = _MP.localButtonCount
    _MP.performanceFrame.ZIndex = 902
    _MP.performanceFrame.Parent = _MP.localScroll
    _MP.addCorner(_MP.performanceFrame, 7)
    _MP.addStroke(_MP.performanceFrame, Color3.fromRGB(255, 255, 255), 0.68, 1)
    _MP.fpsLabel = Instance.new("TextLabel")
    _MP.fpsLabel.Name = "FPS"
    _MP.fpsLabel.Size = UDim2.new(0.5, -4, 1, 0)
    _MP.fpsLabel.Position = UDim2.fromOffset(8, 0)
    _MP.fpsLabel.BackgroundTransparency = 1
    _MP.fpsLabel.Text = "FPS: --"
    _MP.fpsLabel.TextColor3 = _MP.CONFIG.UI.Green
    _MP.fpsLabel.TextSize = 12
    _MP.fpsLabel.Font = Enum.Font.GothamBold
    _MP.fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
    _MP.fpsLabel.ZIndex = 903
    _MP.fpsLabel.Parent = _MP.performanceFrame
    _MP.pingLabel = Instance.new("TextLabel")
    _MP.pingLabel.Name = "Ping"
    _MP.pingLabel.Size = UDim2.new(0.5, -8, 1, 0)
    _MP.pingLabel.Position = UDim2.new(0.5, 0, 0, 0)
    _MP.pingLabel.BackgroundTransparency = 1
    _MP.pingLabel.Text = "PING: --"
    _MP.pingLabel.TextColor3 = _MP.CONFIG.UI.Yellow
    _MP.pingLabel.TextSize = 12
    _MP.pingLabel.Font = Enum.Font.GothamBold
    _MP.pingLabel.TextXAlignment = Enum.TextXAlignment.Right
    _MP.pingLabel.ZIndex = 903
    _MP.pingLabel.Parent = _MP.performanceFrame
    _MP.PANEL_EMOTES = {
        {Key = "Panel_TakeTheL", Label = "Elka / Take The L", Id = 105367539610328},
        {Key = "Panel_ChillFloat", Label = "Siedzenie w powietrzu", Id = 134795656394655},
        {Key = "Panel_MM2FakeDead", Label = "MM2 Fake Dead", Id = 83548980186247},
    }
    _MP.activeEmoteTrack = nil
    _MP.activeEmoteAnimation = nil
    _MP.registerPanelEmotes = nil
    _MP.playPanelEmote = nil
    _MP.emoteHeader = _MP.createSectionHeader("ANIMATIONS / EMOTES")
    _MP.emoteHeader.LayoutOrder = _MP.localButtonCount
    for _, emote in ipairs(_MP.PANEL_EMOTES) do
        local selectedEmote = emote
        local button = _MP.createLocalButton(selectedEmote.Label, nil)
        _MP.addConnection(button.MouseButton1Click:Connect(function()
            _MP.safeCall("emote button " .. selectedEmote.Label, _MP.playPanelEmote, selectedEmote)
        end))
    end
    _MP.updateLocalCanvas = function()
        local contentHeight = _MP.localLayout.AbsoluteContentSize.Y + 16
        _MP.localScroll.CanvasSize = UDim2.fromOffset(0, contentHeight)
    end
    _MP.addConnection(_MP.localLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(_MP.updateLocalCanvas))
    _MP.updateLocalCanvas()
    _MP.TELEPORT_COOLDOWN = 0.1
    _MP.lastTeleportAt = -math.huge
    _MP.consumeTeleportCooldown = function()
        local now = os.clock()
        if now - _MP.lastTeleportAt < _MP.TELEPORT_COOLDOWN then
            return false
        end
        _MP.lastTeleportAt = now
        return true
    end
    _MP.playerTPFrame = Instance.new("Frame")
    _MP.playerTPFrame.Name = "PlayerTPPanel"
    _MP.playerTPFrame.Size = UDim2.fromOffset(_MP.CONFIG.UI.PlayerTPSize.X, _MP.CONFIG.UI.PlayerTPSize.Y)
    _MP.playerTPFrame.Position = _MP.CONFIG.UI.PlayerTPPosition
    _MP.playerTPFrame.BackgroundColor3 = _MP.CONFIG.UI.Panel
    _MP.playerTPFrame.BorderSizePixel = 0
    _MP.playerTPFrame.Visible = false
    _MP.playerTPFrame.ZIndex = 850
    _MP.playerTPFrame.Parent = _MP.gui
    _MP.addCorner(_MP.playerTPFrame, _MP.CONFIG.UI.CornerRadius)
    _MP.applySciFiSurface(_MP.playerTPFrame)
    _MP.playerTPTitle = Instance.new("TextLabel")
    _MP.playerTPTitle.Name = "Title"
    _MP.playerTPTitle.Size = UDim2.new(1, -20, 0, 34)
    _MP.playerTPTitle.Position = UDim2.fromOffset(10, 8)
    _MP.playerTPTitle.BackgroundTransparency = 1
    _MP.playerTPTitle.Text = "PLAYER TP"
    _MP.playerTPTitle.TextColor3 = Color3.fromRGB(217, 95, 2)
    _MP.playerTPTitle.TextSize = 18
    _MP.playerTPTitle.Font = Enum.Font.GothamBold
    _MP.playerTPTitle.TextXAlignment = Enum.TextXAlignment.Left
    _MP.playerTPTitle.ZIndex = 851
    _MP.playerTPTitle.Parent = _MP.playerTPFrame
    _MP.playerTPScroll = Instance.new("ScrollingFrame")
    _MP.playerTPScroll.Name = "Scroll"
    _MP.playerTPScroll.Size = UDim2.new(1, -16, 1, -50)
    _MP.playerTPScroll.Position = UDim2.fromOffset(8, 44)
    _MP.playerTPScroll.BackgroundTransparency = 1
    _MP.playerTPScroll.BorderSizePixel = 0
    _MP.playerTPScroll.ScrollBarThickness = 5
    _MP.playerTPScroll.CanvasSize = UDim2.fromOffset(0, 0)
    _MP.playerTPScroll.ZIndex = 851
    _MP.playerTPScroll.Parent = _MP.playerTPFrame
    _MP.playerTPLayout = Instance.new("UIListLayout")
    _MP.playerTPLayout.Padding = UDim.new(0, 6)
    _MP.playerTPLayout.SortOrder = Enum.SortOrder.LayoutOrder
    _MP.playerTPLayout.Parent = _MP.playerTPScroll
    _MP.addPadding(_MP.playerTPScroll, 4, 4, 4, 8)
    _MP.aimLabFrame = Instance.new("Frame")
    _MP.aimLabFrame.Name = "AimLabPanel"
    _MP.aimLabFrame.Size = UDim2.fromOffset(292, 455)
    _MP.aimLabFrame.Position = UDim2.fromOffset(610, 120)
    _MP.aimLabFrame.BackgroundColor3 = _MP.CONFIG.UI.Panel
    _MP.aimLabFrame.BorderSizePixel = 0
    _MP.aimLabFrame.Visible = false
    _MP.aimLabFrame.ZIndex = 870
    _MP.aimLabFrame.Parent = _MP.gui
    _MP.addCorner(_MP.aimLabFrame, _MP.CONFIG.UI.CornerRadius)
    _MP.applySciFiSurface(_MP.aimLabFrame)

    _MP.aimLabTitle = Instance.new("TextLabel")
    _MP.aimLabTitle.Name = "Title"
    _MP.aimLabTitle.Size = UDim2.new(1, -54, 0, 34)
    _MP.aimLabTitle.Position = UDim2.fromOffset(12, 8)
    _MP.aimLabTitle.BackgroundTransparency = 1
    _MP.aimLabTitle.Text = "AIM ASSIST // TARGETING"
    _MP.aimLabTitle.TextColor3 = _MP.CONFIG.UI.Orange
    _MP.aimLabTitle.TextSize = 18
    _MP.aimLabTitle.Font = Enum.Font.GothamBold
    _MP.aimLabTitle.TextXAlignment = Enum.TextXAlignment.Left
    _MP.aimLabTitle.ZIndex = 1001
    _MP.aimLabTitle.Parent = _MP.aimLabFrame

    _MP.aimLabCloseButton = Instance.new("TextButton")
    _MP.aimLabCloseButton.Name = "Close"
    _MP.aimLabCloseButton.Size = UDim2.fromOffset(30, 30)
    _MP.aimLabCloseButton.Position = UDim2.new(1, -40, 0, 8)
    _MP.aimLabCloseButton.BackgroundColor3 = _MP.CONFIG.UI.Button
    _MP.aimLabCloseButton.BorderSizePixel = 0
    _MP.aimLabCloseButton.Text = "X"
    _MP.aimLabCloseButton.TextColor3 = _MP.CONFIG.UI.White
    _MP.aimLabCloseButton.TextSize = 14
    _MP.aimLabCloseButton.Font = Enum.Font.GothamBold
    _MP.aimLabCloseButton.ZIndex = 1002
    _MP.aimLabCloseButton.Parent = _MP.aimLabFrame
    _MP.addCorner(_MP.aimLabCloseButton, 7)
    _MP.addStroke(_MP.aimLabCloseButton, Color3.new(1, 1, 1), 0.55, 1)

    _MP.aimLabStatus = Instance.new("TextLabel")
    _MP.aimLabStatus.Name = "ModeStatus"
    _MP.aimLabStatus.Size = UDim2.new(1, -24, 0, 26)
    _MP.aimLabStatus.Position = UDim2.fromOffset(12, 48)
    _MP.aimLabStatus.BackgroundColor3 = _MP.CONFIG.UI.Darker
    _MP.aimLabStatus.BorderSizePixel = 0
    _MP.aimLabStatus.Text = "AIM ASSIST • READY"
    _MP.aimLabStatus.TextColor3 = _MP.CONFIG.UI.Green
    _MP.aimLabStatus.TextSize = 11
    _MP.aimLabStatus.Font = Enum.Font.GothamBold
    _MP.aimLabStatus.ZIndex = 1001
    _MP.aimLabStatus.Parent = _MP.aimLabFrame
    _MP.addCorner(_MP.aimLabStatus, 6)
    _MP.addStroke(_MP.aimLabStatus, Color3.new(1, 1, 1), 0.8, 1)

    _MP.aimLabTarget = Instance.new("TextLabel")
    _MP.aimLabTarget.Name = "TargetInfo"
    _MP.aimLabTarget.Size = UDim2.new(1, -24, 0, 38)
    _MP.aimLabTarget.Position = UDim2.fromOffset(12, 82)
    _MP.aimLabTarget.BackgroundColor3 = _MP.CONFIG.UI.Darker
    _MP.aimLabTarget.BorderSizePixel = 0
    _MP.aimLabTarget.Text = "TARGET: NONE"
    _MP.aimLabTarget.TextColor3 = _MP.CONFIG.UI.Gray
    _MP.aimLabTarget.TextSize = 12
    _MP.aimLabTarget.Font = Enum.Font.GothamBold
    _MP.aimLabTarget.TextXAlignment = Enum.TextXAlignment.Left
    _MP.aimLabTarget.ZIndex = 1001
    _MP.aimLabTarget.Parent = _MP.aimLabFrame
    _MP.addCorner(_MP.aimLabTarget, 6)
    _MP.addPadding(_MP.aimLabTarget, 10, 8, 0, 0)
    _MP.addStroke(_MP.aimLabTarget, Color3.new(1, 1, 1), 0.82, 1)

    _MP.aimLabMasterButton, _MP.aimLabMasterText = _MP.createButton(_MP.aimLabFrame, "AIM ASSIST: OFF", nil)
    _MP.aimLabMasterButton.Name = "AimAssistToggle"
    _MP.aimLabMasterButton.Position = UDim2.fromOffset(12, 130)

    _MP.aimLabFOVButton, _MP.aimLabFOVText = _MP.createButton(_MP.aimLabFrame, "FOV FILTER: ON", nil)
    _MP.aimLabFOVButton.Name = "FOVFilterToggle"
    _MP.aimLabFOVButton.Position = UDim2.fromOffset(12, 174)

    _MP.aimLabPriorityButton, _MP.aimLabPriorityText = _MP.createButton(_MP.aimLabFrame, "PRIORITY: SCREEN CENTER", nil)
    _MP.aimLabPriorityButton.Name = "TargetPriorityToggle"
    _MP.aimLabPriorityButton.Position = UDim2.fromOffset(12, 218)

    _MP.aimLabLineOfSightButton, _MP.aimLabLineOfSightText = _MP.createButton(_MP.aimLabFrame, "LINE OF SIGHT: ON", nil)
    _MP.aimLabLineOfSightButton.Name = "LineOfSightToggle"
    _MP.aimLabLineOfSightButton.Position = UDim2.fromOffset(12, 262)

    _MP.createAimLabValueLabel = function(name, text, position)
        local label = Instance.new("TextLabel")
        label.Name = name
        label.Size = UDim2.fromOffset(142, 24)
        label.Position = position
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = _MP.CONFIG.UI.White
        label.TextSize = 11
        label.Font = Enum.Font.GothamBold
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.ZIndex = 1002
        label.Parent = _MP.aimLabFrame
        return label
    end

    _MP.createAimLabStepButton = function(name, text, position)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Size = UDim2.fromOffset(38, 30)
        button.Position = position
        button.BackgroundColor3 = _MP.CONFIG.UI.Button
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = text
        button.TextColor3 = _MP.CONFIG.UI.White
        button.TextSize = 18
        button.Font = Enum.Font.GothamBold
        button.ZIndex = 1002
        button.Parent = _MP.aimLabFrame
        _MP.addCorner(button, 6)
        _MP.addStroke(button, Color3.new(1, 1, 1), 0.55, 1)
        _MP.addConnection(button.MouseEnter:Connect(function()
            _MP.TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundColor3 = _MP.CONFIG.UI.ButtonHover
            }):Play()
        end))
        _MP.addConnection(button.MouseLeave:Connect(function()
            _MP.TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundColor3 = _MP.CONFIG.UI.Button
            }):Play()
        end))
        return button
    end

    _MP.aimLabSmoothnessLabel = _MP.createAimLabValueLabel(
        "SmoothnessValue",
        "SMOOTHNESS: 100%",
        UDim2.fromOffset(75, 310)
    )
    _MP.aimLabSmoothnessDown = _MP.createAimLabStepButton(
        "SmoothnessDown",
        "−",
        UDim2.fromOffset(28, 307)
    )
    _MP.aimLabSmoothnessUp = _MP.createAimLabStepButton(
        "SmoothnessUp",
        "+",
        UDim2.fromOffset(226, 307)
    )

    _MP.aimLabFOVLabel = _MP.createAimLabValueLabel(
        "FOVRadiusValue",
        "FOV RADIUS: 190 PX",
        UDim2.fromOffset(75, 354)
    )
    _MP.aimLabFOVDown = _MP.createAimLabStepButton(
        "FOVRadiusDown",
        "−",
        UDim2.fromOffset(28, 351)
    )
    _MP.aimLabFOVUp = _MP.createAimLabStepButton(
        "FOVRadiusUp",
        "+",
        UDim2.fromOffset(226, 351)
    )

    _MP.aimLabRingButton, _MP.aimLabRingText = _MP.createButton(_MP.aimLabFrame, "FOV RING: ON", nil)
    _MP.aimLabRingButton.Name = "FOVRingToggle"
    _MP.aimLabRingButton.Position = UDim2.fromOffset(12, 394)

    _MP.aimLabHint = Instance.new("TextLabel")
    _MP.aimLabHint.Name = "Hint"
    _MP.aimLabHint.Size = UDim2.new(1, -24, 0, 14)
    _MP.aimLabHint.Position = UDim2.fromOffset(12, 438)
    _MP.aimLabHint.BackgroundTransparency = 1
    _MP.aimLabHint.Text = "X  Toggle  •  C  Next target  •  RightAlt  Settings"
    _MP.aimLabHint.TextColor3 = _MP.CONFIG.UI.Gray
    _MP.aimLabHint.TextSize = 9
    _MP.aimLabHint.Font = Enum.Font.Gotham
    _MP.aimLabHint.TextWrapped = true
    _MP.aimLabHint.ZIndex = 1001
    _MP.aimLabHint.Parent = _MP.aimLabFrame

    _MP.aimLabFOVCircle = Instance.new("Frame")
    _MP.aimLabFOVCircle.Name = "AimLabFOVCircle"
    _MP.aimLabFOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    _MP.aimLabFOVCircle.Size = UDim2.fromOffset(
        _MP.CONFIG.Aimbot.FOVRadius * 2,
        _MP.CONFIG.Aimbot.FOVRadius * 2
    )
    _MP.aimLabFOVCircle.BackgroundTransparency = 1
    _MP.aimLabFOVCircle.BorderSizePixel = 0
    _MP.aimLabFOVCircle.Visible = false
    _MP.aimLabFOVCircle.ZIndex = 950
    _MP.aimLabFOVCircle.Parent = _MP.gui
    _MP.addCorner(_MP.aimLabFOVCircle, 999)
    _MP.aimLabFOVStroke = _MP.addStroke(
        _MP.aimLabFOVCircle,
        _MP.CONFIG.UI.Orange,
        0.12,
        1.5
    )

    _MP.PANEL_OPEN_INFO = TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    _MP.PANEL_CLOSE_INFO = TweenInfo.new(0.40, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    _MP.panelAppearance = {}
    _MP.panelTweens = {}
    _MP.panelTargetVisibility = {}
    _MP.panelGeneration = {}
    _MP.capturePanelAppearance = function(panel)
        _MP.panelAppearance[panel] = _MP.panelAppearance[panel] or {Size = panel.Size, Properties = {}}
        local cache = _MP.panelAppearance[panel].Properties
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
    _MP.cancelPanelTweens = function(panel)
        local active = _MP.panelTweens[panel]
        if active then
            for _, tween in ipairs(active) do
                pcall(function()
                    tween:Cancel()
                end)
            end
        end
        _MP.panelTweens[panel] = {}
    end
    _MP.setPanelTransparency = function(panel, transparency)
        _MP.capturePanelAppearance(panel)
        for instance, originals in pairs(_MP.panelAppearance[panel].Properties) do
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
    _MP.animatePanel = function(panel, shouldShow)
        if not panel or not panel.Parent then
            return
        end
        _MP.capturePanelAppearance(panel)
        _MP.panelTargetVisibility[panel] = shouldShow
        _MP.panelGeneration[panel] = (_MP.panelGeneration[panel] or 0) + 1
        local generation = _MP.panelGeneration[panel]
        _MP.cancelPanelTweens(panel)
        local info = _MP.panelAppearance[panel]
        local sizeTweenInfo = shouldShow and _MP.PANEL_OPEN_INFO or _MP.PANEL_CLOSE_INFO
        if shouldShow then
            if not panel.Visible then
                panel.Size = UDim2.fromOffset(0, 0)
                panel.Visible = true
                _MP.setPanelTransparency(panel, 1)
            end
        end
        local tweens = _MP.panelTweens[panel]
        local panelGoal = {Size = shouldShow and info.Size or UDim2.fromOffset(0, 0)}
        local sizeTween = _MP.TweenService:Create(panel, sizeTweenInfo, panelGoal)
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
                    local tween = _MP.TweenService:Create(instance, sizeTweenInfo, goal)
                    table.insert(tweens, tween)
                    tween:Play()
                end
            end
        end
        sizeTween:Play()
        task.spawn(function()
            sizeTween.Completed:Wait()
            if _MP.panelGeneration[panel] ~= generation then
                return
            end
            if not shouldShow then
                panel.Visible = false
            end
        end)
    end
    _MP.togglePanel = function(panel)
        local showing = _MP.panelTargetVisibility[panel]
        if showing == nil then
            showing = panel.Visible
        end
        _MP.animatePanel(panel, not showing)
    end
    _MP.guiVisible = true
    _MP.localWasVisibleBeforeGuiHide = false
    _MP.playerTPWasVisibleBeforeGuiHide = false
    _MP.aimLabWasVisibleBeforeGuiHide = false
    _MP.toggleGuiVisibility = function()
        if _MP.guiVisible then
            _MP.guiVisible = false
            _MP.localWasVisibleBeforeGuiHide = _MP.panelTargetVisibility[_MP.localFrame] == true or _MP.localFrame.Visible
            _MP.playerTPWasVisibleBeforeGuiHide = _MP.panelTargetVisibility[_MP.playerTPFrame] == true or _MP.playerTPFrame.Visible
            _MP.aimLabWasVisibleBeforeGuiHide = _MP.panelTargetVisibility[_MP.aimLabFrame] == true or _MP.aimLabFrame.Visible
            _MP.animatePanel(_MP.mainFrame, false)
            if _MP.localWasVisibleBeforeGuiHide then
                _MP.animatePanel(_MP.localFrame, false)
            end
            if _MP.playerTPWasVisibleBeforeGuiHide then
                _MP.animatePanel(_MP.playerTPFrame, false)
            end
            if _MP.aimLabWasVisibleBeforeGuiHide then
                _MP.animatePanel(_MP.aimLabFrame, false)
            end
            task.delay(0.42, function()
                if not _MP.guiVisible and _MP.gui and _MP.gui.Parent then
                    _MP.gui.Enabled = false
                end
            end)
        else
            _MP.guiVisible = true
            _MP.gui.Enabled = true
            _MP.animatePanel(_MP.mainFrame, true)
            if _MP.localWasVisibleBeforeGuiHide then
                _MP.animatePanel(_MP.localFrame, true)
            end
            if _MP.playerTPWasVisibleBeforeGuiHide then
                _MP.animatePanel(_MP.playerTPFrame, true)
            end
            if _MP.aimLabWasVisibleBeforeGuiHide then
                _MP.animatePanel(_MP.aimLabFrame, true)
            end
        end
    end
    _MP.getCharacterParts = function()
        _MP.Character = _MP.LocalPlayer.Character or _MP.LocalPlayer.CharacterAdded:Wait()
        if not _MP.Character then
            return false
        end
        _MP.Humanoid = _MP.Character:FindFirstChildOfClass("Humanoid")
        _MP.HumanoidRootPart = _MP.Character:FindFirstChild("HumanoidRootPart")
        return _MP.Humanoid ~= nil and _MP.HumanoidRootPart ~= nil
    end
    _MP.isCharacterReady = function()
        return _MP.Character
            and _MP.Character.Parent
            and _MP.Humanoid
            and _MP.Humanoid.Parent
            and _MP.HumanoidRootPart
            and _MP.HumanoidRootPart.Parent
    end
    _MP.registerPanelEmotes = function(emote)
        if not _MP.Humanoid or not _MP.Humanoid.Parent then
            return nil
        end

        -- GetAppliedDescription() is the supported Humanoid API. It returns a
        -- description snapshot; changing that snapshot does not register emotes
        -- on the server-owned character from a client LocalScript.
        local description = _MP.safeCall("get applied HumanoidDescription", function()
            return _MP.Humanoid:GetAppliedDescription()
        end)
        if not description then
            warn("[MegaPanel V14] Could not read the applied HumanoidDescription.")
            return nil
        end

        local emoteMap = _MP.safeCall("read HumanoidDescription emotes", function()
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
    _MP.playPanelEmote = function(emote)
        if not _MP.isCharacterReady() then
            warn("[MegaPanel V14] Cannot play emote; character is not ready.")
            return
        end

        local requestHumanoid = _MP.Humanoid

        if _MP.activeEmoteTrack then
            pcall(function()
                _MP.activeEmoteTrack:Stop(0.12)
                _MP.activeEmoteTrack:Destroy()
            end)
            _MP.activeEmoteTrack = nil
        end

        if _MP.activeEmoteAnimation then
            _MP.activeEmoteAnimation:Destroy()
            _MP.activeEmoteAnimation = nil
        end

        local emoteName = _MP.registerPanelEmotes(emote)
        if not emoteName then
            return
        end

        local played = _MP.safeCall("play catalog emote " .. emote.Label, function()
            return requestHumanoid:PlayEmoteAsync(emoteName)
        end)

        if played ~= true then
            warn(("[MegaPanel V14] Roblox could not play '%s' (ID %s). Check the emote asset permissions and whether this experience allows user emotes.")
                :format(emote.Label, tostring(emote.Id)))
        end
    end
    _MP.snapshotGameMovementValues = function()
        if not _MP.isCharacterReady() then
            return
        end
        _MP.gameWalkSpeed = _MP.Humanoid.WalkSpeed
        _MP.gameJumpPower = _MP.Humanoid.JumpPower
        _MP.gameUseJumpPower = _MP.Humanoid.UseJumpPower
    end
    _MP.applyWalkSpeed = function()
        if not _MP.isCharacterReady() then
            return
        end
        if _MP.state.WalkSpeedEnabled then
            _MP.Humanoid.WalkSpeed = _MP.state.WalkSpeed
        else
            _MP.Humanoid.WalkSpeed = _MP.gameWalkSpeed
        end
    end
    _MP.setWalkSpeed = function(value)
        value = tonumber(value)
        if not value then
            _MP.walkSpeedInput.Text = tostring(_MP.state.WalkSpeed)
            return
        end
        value = math.clamp(value, _MP.CONFIG.WalkSpeed.Min, _MP.CONFIG.WalkSpeed.Max)
        _MP.state.WalkSpeed = value
        _MP.walkSpeedInput.Text = tostring(value)
        _MP.state.WalkSpeedEnabled = true
        _MP.setButtonState(_MP.walkSpeedToggle, true, "WalkSpeed: ON")
        _MP.applyWalkSpeed()
    end
    _MP.applyJumpPower = function()
        if not _MP.isCharacterReady() then
            return
        end
        if _MP.state.JumpPowerEnabled then
            _MP.Humanoid.UseJumpPower = true
            _MP.Humanoid.JumpPower = _MP.state.JumpPower
        else
            _MP.Humanoid.UseJumpPower = _MP.gameUseJumpPower
            _MP.Humanoid.JumpPower = _MP.gameJumpPower
        end
    end
    _MP.setJumpPower = function(value)
        value = tonumber(value)
        if not value then
            _MP.jumpPowerInput.Text = tostring(_MP.state.JumpPower)
            return
        end
        value = math.clamp(value, _MP.CONFIG.JumpPower.Min, _MP.CONFIG.JumpPower.Max)
        _MP.state.JumpPower = value
        _MP.jumpPowerInput.Text = tostring(value)
        _MP.state.JumpPowerEnabled = true
        _MP.setButtonState(_MP.jumpPowerToggle, true, "JumpPower: ON")
        _MP.applyJumpPower()
    end
    _MP.setFlySpeed = function(value)
        value = tonumber(value)
        if not value then
            _MP.flySpeedInput.Text = tostring(_MP.state.FlySpeed)
            return
        end
        value = math.clamp(value, _MP.CONFIG.Fly.MinSpeed, _MP.CONFIG.Fly.MaxSpeed)
        _MP.state.FlySpeed = value
        _MP.flySpeedInput.Text = tostring(value)
    end
    _MP.addConnection(_MP.walkSpeedInput.FocusLost:Connect(function()
        _MP.safeCall("WalkSpeed input", _MP.setWalkSpeed, _MP.walkSpeedInput.Text)
    end))
    _MP.addConnection(_MP.jumpPowerInput.FocusLost:Connect(function()
        _MP.safeCall("JumpPower input", _MP.setJumpPower, _MP.jumpPowerInput.Text)
    end))
    _MP.addConnection(_MP.flySpeedInput.FocusLost:Connect(function()
        _MP.safeCall("FlySpeed input", _MP.setFlySpeed, _MP.flySpeedInput.Text)
    end))
    _MP.addConnection(_MP.walkSpeedToggle.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle WalkSpeed", function()
            _MP.state.WalkSpeedEnabled = not _MP.state.WalkSpeedEnabled
            _MP.setButtonState(_MP.walkSpeedToggle, _MP.state.WalkSpeedEnabled, "WalkSpeed: " .. (_MP.state.WalkSpeedEnabled and "ON" or "OFF"))
            _MP.applyWalkSpeed()
        end)
    end))
    _MP.addConnection(_MP.jumpPowerToggle.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle JumpPower", function()
            _MP.state.JumpPowerEnabled = not _MP.state.JumpPowerEnabled
            _MP.setButtonState(_MP.jumpPowerToggle, _MP.state.JumpPowerEnabled, "JumpPower: " .. (_MP.state.JumpPowerEnabled and "ON" or "OFF"))
            _MP.applyJumpPower()
        end)
    end))
    _MP.setInfiniteJump = function(enabled)
        _MP.state.InfiniteJump = enabled
        _MP.setButtonState(_MP.infiniteJumpButton, enabled, "Inf. Jump: " .. (enabled and "ON" or "OFF"))
    end
    _MP.addConnection(_MP.UserInputService.JumpRequest:Connect(function()
        if not _MP.state.InfiniteJump or not _MP.isCharacterReady() then
            return
        end
        _MP.safeCall("Infinite Jump", function()
            _MP.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end))
    _MP.addConnection(_MP.infiniteJumpButton.MouseButton1Click:Connect(function()
        _MP.setInfiniteJump(not _MP.state.InfiniteJump)
    end))
    _MP.lastBhopTime = 0
    _MP.setBhop = function(enabled)
        _MP.state.Bhop = enabled
        _MP.setButtonState(_MP.bhopButton, enabled, "Bhop: " .. (enabled and "ON" or "OFF"))
    end
    _MP.addConnection(_MP.bhopButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle Bhop", function()
            _MP.setBhop(not _MP.state.Bhop)
        end)
    end))
    _MP.noclipOriginal = {}
    _MP.applyNoclipToCharacter = function()
        if not _MP.isCharacterReady() then
            return
        end
        for _, instance in ipairs(_MP.Character:GetDescendants()) do
            if instance:IsA("BasePart") then
                if _MP.noclipOriginal[instance] == nil then
                    _MP.noclipOriginal[instance] = instance.CanCollide
                end
                instance.CanCollide = false
            end
        end
    end
    _MP.stopNoclip = function()
        for instance, originalValue in pairs(_MP.noclipOriginal) do
            if instance and instance.Parent then
                instance.CanCollide = originalValue
            end
        end
        table.clear(_MP.noclipOriginal)
    end
    _MP.setNoclip = function(enabled)
        _MP.state.Noclip = enabled
        if enabled then
            _MP.applyNoclipToCharacter()
        else
            _MP.stopNoclip()
        end
        _MP.setButtonState(_MP.noclipButton, enabled, "Noclip: " .. (enabled and "ON" or "OFF"))
    end
    _MP.addConnection(_MP.noclipButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle Noclip", function()
            _MP.setNoclip(not _MP.state.Noclip)
        end)
    end))
    _MP.flyAttachment = nil
    _MP.flyVelocity = nil
    _MP.flyOrientation = nil
    _MP.flyOldAutoRotate = nil
    _MP.flyOldPlatformStand = nil
    _MP.flyControllerRoot = nil
    _MP.flyVehicleMode = false
    _MP.getVehicleControllerRoot = function()
        if not _MP.Humanoid or not _MP.Humanoid.Parent then
            return nil
        end
        local seatPart = _MP.Humanoid.SeatPart
        if not seatPart or not seatPart:IsA("BasePart") then
            return nil
        end
        local root = seatPart.AssemblyRootPart
        if not root or not root.Parent then
            return nil
        end
        if root == _MP.HumanoidRootPart then
            return nil
        end
        if root.Anchored then
            return nil
        end
        return root
    end
    _MP.destroyFlyControllers = function()
        if _MP.flyVelocity then
            _MP.safeCall("destroy fly velocity", function()
                _MP.flyVelocity:Destroy()
            end)
            _MP.flyVelocity = nil
        end
        if _MP.flyOrientation then
            _MP.safeCall("destroy fly orientation", function()
                _MP.flyOrientation:Destroy()
            end)
            _MP.flyOrientation = nil
        end
        if _MP.flyAttachment then
            _MP.safeCall("destroy fly attachment", function()
                _MP.flyAttachment:Destroy()
            end)
            _MP.flyAttachment = nil
        end
        _MP.flyControllerRoot = nil
        _MP.flyVehicleMode = false
    end
    _MP.createFlyControllers = function(root, vehicleMode)
        if not root or not root.Parent then
            return false
        end
        if root.Anchored then
            return false
        end
        _MP.destroyFlyControllers()
        _MP.flyControllerRoot = root
        _MP.flyVehicleMode = vehicleMode
        _MP.flyAttachment = Instance.new("Attachment")
        _MP.flyAttachment.Name = "MegaPanelV13_FlyAttachment"
        _MP.flyAttachment.Parent = root
        _MP.flyVelocity = Instance.new("LinearVelocity")
        _MP.flyVelocity.Name = "MegaPanelV13_LinearVelocity"
        _MP.flyVelocity.Attachment0 = _MP.flyAttachment
        _MP.flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
        _MP.flyVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        _MP.flyVelocity.ForceLimitsEnabled = false
        _MP.flyVelocity.VectorVelocity = Vector3.zero
        _MP.flyVelocity.Parent = root
        _MP.flyOrientation = Instance.new("AlignOrientation")
        _MP.flyOrientation.Name = "MegaPanelV13_AlignOrientation"
        _MP.flyOrientation.Attachment0 = _MP.flyAttachment
        _MP.flyOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        _MP.flyOrientation.RigidityEnabled = true
        _MP.flyOrientation.Responsiveness = 200
        _MP.flyOrientation.MaxTorque = math.huge
        _MP.flyOrientation.Parent = root
        return true
    end
    _MP.stopFlying = function()
        _MP.state.Flying = false
        _MP.destroyFlyControllers()
        if _MP.Humanoid and _MP.Humanoid.Parent then
            if _MP.flyOldAutoRotate ~= nil then
                _MP.Humanoid.AutoRotate = _MP.flyOldAutoRotate
            else
                _MP.Humanoid.AutoRotate = true
            end
            if _MP.flyOldPlatformStand ~= nil then
                _MP.Humanoid.PlatformStand = _MP.flyOldPlatformStand
            else
                _MP.Humanoid.PlatformStand = false
            end
            _MP.applyWalkSpeed()
        end
        _MP.flyOldAutoRotate = nil
        _MP.flyOldPlatformStand = nil
        _MP.setButtonState(_MP.flyButton, false, "Flying: OFF")
    end
    _MP.startFlying = function()
        if not _MP.isCharacterReady() then
            return
        end
        if _MP.state.Flying then
            local vehicleRoot = _MP.getVehicleControllerRoot()
            if _MP.flyVehicleMode and vehicleRoot and vehicleRoot ~= _MP.flyControllerRoot then
                if not _MP.createFlyControllers(vehicleRoot, true) then
                    _MP.stopFlying()
                end
            elseif not _MP.flyVehicleMode and not vehicleRoot and _MP.flyControllerRoot ~= _MP.HumanoidRootPart then
                if not _MP.createFlyControllers(_MP.HumanoidRootPart, false) then
                    _MP.stopFlying()
                end
            end
            return
        end
        _MP.state.Flying = true
        _MP.flyOldAutoRotate = _MP.Humanoid.AutoRotate
        _MP.flyOldPlatformStand = _MP.Humanoid.PlatformStand
        local vehicleRoot = _MP.getVehicleControllerRoot()
        if vehicleRoot then
            _MP.Humanoid.AutoRotate = false
            if not _MP.createFlyControllers(vehicleRoot, true) then
                _MP.state.Flying = false
                _MP.Humanoid.AutoRotate = _MP.flyOldAutoRotate
                _MP.flyOldAutoRotate = nil
                _MP.flyOldPlatformStand = nil
                return
            end
        else
            _MP.Humanoid.AutoRotate = false
            _MP.Humanoid.PlatformStand = true
            if not _MP.createFlyControllers(_MP.HumanoidRootPart, false) then
                _MP.state.Flying = false
                _MP.Humanoid.AutoRotate = _MP.flyOldAutoRotate
                _MP.Humanoid.PlatformStand = _MP.flyOldPlatformStand
                _MP.flyOldAutoRotate = nil
                _MP.flyOldPlatformStand = nil
                return
            end
        end
        _MP.setButtonState(_MP.flyButton, true, "Flying: ON")
    end
    _MP.updateFlyControllerMode = function()
        if not _MP.state.Flying or not _MP.isCharacterReady() then
            return
        end
        local vehicleRoot = _MP.getVehicleControllerRoot()
        if vehicleRoot then
            if not _MP.flyVehicleMode or _MP.flyControllerRoot ~= vehicleRoot then
                if _MP.Humanoid then
                    _MP.Humanoid.PlatformStand = false
                    _MP.Humanoid.AutoRotate = false
                end
                if not _MP.createFlyControllers(vehicleRoot, true) then
                    _MP.stopFlying()
                end
            end
        else
            if _MP.flyVehicleMode then
                _MP.destroyFlyControllers()
                if _MP.Humanoid then
                    _MP.Humanoid.AutoRotate = false
                    _MP.Humanoid.PlatformStand = true
                end
                if not _MP.createFlyControllers(_MP.HumanoidRootPart, false) then
                    _MP.stopFlying()
                end
            end
        end
    end
    _MP.updateFly = function()
        if not _MP.state.Flying then
            return
        end
        if not _MP.isCharacterReady() then
            return
        end
        if _MP.UserInputService:GetFocusedTextBox() then
            if _MP.flyVelocity then
                _MP.flyVelocity.VectorVelocity = Vector3.zero
            end
            return
        end
        _MP.updateFlyControllerMode()
        if not _MP.flyVelocity or not _MP.flyOrientation or not _MP.flyControllerRoot then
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
        if _MP.UserInputService:IsKeyDown(Enum.KeyCode.W) then
            movement += forward
        end
        if _MP.UserInputService:IsKeyDown(Enum.KeyCode.S) then
            movement -= forward
        end
        if _MP.UserInputService:IsKeyDown(Enum.KeyCode.D) then
            movement += right
        end
        if _MP.UserInputService:IsKeyDown(Enum.KeyCode.A) then
            movement -= right
        end
        if _MP.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            movement += up
        end
        if _MP.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            movement -= up
        end
        if movement.Magnitude > 0 then
            movement = movement.Unit * _MP.state.FlySpeed
        end
        _MP.safeCall("update fly velocity", function()
            if _MP.flyVelocity and _MP.flyVelocity.Parent then
                _MP.flyVelocity.VectorVelocity = movement
            end
        end)
        local look = camera.CFrame.LookVector
        if look.Magnitude > 0 then
            _MP.safeCall("update fly orientation", function()
                if _MP.flyOrientation and _MP.flyOrientation.Parent then
                    _MP.flyOrientation.CFrame = CFrame.lookAt(Vector3.zero, look)
                end
            end)
        end
    end
    _MP.addConnection(_MP.flyButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle Fly", function()
            if _MP.state.Flying then
                _MP.stopFlying()
            else
                _MP.startFlying()
            end
        end)
    end))
    _MP.originalLighting = nil
    _MP.lastFullBrightUpdate = 0
    _MP.startFullBright = function()
        if _MP.originalLighting then
            return
        end
        _MP.originalLighting = {
            Brightness = _MP.Lighting.Brightness,
            ClockTime = _MP.Lighting.ClockTime,
            FogEnd = _MP.Lighting.FogEnd,
            Ambient = _MP.Lighting.Ambient,
            OutdoorAmbient = _MP.Lighting.OutdoorAmbient,
        }
        _MP.setButtonState(_MP.fullBrightButton, true, "FullBright: ON")
    end
    _MP.stopFullBright = function()
        if not _MP.originalLighting then
            return
        end
        _MP.safeCall("restore lighting", function()
            _MP.Lighting.Brightness = _MP.originalLighting.Brightness
            _MP.Lighting.ClockTime = _MP.originalLighting.ClockTime
            _MP.Lighting.FogEnd = _MP.originalLighting.FogEnd
            _MP.Lighting.Ambient = _MP.originalLighting.Ambient
            _MP.Lighting.OutdoorAmbient = _MP.originalLighting.OutdoorAmbient
        end)
        _MP.originalLighting = nil
        _MP.setButtonState(_MP.fullBrightButton, false, "FullBright: OFF")
    end
    _MP.updateFullBright = function()
        if not _MP.state.FullBright then
            return
        end
        if os.clock() - _MP.lastFullBrightUpdate < _MP.CONFIG.FullBright.RefreshInterval then
            return
        end
        _MP.lastFullBrightUpdate = os.clock()
        _MP.Lighting.Brightness = 2
        _MP.Lighting.ClockTime = 14
        _MP.Lighting.FogEnd = 100000
        _MP.Lighting.Ambient = Color3.new(1, 1, 1)
        _MP.Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end
    _MP.setFullBright = function(enabled)
        _MP.state.FullBright = enabled
        if enabled then
            _MP.startFullBright()
        else
            _MP.stopFullBright()
        end
    end
    _MP.addConnection(_MP.fullBrightButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle FullBright", function()
            _MP.setFullBright(not _MP.state.FullBright)
        end)
    end))
    _MP.highlightFolder = Instance.new("Folder")
    _MP.highlightFolder.Name = "MegaPanelV13_Highlights"
    _MP.highlightFolder.Parent = workspace
    _MP.highlights = {}
    _MP.lastHighlightRefresh = 0
    _MP.lastHighlightInfoRefresh = 0





    _MP.getTargetHumanoid = function(player)
        local character = player.Character
        if not character then
            return nil
        end
        return character:FindFirstChildOfClass("Humanoid")
    end





    -- Roblox Teams plus common game-specific team/faction attributes.
    _MP.TeamAttributeNames = {
        "TeamId",
        "Team",
        "TeamName",
        "FactionId",
        "Faction",
        "FactionName",
    }
    _MP.getPlayerTeamAttribute = function(player, attributeName)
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
    _MP.sameTeamAttributeValue = function(first, second)
        if first == nil or second == nil or typeof(first) ~= typeof(second) then
            return false
        end

        if type(first) == "string" then
            return string.lower(first) == string.lower(second)
        end

        return first == second
    end
    _MP.isTeammate = function(player)
        local localPlayer = _MP.LocalPlayer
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
        for _, attributeName in ipairs(_MP.TeamAttributeNames) do
            local localValue = _MP.getPlayerTeamAttribute(localPlayer, attributeName)
            local targetValue = _MP.getPlayerTeamAttribute(player, attributeName)
            if localValue ~= nil and targetValue ~= nil then
                return _MP.sameTeamAttributeValue(localValue, targetValue)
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
    _MP.isEnemyPlayer = function(player)
        return player ~= nil
            and player ~= _MP.LocalPlayer
            and not _MP.isTeammate(player)
    end
    _MP.getHighlightColor = function(player)
        if _MP.isTeammate(player) then
            return _MP.CONFIG.UI.Green
        end
        return _MP.CONFIG.UI.Red
    end
    _MP.getOrCreateInfoGui = function(player, character)
        local info = _MP.highlights[player]
        if not info then
            info = {}
            _MP.highlights[player] = info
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
            billboard.Size = UDim2.fromOffset(_MP.CONFIG.Highlight.BillboardSize.X, _MP.CONFIG.Highlight.BillboardSize.Y)
            billboard.StudsOffset = _MP.CONFIG.Highlight.StudsOffset
            billboard.MaxDistance = 100000
            billboard.Enabled = _MP.state.Highlight
            billboard.Adornee = head
            billboard.Parent = _MP.PlayerGui
            local label = Instance.new("TextLabel")
            label.Name = "Info"
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundTransparency = 1
            label.TextColor3 = _MP.CONFIG.UI.White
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
        info.billboard.Enabled = _MP.state.Highlight
        return info
    end
    _MP.updatePlayerInfo = function(player)
        if player == _MP.LocalPlayer then
            return
        end
        local info = _MP.highlights[player]
        if not info then
            return
        end
        local character = player.Character
        local humanoid = _MP.getTargetHumanoid(player)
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
            info.label.TextColor3 = _MP.getHighlightColor(player)
        end
        if info.billboard then
            info.billboard.Adornee = head
            info.billboard.Enabled = _MP.state.Highlight
        end
    end
    _MP.createOrUpdateHighlight = function(player)
        if player == _MP.LocalPlayer then
            return
        end
        local character = player.Character
        local humanoid = _MP.getTargetHumanoid(player)
        local head = character and character:FindFirstChild("Head")
        local info = _MP.highlights[player]
        if not info then
            info = {}
            _MP.highlights[player] = info
        end
        if not _MP.state.Highlight then
            return
        end
        if not character or not humanoid or humanoid.Health <= 0 or not head then
            if info.highlight then
                _MP.safeCall("release invalid highlight", function()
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
            highlight.FillTransparency = _MP.CONFIG.Highlight.FillTransparency
            highlight.OutlineTransparency = _MP.CONFIG.Highlight.OutlineTransparency
            highlight.Parent = _MP.highlightFolder
            info.highlight = highlight
        end
        local color = _MP.getHighlightColor(player)
        highlight.Adornee = character
        highlight.FillColor = color
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.Enabled = true
        _MP.getOrCreateInfoGui(player, character)
        _MP.updatePlayerInfo(player)
    end
    _MP.removeHighlight = function(player)
        local info = _MP.highlights[player]
        if not info then
            return
        end
        if info.highlight then
            _MP.safeCall("remove highlight", function()
                info.highlight:Destroy()
            end)
        end
        if info.billboard then
            _MP.safeCall("remove highlight info", function()
                info.billboard:Destroy()
            end)
        end
        _MP.highlights[player] = nil
    end
    _MP.refreshHighlights = function(force)
        if not _MP.state.Highlight then
            return
        end
        local now = os.clock()
        if not force and now - _MP.lastHighlightRefresh < _MP.CONFIG.Highlight.RefreshInterval then
            return
        end
        _MP.lastHighlightRefresh = now
        for _, player in ipairs(_MP.Players:GetPlayers()) do
            if player ~= _MP.LocalPlayer then
                _MP.safeCall("refresh highlight for " .. player.Name, _MP.createOrUpdateHighlight, player)
            end
        end
        for player, info in pairs(_MP.highlights) do
            if not player.Parent then
                _MP.removeHighlight(player)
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
    _MP.updateHighlightInfo = function(force)
        if not _MP.state.Highlight then
            return
        end
        local now = os.clock()
        if not force and now - _MP.lastHighlightInfoRefresh < _MP.CONFIG.Highlight.InfoRefreshInterval then
            return
        end
        _MP.lastHighlightInfoRefresh = now
        for player in pairs(_MP.highlights) do
            _MP.safeCall("update highlight info for " .. player.Name, _MP.updatePlayerInfo, player)
        end
    end
    _MP.setHighlight = function(enabled)
        _MP.state.Highlight = enabled
        if enabled then
            _MP.refreshHighlights(true)
            _MP.updateHighlightInfo(true)
        else
            for _, info in pairs(_MP.highlights) do
                if info.highlight then
                    _MP.safeCall("release highlight slot", function()
                        info.highlight:Destroy()
                    end)
                    info.highlight = nil
                end
                if info.billboard then
                    info.billboard.Enabled = false
                end
            end
        end
        _MP.setButtonState(_MP.highlightButton, enabled, "Highlight: " .. (enabled and "ON" or "OFF"))
    end
    _MP.addConnection(_MP.highlightButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle Highlight", function()
            _MP.setHighlight(not _MP.state.Highlight)
        end)
    end))
    _MP.refreshPlayerTeamHighlights = function(player)
        if _MP.state.Highlight then
            _MP.safeCall("team highlight refresh for " .. player.Name, _MP.refreshHighlights, true)
        end

        if player == _MP.LocalPlayer and _MP.state.Aimbot and _MP.chooseTarget then
            _MP.safeCall("retarget after local team change", _MP.chooseTarget)
        end
    end
    _MP.hookTeamAttributeEvents = function(player, instance)
        if not instance then
            return
        end

        for _, attributeName in ipairs(_MP.TeamAttributeNames) do
            local connection = instance:GetAttributeChangedSignal(attributeName):Connect(function()
                _MP.refreshPlayerTeamHighlights(player)
            end)

            if instance == player then
                _MP.addPlayerConnection(player, connection)
            else
                _MP.addInstanceConnection(instance, connection)
            end
        end
    end
    _MP.hookPlayerHighlightEvents = function(player)
        if player == _MP.LocalPlayer then
            return
        end

        _MP.addPlayerConnection(player, player.CharacterAdded:Connect(function(character)
            _MP.hookTeamAttributeEvents(player, character)
            task.defer(function()
                if _MP.state.Highlight then
                    _MP.safeCall("character highlight rebuild", _MP.refreshHighlights, true)
                end
            end)
        end))
        _MP.addPlayerConnection(player, player.CharacterRemoving:Connect(function(character)
            _MP.disconnectInstanceConnections(character)
        end))

        for _, propertyName in ipairs({"Team", "TeamColor", "Neutral"}) do
            _MP.addPlayerConnection(player, player:GetPropertyChangedSignal(propertyName):Connect(function()
                _MP.refreshPlayerTeamHighlights(player)
            end))
        end

        _MP.hookTeamAttributeEvents(player, player)
        if player.Character then
            _MP.hookTeamAttributeEvents(player, player.Character)
        end
    end
    _MP.addConnection(_MP.Players.PlayerAdded:Connect(function(player)
        _MP.hookPlayerHighlightEvents(player)
        task.defer(_MP.updateLocalCanvas)
    end))
    _MP.addConnection(_MP.Players.PlayerRemoving:Connect(function(player)
        _MP.disconnectPlayerConnections(player)
        _MP.removeHighlight(player)
        task.defer(_MP.updateLocalCanvas)
    end))
    for _, player in ipairs(_MP.Players:GetPlayers()) do
        _MP.hookPlayerHighlightEvents(player)
    end

    -- The local player's own team changes must refresh ally/enemy colors and aim targets too.
    _MP.hookLocalPlayerTeamEvents = function()
        local localPlayer = _MP.LocalPlayer

        for _, propertyName in ipairs({"Team", "TeamColor", "Neutral"}) do
            _MP.addPlayerConnection(localPlayer, localPlayer:GetPropertyChangedSignal(propertyName):Connect(function()
                _MP.refreshPlayerTeamHighlights(localPlayer)
            end))
        end

        _MP.hookTeamAttributeEvents(localPlayer, localPlayer)
        if localPlayer.Character then
            _MP.hookTeamAttributeEvents(localPlayer, localPlayer.Character)
        end

        _MP.addPlayerConnection(localPlayer, localPlayer.CharacterAdded:Connect(function(character)
            _MP.hookTeamAttributeEvents(localPlayer, character)
            task.defer(function()
                _MP.refreshPlayerTeamHighlights(localPlayer)
            end)
        end))
        _MP.addPlayerConnection(localPlayer, localPlayer.CharacterRemoving:Connect(function(character)
            _MP.disconnectInstanceConnections(character)
        end))
    end
    _MP.hookLocalPlayerTeamEvents()




    _MP.getTrainingTargetModels = function()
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

            if model == _MP.Character or not model:IsDescendantOf(workspace) then
                return
            end

            local targetPlayer = _MP.Players:GetPlayerFromCharacter(model)
            if targetPlayer and not _MP.isEnemyPlayer(targetPlayer) then
                return
            end

            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head")
            if humanoid and humanoid.Health > 0 and head and head:IsA("BasePart") then
                table.insert(models, model)
            end
        end

        local targetFolder = workspace:FindFirstChild(_MP.CONFIG.Aimbot.TargetFolder)
        if targetFolder then
            for _, descendant in ipairs(targetFolder:GetDescendants()) do
                if descendant:IsA("Model") then
                    addCandidate(descendant)
                end
            end
        end

        for _, taggedInstance in ipairs(_MP.CollectionService:GetTagged(_MP.CONFIG.Aimbot.TargetTag)) do
            addCandidate(taggedInstance)
        end

        for _, targetPlayer in ipairs(_MP.Players:GetPlayers()) do
            if targetPlayer ~= _MP.LocalPlayer and targetPlayer.Character then
                addCandidate(targetPlayer.Character)
            end
        end

        return models
    end

    _MP.hasTrainingTargetLineOfSight = function(model, head, camera)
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
        raycastParams.FilterDescendantsInstances = {_MP.Character}
        raycastParams.IgnoreWater = true

        local result = workspace:Raycast(origin, direction, raycastParams)
        return result == nil or result.Instance:IsDescendantOf(model)
    end

    _MP.getValidTrainingTargets = function(camera)
        local targets = {}
        camera = camera or workspace.CurrentCamera
        if not camera then
            return targets
        end

        local viewportCenter = camera.ViewportSize * 0.5
        local cameraPosition = camera.CFrame.Position

        for _, model in ipairs(_MP.getTrainingTargetModels()) do
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head")

            if humanoid and humanoid.Health > 0 and head and head:IsA("BasePart") then
                local screenPosition, onScreen = camera:WorldToViewportPoint(head.Position)

                if onScreen and screenPosition.Z > 0 then
                    local screenOffset = Vector2.new(screenPosition.X, screenPosition.Y) - viewportCenter
                    local screenDistance = screenOffset.Magnitude
                    local worldDistance = (head.Position - cameraPosition).Magnitude
                    local insideFOV = screenDistance <= _MP.CONFIG.Aimbot.FOVRadius
                    local withinRange = worldDistance <= _MP.CONFIG.Aimbot.MaxDistance
                    local visible = _MP.hasTrainingTargetLineOfSight(model, head, camera)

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

            if _MP.CONFIG.Aimbot.TargetPriority == "DISTANCE" then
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

    _MP.setCurrentTarget = function(model)
        local targetPlayer = model and _MP.Players:GetPlayerFromCharacter(model)
        if model and (
            not model.Parent
            or model == _MP.Character
            or (targetPlayer and not _MP.isEnemyPlayer(targetPlayer))
        ) then
            model = nil
        end
        if _MP.state.CurrentTarget == model then
            return
        end

        _MP.state.CurrentTarget = model
        local targetName = model and model.Name or "NONE"

        _MP.aimLabTarget.Text = "TARGET: " .. targetName
        _MP.aimLabTarget.TextColor3 = model and _MP.CONFIG.UI.Yellow or _MP.CONFIG.UI.Gray
        _MP.targetStatus.Text = "TARGET: " .. targetName
        _MP.targetStatus.TextColor3 = model and _MP.CONFIG.UI.Yellow or _MP.CONFIG.UI.Gray

        _MP.refreshAimLabUI()
    end

    _MP.chooseTarget = function()
        local targets = _MP.getValidTrainingTargets(workspace.CurrentCamera)
        _MP.state.TargetIndex = 1
        _MP.setCurrentTarget(targets[1] and targets[1].Model or nil)
    end

    _MP.nextTarget = function()
        local targets = _MP.getValidTrainingTargets(workspace.CurrentCamera)
        if #targets == 0 then
            _MP.state.TargetIndex = 1
            _MP.setCurrentTarget(nil)
            return
        end

        local currentIndex = 0
        for index, target in ipairs(targets) do
            if target.Model == _MP.state.CurrentTarget then
                currentIndex = index
                break
            end
        end

        local nextIndex = currentIndex % #targets + 1
        _MP.state.TargetIndex = nextIndex
        _MP.setCurrentTarget(targets[nextIndex].Model)
    end

    _MP.refreshAimLabUI = function()
        local hasTarget = _MP.state.CurrentTarget ~= nil and _MP.state.CurrentTarget.Parent ~= nil
        if not _MP.state.Aimbot then
            _MP.aimLabStatus.Text = "AIM ASSIST • READY"
            _MP.aimLabStatus.TextColor3 = _MP.CONFIG.UI.Green
        elseif hasTarget then
            _MP.aimLabStatus.Text = "AIM ASSIST • LOCKED"
            _MP.aimLabStatus.TextColor3 = _MP.CONFIG.UI.Green
        else
            _MP.aimLabStatus.Text = "AIM ASSIST • SEARCHING TARGET"
            _MP.aimLabStatus.TextColor3 = _MP.CONFIG.UI.Yellow
        end

        _MP.setButtonState(
            _MP.aimbotButton,
            _MP.state.Aimbot,
            "Aim Assist: " .. (_MP.state.Aimbot and "ON" or "OFF")
        )
        _MP.setButtonState(
            _MP.aimLabMasterButton,
            _MP.state.Aimbot,
            "AIM ASSIST: " .. (_MP.state.Aimbot and "ON" or "OFF")
        )
        _MP.setButtonState(
            _MP.aimLabFOVButton,
            true,
            "FOV FILTER: ON"
        )
        _MP.setButtonState(
            _MP.aimLabPriorityButton,
            _MP.CONFIG.Aimbot.TargetPriority == "SCREEN",
            "PRIORITY: " .. (_MP.CONFIG.Aimbot.TargetPriority == "SCREEN" and "SCREEN CENTER" or "DISTANCE")
        )
        _MP.setButtonState(
            _MP.aimLabLineOfSightButton,
            true,
            "LINE OF SIGHT: REQUIRED"
        )
        _MP.setButtonState(
            _MP.aimLabRingButton,
            _MP.CONFIG.Aimbot.ShowFOV,
            "FOV RING: " .. (_MP.CONFIG.Aimbot.ShowFOV and "ON" or "OFF")
        )

        _MP.aimLabSmoothnessLabel.Text = string.format(
            "SMOOTHNESS: %d%%",
            math.floor(_MP.CONFIG.Aimbot.Smoothness * 100 + 0.5)
        )
        _MP.aimLabFOVLabel.Text = "FOV RADIUS: " .. tostring(_MP.CONFIG.Aimbot.FOVRadius) .. " PX"

        local diameter = _MP.CONFIG.Aimbot.FOVRadius * 2
        _MP.aimLabFOVCircle.Size = UDim2.fromOffset(diameter, diameter)
        _MP.aimLabFOVCircle.Visible = _MP.state.Aimbot and _MP.CONFIG.Aimbot.ShowFOV
    end

    _MP.updateAimLabFOVPosition = function()
        local camera = workspace.CurrentCamera
        if not _MP.state.Aimbot or not _MP.CONFIG.Aimbot.ShowFOV or not camera or not _MP.gui.Enabled then
            _MP.aimLabFOVCircle.Visible = false
            return
        end

        _MP.aimLabFOVCircle.Visible = true
        _MP.aimLabFOVCircle.Position = UDim2.fromOffset(
            camera.ViewportSize.X * 0.5,
            camera.ViewportSize.Y * 0.5
        )
    end

    _MP.createAimLabControlConnection = function(button, label, callback)
        _MP.addConnection(button.MouseButton1Click:Connect(function()
            _MP.safeCall(label, callback)
            _MP.refreshAimLabUI()
            if _MP.state.Aimbot then
                _MP.chooseTarget()
            end
        end))
    end

    _MP.setAimbot = function(enabled)
        _MP.state.Aimbot = enabled
        if enabled then
            _MP.chooseTarget()
        else
            _MP.setCurrentTarget(nil)
        end

        _MP.refreshAimLabUI()
        if not enabled then
            _MP.aimLabFOVCircle.Visible = false
        end
    end

    _MP.updateAimbot = function(deltaTime)
        if not _MP.state.Aimbot then
            return
        end
        if _MP.UserInputService:GetFocusedTextBox() then
            return
        end
        if not _MP.isCharacterReady() then
            _MP.setCurrentTarget(nil)
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then
            _MP.setCurrentTarget(nil)
            return
        end

        local targets = _MP.getValidTrainingTargets(camera)
        local selectedTarget = nil

        for _, target in ipairs(targets) do
            if target.Model == _MP.state.CurrentTarget then
                selectedTarget = target
                break
            end
        end

        if not selectedTarget then
            selectedTarget = targets[1]
            _MP.setCurrentTarget(selectedTarget and selectedTarget.Model or nil)
        end

        if not selectedTarget then
            return
        end

        local origin = camera.CFrame.Position
        local targetPosition = selectedTarget.Head.Position
        if (targetPosition - origin).Magnitude <= 0.001 then
            return
        end

        local desiredCFrame = CFrame.lookAt(origin, targetPosition)
        local dt = math.max(tonumber(deltaTime) or (1 / 60), 0)
        local baseAlpha = math.clamp(_MP.CONFIG.Aimbot.Smoothness, 0.01, 1)
        local alpha = 1 - math.pow(1 - baseAlpha, dt * 60)

        camera.CFrame = camera.CFrame:Lerp(desiredCFrame, alpha)
    end

    _MP.addConnection(_MP.aimbotButton.MouseButton1Click:Connect(function()
        _MP.setAimbot(not _MP.state.Aimbot)
    end))
    _MP.addConnection(_MP.aimLabButton.MouseButton1Click:Connect(function()
        _MP.togglePanel(_MP.aimLabFrame)
    end))
    _MP.addConnection(_MP.aimLabCloseButton.MouseButton1Click:Connect(function()
        _MP.togglePanel(_MP.aimLabFrame)
    end))
    _MP.addConnection(_MP.aimLabMasterButton.MouseButton1Click:Connect(function()
        _MP.setAimbot(not _MP.state.Aimbot)
    end))
    _MP.createAimLabControlConnection(_MP.aimLabFOVButton, "Aim Lab FOV filter", function()
        _MP.CONFIG.Aimbot.UseFOV = true
    end)
    _MP.createAimLabControlConnection(_MP.aimLabPriorityButton, "Aim Lab target priority", function()
        _MP.CONFIG.Aimbot.TargetPriority = _MP.CONFIG.Aimbot.TargetPriority == "SCREEN" and "DISTANCE" or "SCREEN"
    end)
    _MP.createAimLabControlConnection(_MP.aimLabLineOfSightButton, "Aim Lab line of sight", function()
        _MP.CONFIG.Aimbot.RequireLineOfSight = true
    end)
    _MP.createAimLabControlConnection(_MP.aimLabRingButton, "Aim Lab FOV ring", function()
        _MP.CONFIG.Aimbot.ShowFOV = not _MP.CONFIG.Aimbot.ShowFOV
    end)
    _MP.addConnection(_MP.aimLabSmoothnessDown.MouseButton1Click:Connect(function()
        _MP.CONFIG.Aimbot.Smoothness = math.clamp(
            math.floor((_MP.CONFIG.Aimbot.Smoothness - _MP.CONFIG.Aimbot.SmoothnessStep) * 100 + 0.5) / 100,
            _MP.CONFIG.Aimbot.MinSmoothness,
            _MP.CONFIG.Aimbot.MaxSmoothness
        )
        _MP.refreshAimLabUI()
    end))
    _MP.addConnection(_MP.aimLabSmoothnessUp.MouseButton1Click:Connect(function()
        _MP.CONFIG.Aimbot.Smoothness = math.clamp(
            math.floor((_MP.CONFIG.Aimbot.Smoothness + _MP.CONFIG.Aimbot.SmoothnessStep) * 100 + 0.5) / 100,
            _MP.CONFIG.Aimbot.MinSmoothness,
            _MP.CONFIG.Aimbot.MaxSmoothness
        )
        _MP.refreshAimLabUI()
    end))
    _MP.addConnection(_MP.aimLabFOVDown.MouseButton1Click:Connect(function()
        _MP.CONFIG.Aimbot.FOVRadius = math.clamp(
            _MP.CONFIG.Aimbot.FOVRadius - _MP.CONFIG.Aimbot.FOVStep,
            _MP.CONFIG.Aimbot.MinFOVRadius,
            _MP.CONFIG.Aimbot.MaxFOVRadius
        )
        _MP.refreshAimLabUI()
        if _MP.state.Aimbot then
            _MP.chooseTarget()
        end
    end))
    _MP.addConnection(_MP.aimLabFOVUp.MouseButton1Click:Connect(function()
        _MP.CONFIG.Aimbot.FOVRadius = math.clamp(
            _MP.CONFIG.Aimbot.FOVRadius + _MP.CONFIG.Aimbot.FOVStep,
            _MP.CONFIG.Aimbot.MinFOVRadius,
            _MP.CONFIG.Aimbot.MaxFOVRadius
        )
        _MP.refreshAimLabUI()
        if _MP.state.Aimbot then
            _MP.chooseTarget()
        end
    end))
    _MP.refreshAimLabUI()
    _MP.createPlayerTPButton = function(player)
        if player == _MP.LocalPlayer then
            return
        end
        local button = Instance.new("TextButton")
        button.Name = "TP_" .. tostring(player.UserId)
        button.LayoutOrder = player.UserId
        button.Size = UDim2.new(1, -8, 0, 36)
        button.BackgroundColor3 = _MP.CONFIG.UI.Button
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = player.Name
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextSize = 12
        button.Font = Enum.Font.GothamBold
        button.TextTruncate = Enum.TextTruncate.AtEnd
        button.ZIndex = 852
        button.Parent = _MP.playerTPScroll
        _MP.addCorner(button, 7)
        _MP.addStroke(button, Color3.fromRGB(255, 255, 255), 0.72, 1)
        _MP.addInstanceConnection(button, button.MouseEnter:Connect(function()
            button.BackgroundColor3 = _MP.CONFIG.UI.ButtonHover
        end))
        _MP.addInstanceConnection(button, button.MouseLeave:Connect(function()
            button.BackgroundColor3 = _MP.CONFIG.UI.Button
        end))
        _MP.addInstanceConnection(button, button.MouseButton1Click:Connect(function()
            _MP.safeCall("teleport to " .. player.Name, function()
                if not _MP.isCharacterReady() then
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
                if not _MP.consumeTeleportCooldown() then
                    return
                end
                _MP.HumanoidRootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            end)
        end))
    end
    _MP.updatePlayerTPList = function()
        for _, child in ipairs(_MP.playerTPScroll:GetChildren()) do
            if child:IsA("TextButton") then
                _MP.disconnectInstanceConnections(child)
                child:Destroy()
            end
        end
        for _, player in ipairs(_MP.Players:GetPlayers()) do
            _MP.createPlayerTPButton(player)
        end
        _MP.playerTPScroll.CanvasSize = UDim2.fromOffset(0, _MP.playerTPLayout.AbsoluteContentSize.Y + 16)
    end
    _MP.addConnection(_MP.playerTPLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        _MP.playerTPScroll.CanvasSize = UDim2.fromOffset(0, _MP.playerTPLayout.AbsoluteContentSize.Y + 16)
    end))
    _MP.addConnection(_MP.Players.PlayerAdded:Connect(function()
        task.defer(_MP.updatePlayerTPList)
    end))
    _MP.addConnection(_MP.Players.PlayerRemoving:Connect(function()
        task.defer(_MP.updatePlayerTPList)
    end))
    _MP.updatePlayerTPList()
    _MP.addConnection(_MP.playerTPButton.MouseButton1Click:Connect(function()
        _MP.togglePanel(_MP.playerTPFrame)
    end))
    _MP.addConnection(_MP.localPlayerButton.MouseButton1Click:Connect(function()
        _MP.togglePanel(_MP.localFrame)
    end))
    _MP.mouse = _MP.LocalPlayer:GetMouse()
    _MP.mouseIsOverOurGui = function()
        local guiObjects = _MP.PlayerGui:GetGuiObjectsAtPosition(_MP.mouse.X, _MP.mouse.Y)
        for _, object in ipairs(guiObjects) do
            if object:IsDescendantOf(_MP.gui) then
                return true
            end
        end
        return false
    end
    _MP.doClickTP = function()
        if not _MP.state.ClickTP or not _MP.isCharacterReady() then
            return
        end
        if _MP.mouseIsOverOurGui() then
            return
        end
        if not _MP.mouse.Hit or not _MP.consumeTeleportCooldown() then
            return
        end
        _MP.safeCall("Click TP", function()
            _MP.HumanoidRootPart.CFrame = CFrame.new(_MP.mouse.Hit.Position + Vector3.new(0, 3, 0))
        end)
    end
    _MP.addConnection(_MP.mouse.Button1Down:Connect(function()
        _MP.doClickTP()
    end))
    _MP.setClickTP = function(enabled)
        _MP.state.ClickTP = enabled
        _MP.setButtonState(_MP.clickTPButton, enabled, "Click TP: " .. (enabled and "ON" or "OFF"))
    end
    _MP.addConnection(_MP.clickTPButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle Click TP", function()
            _MP.setClickTP(not _MP.state.ClickTP)
        end)
    end))
    _MP.antiAFKConnection = nil
    _MP.antiAFKVirtualInput = nil
    _MP.sendAntiAFKActivity = function()
        local virtualInput = _MP.antiAFKVirtualInput
        if not virtualInput then
            return false
        end

        local moved = false
        local ok, result = pcall(function()
            if _MP.UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
                virtualInput:SendMouseDelta(Vector2.new(1, 0))
                moved = true
                task.wait(0.05)
                virtualInput:SendMouseDelta(Vector2.new(-1, 0))
            else
                local originalPosition = _MP.UserInputService:GetMouseLocation()
                local camera = workspace.CurrentCamera
                local viewportSize = camera and camera.ViewportSize or Vector2.new(1920, 1080)
                local targetX = originalPosition.X + 1

                if targetX >= viewportSize.X then
                    targetX = math.max(0, originalPosition.X - 1)
                end

                local targetPosition = Vector2.new(targetX, originalPosition.Y)
                local moveOk, moveError = pcall(function()
                    virtualInput:SendMousePosition(targetPosition)
                end)

                if not moveOk then
                    -- If the cursor is over Roblox CoreGui, use a neutral viewport point instead.
                    local fallbackPosition = Vector2.new(
                        math.max(1, viewportSize.X * 0.5),
                        math.max(1, viewportSize.Y * 0.5)
                    )
                    local fallbackOk, fallbackError = pcall(function()
                        virtualInput:SendMousePosition(fallbackPosition)
                    end)

                    if not fallbackOk then
                        error(fallbackError or moveError)
                    end
                    moved = true
                else
                    moved = true
                    task.wait(0.05)

                    -- Restore the cursor when possible; the activity event has already been sent.
                    pcall(function()
                        virtualInput:SendMousePosition(originalPosition)
                    end)
                end
            end
        end)

        if not ok then
            warn("[MegaPanel V14] Anti-AFK input failed:", result)
            return moved
        end

        return true
    end
    _MP.stopAntiAFK = function()
        _MP.state.AntiAFK = false
        if _MP.antiAFKConnection then
            _MP.disconnectConnection(_MP.antiAFKConnection)
            _MP.antiAFKConnection = nil
        end

        local virtualInput = _MP.antiAFKVirtualInput
        _MP.antiAFKVirtualInput = nil
        if virtualInput then
            _MP.safeCall("destroy Anti-AFK virtual input", function()
                virtualInput:Destroy()
            end)
        end

        _MP.setButtonState(_MP.antiAFKButton, false, "Anti-AFK: OFF")
    end
    _MP.startAntiAFK = function()
        if _MP.antiAFKConnection then
            _MP.disconnectConnection(_MP.antiAFKConnection)
            _MP.antiAFKConnection = nil
        end

        -- Roblox documents VirtualInput as Studio-only; don't show Anti-AFK as ON in live games.
        if not _MP.RunService:IsStudio() then
            _MP.state.AntiAFK = false
            _MP.setButtonState(_MP.antiAFKButton, false, "Anti-AFK: STUDIO ONLY")
            warn("[MegaPanel V14] Anti-AFK input simulation is only supported in Roblox Studio.")
            return
        end

        _MP.antiAFKVirtualInput = _MP.safeCall("create Anti-AFK virtual input", function()
            return _MP.UserInputService:CreateVirtualInput()
        end)

        if not _MP.antiAFKVirtualInput then
            _MP.state.AntiAFK = false
            _MP.setButtonState(_MP.antiAFKButton, false, "Anti-AFK: ERROR")
            warn("[MegaPanel V14] Anti-AFK could not create VirtualInput in this runtime.")
            return
        end

        _MP.state.AntiAFK = true
        _MP.antiAFKConnection = _MP.LocalPlayer.Idled:Connect(function(idleTime)
            if not _MP.state.AntiAFK or _MP.destroyed then
                return
            end

            local inputSent = _MP.sendAntiAFKActivity()
            if inputSent then
                print(("[MegaPanel V14] Anti-AFK activity sent after %.0f seconds idle.")
                    :format(idleTime or 0))
            else
                warn(("[MegaPanel V14] Anti-AFK could not send activity after %.0f seconds idle.")
                    :format(idleTime or 0))
            end
        end)

        _MP.addConnection(_MP.antiAFKConnection)
        _MP.setButtonState(_MP.antiAFKButton, true, "Anti-AFK: ON")
    end
    _MP.setAntiAFK = function(enabled)
        if enabled then
            _MP.startAntiAFK()
        else
            _MP.stopAntiAFK()
        end
    end
    _MP.addConnection(_MP.antiAFKButton.MouseButton1Click:Connect(function()
        _MP.safeCall("toggle Anti-AFK", function()
            _MP.setAntiAFK(not _MP.state.AntiAFK)
        end)
    end))
    _MP.makeDraggable = function(handle, target)
        local dragging = false
        local dragStart
        local startPosition
        local activeInput
        _MP.addConnection(handle.InputBegan:Connect(function(input)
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
                    _MP.disconnectConnection(changedConnection)
                    changedConnection = nil
                end
            end)
            _MP.addConnection(changedConnection)
        end))
        _MP.addConnection(handle.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                activeInput = input
            end
        end))
        _MP.addConnection(_MP.UserInputService.InputChanged:Connect(function(input)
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
    _MP.makeDraggable(_MP.title, _MP.mainFrame)
    _MP.makeDraggable(_MP.localTitle, _MP.localFrame)
    _MP.makeDraggable(_MP.playerTPTitle, _MP.playerTPFrame)
    _MP.makeDraggable(_MP.aimLabTitle, _MP.aimLabFrame)
    _MP.setupMovementWatchers = function()
        if not _MP.Humanoid then
            return
        end
        if _MP.walkSpeedChangedConnection then
            _MP.disconnectConnection(_MP.walkSpeedChangedConnection)
        end
        if _MP.jumpPowerChangedConnection then
            _MP.disconnectConnection(_MP.jumpPowerChangedConnection)
        end
        _MP.walkSpeedChangedConnection = _MP.Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if not _MP.state.WalkSpeedEnabled and _MP.Humanoid and _MP.Humanoid.Parent then
                _MP.gameWalkSpeed = _MP.Humanoid.WalkSpeed
            end
        end)
        _MP.jumpPowerChangedConnection = _MP.Humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if not _MP.state.JumpPowerEnabled and _MP.Humanoid and _MP.Humanoid.Parent then
                _MP.gameJumpPower = _MP.Humanoid.JumpPower
            end
        end)
        _MP.addConnection(_MP.walkSpeedChangedConnection)
        _MP.addConnection(_MP.jumpPowerChangedConnection)
    end
    _MP.setupCharacter = function(newCharacter)
        if _MP.state.Flying then
            _MP.destroyFlyControllers()
        end
        if not newCharacter or _MP.destroyed then
            return false
        end
        local newHumanoid = newCharacter:FindFirstChildOfClass("Humanoid")
            or newCharacter:WaitForChild("Humanoid", _MP.CONFIG.Character.PartTimeout)
        local newRootPart = newCharacter:FindFirstChild("HumanoidRootPart")
            or newCharacter:WaitForChild("HumanoidRootPart", _MP.CONFIG.Character.PartTimeout)
        if _MP.destroyed or _MP.LocalPlayer.Character ~= newCharacter or not newHumanoid or not newRootPart then
            warn("[MegaPanel V14] Character setup skipped because the Humanoid or HumanoidRootPart was unavailable.")
            return false
        end
        _MP.Character = newCharacter
        _MP.Humanoid = newHumanoid
        _MP.HumanoidRootPart = newRootPart
        _MP.gameWalkSpeed = _MP.Humanoid.WalkSpeed
        _MP.gameJumpPower = _MP.Humanoid.JumpPower
        _MP.gameUseJumpPower = _MP.Humanoid.UseJumpPower
        if _MP.state.WalkSpeedEnabled then
            _MP.Humanoid.WalkSpeed = _MP.state.WalkSpeed
        end
        if _MP.state.JumpPowerEnabled then
            _MP.Humanoid.UseJumpPower = true
            _MP.Humanoid.JumpPower = _MP.state.JumpPower
        end
        if _MP.state.Noclip then
            table.clear(_MP.noclipOriginal)
            _MP.applyNoclipToCharacter()
        end
        if _MP.humanoidDiedConnection then
            _MP.disconnectConnection(_MP.humanoidDiedConnection)
        end
        _MP.humanoidDiedConnection = _MP.Humanoid.Died:Connect(function()
            if _MP.state.Flying then
                _MP.stopFlying()
            end
        end)
        _MP.addConnection(_MP.humanoidDiedConnection)
        task.defer(function()
            if _MP.state.Highlight then
                _MP.safeCall("post-respawn highlight refresh", _MP.refreshHighlights)
            end
        end)
        return true
    end
    _MP.addConnection(_MP.LocalPlayer.CharacterAdded:Connect(function(newCharacter)
        _MP.safeCall("CharacterAdded setup", function()
            local shouldFlyAgain = _MP.state.Flying
            local shouldNoclipAgain = _MP.state.Noclip
            if _MP.state.Flying then
                _MP.stopFlying()
            end
            table.clear(_MP.noclipOriginal)
            if not _MP.setupCharacter(newCharacter) then
                return
            end
            _MP.setupMovementWatchers()
            if shouldNoclipAgain then
                _MP.state.Noclip = true
                _MP.setButtonState(_MP.noclipButton, true, "Noclip: ON")
                _MP.applyNoclipToCharacter()
            end
            if shouldFlyAgain then
                task.defer(function()
                    if _MP.isCharacterReady() then
                        _MP.startFlying()
                    end
                end)
            end
        end)
    end))
    _MP.addConnection(_MP.LocalPlayer.CharacterRemoving:Connect(function(oldCharacter)
        if oldCharacter ~= _MP.Character then
            return
        end
        _MP.destroyFlyControllers()
        table.clear(_MP.noclipOriginal)
        if _MP.humanoidDiedConnection then
            _MP.disconnectConnection(_MP.humanoidDiedConnection)
            _MP.humanoidDiedConnection = nil
        end
        _MP.Character = nil
        _MP.Humanoid = nil
        _MP.HumanoidRootPart = nil
    end))
    _MP.lastNoclipUpdate = 0
    _MP.fpsFrames = 0
    _MP.fpsTimer = 0
    _MP.pingTimer = 0
    _MP.RunService:BindToRenderStep(
        "MegaPanelV13_Render",
        Enum.RenderPriority.Camera.Value + 1,
        function(deltaTime)
            if not _MP.gui.Parent then
                return
            end
            _MP.fpsFrames += 1
            _MP.fpsTimer += deltaTime
            _MP.pingTimer += deltaTime
            if _MP.fpsTimer >= 0.5 then
                local fpsValue = math.floor((_MP.fpsFrames / _MP.fpsTimer) + 0.5)
                _MP.fpsFrames = 0
                _MP.fpsTimer = 0
                _MP.fpsLabel.Text = "FPS: " .. fpsValue
            end
            if _MP.pingTimer >= 0.5 then
                _MP.pingTimer = 0
                _MP.safeCall("update Ping", function()
                    local ping = _MP.LocalPlayer:GetNetworkPing()
                    if typeof(ping) == "number" then
                        local pingMS = math.floor(ping * 1000 + 0.5)
                        _MP.pingLabel.Text = "PING: " .. pingMS .. " ms"
                    end
                end)
            end
            _MP.updateFly()
            _MP.updateAimLabFOVPosition()
            _MP.updateAimbot(deltaTime)
            if _MP.state.Highlight then
                _MP.refreshHighlights(false)
                _MP.updateHighlightInfo(false)
            end
            _MP.updateFullBright()
            if _MP.state.Noclip and os.clock() - _MP.lastNoclipUpdate >= _MP.CONFIG.Noclip.RefreshInterval then
                _MP.lastNoclipUpdate = os.clock()
                _MP.applyNoclipToCharacter()
            end
            if _MP.state.Bhop
                and _MP.isCharacterReady()
                and os.clock() - _MP.lastBhopTime >= _MP.CONFIG.Bhop.Interval
                and _MP.Humanoid.FloorMaterial ~= Enum.Material.Air then
                _MP.lastBhopTime = os.clock()
                _MP.Humanoid.Jump = true
                _MP.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
            if _MP.isCharacterReady() then
                if _MP.state.WalkSpeedEnabled and not _MP.state.Flying then
                    _MP.Humanoid.WalkSpeed = _MP.state.WalkSpeed
                end
                if _MP.state.JumpPowerEnabled and not _MP.state.Flying then
                    _MP.Humanoid.UseJumpPower = true
                    _MP.Humanoid.JumpPower = _MP.state.JumpPower
                end
            end
        end
    )
    _MP.bindKey = function(actionName, keyCode, callback)
        if not keyCode then
            return
        end
        table.insert(_MP.ActionNames, actionName)
        _MP.ContextActionService:BindAction(
            actionName,
            function(_, inputState)
                if _MP.destroyed then
                    return Enum.ContextActionResult.Pass
                end
                if inputState ~= Enum.UserInputState.Begin then
                    return Enum.ContextActionResult.Pass
                end
                if keyCode ~= _MP.CONFIG.FeatureKeys.ToggleGui
                    and _MP.UserInputService:GetFocusedTextBox() then
                    return Enum.ContextActionResult.Pass
                end
                _MP.safeCall("hotkey " .. actionName, callback)
                return Enum.ContextActionResult.Sink
            end,
            false,
            keyCode
        )
    end
    _MP.bindKey("MegaPanelV13_ToggleGui", _MP.CONFIG.FeatureKeys.ToggleGui, function()
        _MP.toggleGuiVisibility()
    end)
    _MP.bindKey("MegaPanelV13_Fly", _MP.CONFIG.FeatureKeys.Fly, function()
        if _MP.state.Flying then
            _MP.stopFlying()
        else
            _MP.startFlying()
        end
    end)
    _MP.bindKey("MegaPanelV13_InfiniteJump", _MP.CONFIG.FeatureKeys.InfiniteJump, function()
        _MP.setInfiniteJump(not _MP.state.InfiniteJump)
    end)
    _MP.bindKey("MegaPanelV13_Noclip", _MP.CONFIG.FeatureKeys.Noclip, function()
        _MP.setNoclip(not _MP.state.Noclip)
    end)
    _MP.bindKey("MegaPanelV13_Bhop", _MP.CONFIG.FeatureKeys.Bhop, function()
        _MP.setBhop(not _MP.state.Bhop)
    end)
    _MP.bindKey("MegaPanelV13_Aimbot", _MP.CONFIG.FeatureKeys.Aimbot, function()
        _MP.setAimbot(not _MP.state.Aimbot)
    end)
    _MP.bindKey("MegaPanelV13_NextTarget", _MP.CONFIG.FeatureKeys.NextTarget, function()
        if _MP.state.Aimbot then
            _MP.nextTarget()
        end
    end)
    _MP.bindKey("MegaPanelV14_AimLab", _MP.CONFIG.FeatureKeys.AimbotSettings, function()
        _MP.togglePanel(_MP.aimLabFrame)
    end)
    _MP.bindKey("MegaPanelV13_Highlight", _MP.CONFIG.FeatureKeys.Highlight, function()
        _MP.setHighlight(not _MP.state.Highlight)
    end)
    _MP.bindKey("MegaPanelV13_AFKAlert", _MP.CONFIG.FeatureKeys.AntiAFK, function()
        _MP.setAntiAFK(not _MP.state.AntiAFK)
    end)
    _MP.bindKey("MegaPanelV13_FullBright", _MP.CONFIG.FeatureKeys.FullBright, function()
        _MP.setFullBright(not _MP.state.FullBright)
    end)
    _MP.bindKey("MegaPanelV13_ClickTP", _MP.CONFIG.FeatureKeys.ClickTP, function()
        _MP.setClickTP(not _MP.state.ClickTP)
    end)
    _MP.bindKey("MegaPanelV13_PlayerTP", _MP.CONFIG.FeatureKeys.PlayerTP, function()
        _MP.togglePanel(_MP.playerTPFrame)
    end)
    _MP.bindKey("MegaPanelV13_LocalPlayer", _MP.CONFIG.FeatureKeys.LocalPlayer, function()
        _MP.togglePanel(_MP.localFrame)
    end)
    _MP.getCharacterParts()
    _MP.snapshotGameMovementValues()
    _MP.setupCharacter(_MP.Character)
    _MP.setupMovementWatchers()
    _MP.safeCall("initial highlight refresh", _MP.refreshHighlights)
    _MP.setButtonState(_MP.infiniteJumpButton, _MP.state.InfiniteJump, "Inf. Jump: " .. (_MP.state.InfiniteJump and "ON" or "OFF"))
    _MP.setButtonState(_MP.flyButton, _MP.state.Flying, "Flying: " .. (_MP.state.Flying and "ON" or "OFF"))
    _MP.setButtonState(_MP.aimbotButton, _MP.state.Aimbot, "Aim Assist: " .. (_MP.state.Aimbot and "ON" or "OFF"))
    _MP.refreshAimLabUI()
    _MP.setButtonState(_MP.noclipButton, _MP.state.Noclip, "Noclip: " .. (_MP.state.Noclip and "ON" or "OFF"))
    _MP.setButtonState(_MP.bhopButton, _MP.state.Bhop, "Bhop: " .. (_MP.state.Bhop and "ON" or "OFF"))
    _MP.setButtonState(_MP.highlightButton, _MP.state.Highlight, "Highlight: " .. (_MP.state.Highlight and "ON" or "OFF"))
    _MP.setButtonState(_MP.walkSpeedToggle, _MP.state.WalkSpeedEnabled, "WalkSpeed: " .. (_MP.state.WalkSpeedEnabled and "ON" or "OFF"))
    _MP.setButtonState(_MP.jumpPowerToggle, _MP.state.JumpPowerEnabled, "JumpPower: " .. (_MP.state.JumpPowerEnabled and "ON" or "OFF"))
    _MP.setButtonState(_MP.antiAFKButton, _MP.state.AntiAFK, "Anti-AFK: " .. (_MP.state.AntiAFK and "ON" or "OFF"))
    _MP.setButtonState(_MP.clickTPButton, _MP.state.ClickTP, "Click TP: " .. (_MP.state.ClickTP and "ON" or "OFF"))
    _MP.setButtonState(_MP.fullBrightButton, _MP.state.FullBright, "FullBright: " .. (_MP.state.FullBright and "ON" or "OFF"))
    _MP.cleanup = function()
        if _MP.destroyed then
            return
        end
        _MP.destroyed = true
        _MP.state.InfiniteJump = false
        _MP.state.Bhop = false
        _MP.state.Aimbot = false
        _MP.state.CurrentTarget = nil
        _MP.aimLabFOVCircle.Visible = false
        _MP.state.Noclip = false
        _MP.state.ClickTP = false
        _MP.state.Highlight = false
        _MP.state.WalkSpeedEnabled = false
        _MP.state.JumpPowerEnabled = false
        _MP.applyWalkSpeed()
        _MP.applyJumpPower()
        if _MP.activeEmoteTrack then
            pcall(function()
                _MP.activeEmoteTrack:Stop(0.1)
                _MP.activeEmoteTrack:Destroy()
            end)
            _MP.activeEmoteTrack = nil
        end
        if _MP.activeEmoteAnimation then
            _MP.activeEmoteAnimation:Destroy()
            _MP.activeEmoteAnimation = nil
        end
        if _MP.state.Flying then
            _MP.stopFlying()
        end
        if _MP.state.AntiAFK then
            _MP.stopAntiAFK()
        end
        if _MP.originalLighting then
            _MP.state.FullBright = false
            _MP.stopFullBright()
        end
        _MP.stopNoclip()
        _MP.RunService:UnbindFromRenderStep("MegaPanelV13_Render")
        for _, actionName in ipairs(_MP.ActionNames) do
            _MP.ContextActionService:UnbindAction(actionName)
        end
        table.clear(_MP.ActionNames)
        for player, info in pairs(_MP.highlights) do
            if info and info.highlight then
                _MP.safeCall("cleanup highlight", function()
                    info.highlight:Destroy()
                end)
            end
            if info and info.billboard then
                _MP.safeCall("cleanup highlight info", function()
                    info.billboard:Destroy()
                end)
            end
            _MP.highlights[player] = nil
        end
        if _MP.highlightFolder then
            _MP.safeCall("cleanup highlight folder", function()
                _MP.highlightFolder:Destroy()
        end)
        end
        _MP.cleanupConnections()
        if _MP.gui then
            _MP.safeCall("cleanup GUI", function()
                _MP.gui:Destroy()
            end)
        end
        if _MP.shutdownFunction then
            local oldShutdownFunction = _MP.shutdownFunction
            _MP.shutdownFunction = nil
            task.defer(function()
                if oldShutdownFunction.Parent then
                    oldShutdownFunction:Destroy()
                end
            end)
        end
    end
    _MP.shutdownFunction = Instance.new("BindableFunction")
    _MP.shutdownFunction.Name = "MegaPanelV13_Shutdown"
    _MP.shutdownFunction.OnInvoke = function()
        _MP.cleanup()
        return true
    end
    _MP.shutdownFunction.Parent = _MP.PlayerGui
    _MP.addConnection(_MP.closeButton.MouseButton1Click:Connect(function()
        _MP.guiVisible = false
        _MP.animatePanel(_MP.mainFrame, false)
        if _MP.localFrame.Visible then
            _MP.animatePanel(_MP.localFrame, false)
        end
        if _MP.playerTPFrame.Visible then
            _MP.animatePanel(_MP.playerTPFrame, false)
        end
        if _MP.aimLabFrame.Visible then
            _MP.animatePanel(_MP.aimLabFrame, false)
        end
        _MP.aimLabFOVCircle.Visible = false
        task.delay(0.42, _MP.cleanup)
    end))
    print("[MegaPanel V14 Cosmic] loaded successfully.")
    print("[MegaPanel V14 Cosmic] F1 = GUI")
    print("[MegaPanel V14 Cosmic] X = Aimbot")
    print("[MegaPanel V14 Cosmic] C = Next Target")
    print("[MegaPanel V14 Cosmic] H = Highlight")
    print("[MegaPanel V14 Cosmic] K = Anti-AFK")

end

local __bootOk, __bootError = xpcall(_MP.initialize, function(err)
    return debug.traceback(tostring(err), 2)
end)

if __bootOk then
    if _MP.bootGui and _MP.bootGui.Parent then
        _MP.bootGui:Destroy()
    end
    print("[MegaPanel] Initialization completed.")
else
    warn("[MegaPanel] INITIALIZATION FAILED:\n" .. tostring(__bootError))
    if _MP.bootLabel and _MP.bootLabel.Parent then
        _MP.bootLabel.Text = "MEGA PANEL ERROR: " .. string.sub(tostring(__bootError), 1, 260)
        _MP.bootLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
        _MP.bootFrame.Size = UDim2.fromOffset(560, 100)
    end
end
