--[[
  AbilityUI.client.lua
  This script creates and manages the polished in-game ability UI.
  POLISH: Redesigned for a modern look with icons, glow effects, and a radial cooldown.
]]

script.Disabled = true

local function InitializeUI()
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local CooldownEvent = playerGui:WaitForChild("CooldownEvent")

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AbilityUI"
    screenGui.Parent = playerGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0.3, 0, 0.12, 0)
    mainFrame.Position = UDim2.new(0.35, 0, 0.88, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Parent = screenGui

    local listLayout = Instance.new("UIListLayout")
    listLayout.FillDirection = Enum.FillDirection.Horizontal
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    listLayout.Padding = UDim.new(0.05, 0)
    listLayout.Parent = mainFrame

    -- Ability data with placeholder icons
    local abilities = {
        {Name = "Ability1", Key = "1", Icon = "rbxassetid://2852522886"},
        {Name = "Ability2", Key = "2", Icon = "rbxassetid://2852522958"},
        {Name = "Ability3", Key = "3", Icon = "rbxassetid://2852523035"},
        {Name = "Ability4", Key = "4", Icon = "rbxassetid://2852523103"},
    }

    for _, abilityInfo in ipairs(abilities) do
        local abilityFrame = Instance.new("Frame")
        abilityFrame.Name = abilityInfo.Name
        abilityFrame.Size = UDim2.new(0.2, 0, 1, 0)
        abilityFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        abilityFrame.BorderSizePixel = 2
        abilityFrame.BorderColor3 = Color3.fromRGB(20, 20, 20)
        abilityFrame.Parent = mainFrame

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0.1, 0)
        corner.Parent = abilityFrame

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(0.7, 0, 0.7, 0)
        icon.Position = UDim2.new(0.15, 0, 0.05, 0)
        icon.Image = abilityInfo.Icon
        icon.BackgroundTransparency = 1
        icon.Parent = abilityFrame

        local keyLabel = Instance.new("TextLabel")
        keyLabel.Size = UDim2.new(1, 0, 0.2, 0)
        keyLabel.Position = UDim2.new(0, 0, 0.8, 0)
        keyLabel.Text = abilityInfo.Key
        keyLabel.Font = Enum.Font.SourceSansSemibold
        keyLabel.TextSize = 18
        keyLabel.TextColor3 = Color3.new(0.8, 0.8, 0.8)
        keyLabel.BackgroundTransparency = 1
        keyLabel.Parent = abilityFrame

        -- Cooldown overlay (radial effect)
        local cooldownOverlay = Instance.new("ImageLabel")
        cooldownOverlay.Name = "CooldownOverlay"
        cooldownOverlay.Size = UDim2.new(1, 0, 1, 0)
        cooldownOverlay.Image = "rbxassetid://5493429223" -- Radial gradient image
        cooldownOverlay.ImageColor3 = Color3.fromRGB(0, 0, 0)
        cooldownOverlay.ImageTransparency = 0.4
        cooldownOverlay.Visible = false
        cooldownOverlay.Parent = icon

        -- "Ready" glow effect
        local readyGlow = Instance.new("ImageLabel")
        readyGlow.Name = "ReadyGlow"
        readyGlow.Size = UDim2.new(1.2, 0, 1.2, 0)
        readyGlow.Position = UDim2.new(-0.1, 0, -0.1, 0)
        readyGlow.Image = "rbxassetid://503342047" -- Glow/flare texture
        readyGlow.ImageColor3 = Color3.fromRGB(255, 255, 100)
        readyGlow.ImageTransparency = 1
        readyGlow.ZIndex = 0
        readyGlow.Parent = icon
    end

    local function startCooldownAnimation(abilityName, duration)
        local abilityFrame = mainFrame:FindFirstChild(abilityName)
        if not abilityFrame then return end

        local cooldownOverlay = abilityFrame.Icon.CooldownOverlay
        local readyGlow = abilityFrame.Icon.ReadyGlow

        cooldownOverlay.Visible = true
        cooldownOverlay.Rotation = 0

        -- Hide "ready" glow
        TweenService:Create(readyGlow, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()

        local tween = TweenService:Create(cooldownOverlay, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Rotation = 360 })
        tween:Play()

        tween.Completed:Connect(function()
            cooldownOverlay.Visible = false
            -- Show "ready" glow
            TweenService:Create(readyGlow, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, -1, true), { ImageTransparency = 0.5 }):Play()
        end)
    end

    CooldownEvent.Event:Connect(startCooldownAnimation)

    print("Polished AbilityUI loaded.")
end

script.GetPropertyChangedSignal("Disabled"):Connect(function()
    if not script.Disabled then
        InitializeUI()
    end
end)