--[[
  AbilityUI.client.lua
  This script creates and manages the UI for ability cooldowns.
  It is disabled by default and enabled by the server upon character selection.
]]

script.Disabled = true

local function InitializeUI()
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    -- Wait for the CooldownEvent to be created by CombatClient
    local CooldownEvent = playerGui:WaitForChild("CooldownEvent")

    -- Create the ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AbilityUI"
    screenGui.Parent = playerGui

    -- Main container for ability frames
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0.4, 0, 0.1, 0)
    mainFrame.Position = UDim2.new(0.3, 0, 0.85, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Parent = screenGui

    local abilityContainer = Instance.new("UIListLayout")
    abilityContainer.FillDirection = Enum.FillDirection.Horizontal
    abilityContainer.HorizontalAlignment = Enum.HorizontalAlignment.Center
    abilityContainer.VerticalAlignment = Enum.VerticalAlignment.Center
    abilityContainer.SortOrder = Enum.SortOrder.LayoutOrder
    abilityContainer.Padding = UDim.new(0.05, 0)
    abilityContainer.Parent = mainFrame

    -- Ability data
    local abilities = {
        {Name = "Ability1", Key = "1"},
        {Name = "Ability2", Key = "2"},
        {Name = "Ability3", Key = "3"},
        {Name = "Ability4", Key = "4"},
    }

    -- Create UI elements for each ability
    for i, abilityInfo in ipairs(abilities) do
        local abilityFrame = Instance.new("Frame")
        abilityFrame.Name = abilityInfo.Name
        abilityFrame.Size = UDim2.new(0.2, 0, 0.8, 0)
        abilityFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        abilityFrame.BorderSizePixel = 2
        abilityFrame.BorderColor3 = Color3.fromRGB(200, 200, 200)
        abilityFrame.LayoutOrder = i
        abilityFrame.Parent = mainFrame

        local keyLabel = Instance.new("TextLabel")
        keyLabel.Size = UDim2.new(1, 0, 1, 0)
        keyLabel.Text = abilityInfo.Key
        keyLabel.TextColor3 = Color3.new(1, 1, 1)
        keyLabel.Font = Enum.Font.SourceSansBold
        keyLabel.TextSize = 28
        keyLabel.BackgroundTransparency = 1
        keyLabel.Parent = abilityFrame

        -- OPTIMIZATION: Use a frame for the cooldown overlay
        local cooldownOverlay = Instance.new("Frame")
        cooldownOverlay.Name = "CooldownOverlay"
        cooldownOverlay.Size = UDim2.new(1, 0, 1, 0)
        cooldownOverlay.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        cooldownOverlay.BackgroundTransparency = 0.6
        cooldownOverlay.Visible = false
        cooldownOverlay.Parent = abilityFrame
    end

    -- Function to trigger the smooth cooldown animation
    local function startCooldownAnimation(abilityName, duration)
        local abilityFrame = mainFrame:FindFirstChild(abilityName)
        if not abilityFrame then return end

        local cooldownOverlay = abilityFrame.CooldownOverlay
        cooldownOverlay.Visible = true
        cooldownOverlay.Size = UDim2.new(1, 0, 1, 0) -- Reset size

        -- Tween the overlay's size from full to empty
        local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
        local tween = TweenService:Create(cooldownOverlay, tweenInfo, {Size = UDim2.new(1, 0, 0, 0)})
        tween:Play()

        tween.Completed:Connect(function()
            cooldownOverlay.Visible = false
        end)
    end

    -- Listen for the cooldown event from the combat script
    CooldownEvent.Event:Connect(startCooldownAnimation)

    print("AbilityUI loaded and optimized.")
end

-- Wait for the server to enable the script
script.GetPropertyChangedSignal("Disabled"):Connect(function()
    if not script.Disabled then
        InitializeUI()
    end
end)