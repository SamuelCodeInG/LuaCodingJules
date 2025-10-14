--[[
  AbilityUI.client.lua
  This script creates and manages the simple UI for ability cooldowns.
]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Create the ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AbilityUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Create a container for the ability frames
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0.4, 0, 0.1, 0)
mainFrame.Position = UDim2.new(0.3, 0, 0.85, 0)
mainFrame.BackgroundColor3 = Color3.new(1, 1, 1)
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
    {Name = "Ability1", Key = "1", Cooldown = 5},
    {Name = "Ability2", Key = "2", Cooldown = 8},
    {Name = "Ability3", Key = "3", Cooldown = 12},
    {Name = "Ability4", Key = "4", Cooldown = 20},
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
    keyLabel.Size = UDim2.new(1, 0, 0.5, 0)
    keyLabel.Position = UDim2.new(0, 0, 0, 0)
    keyLabel.Text = abilityInfo.Key
    keyLabel.TextColor3 = Color3.new(1, 1, 1)
    keyLabel.Font = Enum.Font.SourceSansBold
    keyLabel.TextSize = 24
    keyLabel.BackgroundColor3 = Color3.new(1,1,1)
    keyLabel.BackgroundTransparency = 1
    keyLabel.Parent = abilityFrame

    local cooldownLabel = Instance.new("TextLabel")
    cooldownLabel.Name = "CooldownLabel"
    cooldownLabel.Size = UDim2.new(1, 0, 1, 0)
    cooldownLabel.Position = UDim2.new(0, 0, 0, 0)
    cooldownLabel.Text = ""
    cooldownLabel.TextColor3 = Color3.new(1, 1, 1)
    cooldownLabel.Font = Enum.Font.SourceSansBold
    cooldownLabel.TextSize = 30
    cooldownLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    cooldownLabel.BackgroundTransparency = 0.5
    cooldownLabel.Visible = false
    cooldownLabel.Parent = abilityFrame
end

-- Dummy function to trigger cooldown display (replace with actual event)
local function startCooldown(abilityName, duration)
    local abilityFrame = mainFrame:FindFirstChild(abilityName)
    if not abilityFrame then return end

    local cooldownLabel = abilityFrame.CooldownLabel
    cooldownLabel.Visible = true

    for i = duration, 0, -1 do
        cooldownLabel.Text = tostring(i)
        wait(1)
    end

    cooldownLabel.Visible = false
end

-- Example of how to trigger the cooldown UI
-- In a real scenario, you would call this from your CombatClient
-- after a successful ability use.
-- For demonstration:
-- wait(3)
-- startCooldown("Ability1", 5)
-- wait(5)
-- startCooldown("Ability3", 12)

print("AbilityUI loaded.")