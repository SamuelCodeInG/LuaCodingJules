--[[
  CharacterSelection.client.lua
  This script creates and manages the character selection UI.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)

-- Create the ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CharacterSelection"
screenGui.Parent = playerGui

-- Main frame for the selection UI
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0.3, 0, 0.4, 0)
mainFrame.Position = UDim2.new(0.35, 0, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(200, 200, 200)
mainFrame.Parent = screenGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0.2, 0)
titleLabel.Text = "Choose Your Character"
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 24
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
titleLabel.Parent = mainFrame

-- Dropdown button
local dropdownButton = Instance.new("TextButton")
dropdownButton.Size = UDim2.new(0.8, 0, 0.15, 0)
dropdownButton.Position = UDim2.new(0.1, 0, 0.3, 0)
dropdownButton.Text = "Select a Character..."
dropdownButton.Font = Enum.Font.SourceSans
dropdownButton.TextSize = 18
dropdownButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
dropdownButton.TextColor3 = Color3.new(1, 1, 1)
dropdownButton.Parent = mainFrame

-- Frame to hold the character options
local optionsFrame = Instance.new("Frame")
optionsFrame.Size = UDim2.new(0.8, 0, 0.4, 0)
optionsFrame.Position = UDim2.new(0.1, 0, 0.45, 0)
optionsFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
optionsFrame.BorderSizePixel = 1
optionsFrame.BorderColor3 = Color3.fromRGB(150, 150, 150)
optionsFrame.Visible = false -- Initially hidden
optionsFrame.Parent = mainFrame

local optionsLayout = Instance.new("UIListLayout")
optionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
optionsLayout.Parent = optionsFrame

-- Character data
local characters = {
    {Name = "Knight"},
    {Name = "Mage"},
    {Name = "Rogue"},
    {Name = "Archer"},
}

-- Create buttons for each character
for i, charInfo in ipairs(characters) do
    local charButton = Instance.new("TextButton")
    charButton.Name = charInfo.Name
    charButton.Size = UDim2.new(1, 0, 0.25, 0)
    charButton.Text = charInfo.Name
    charButton.Font = Enum.Font.SourceSans
    charButton.TextSize = 16
    charButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    charButton.TextColor3 = Color3.new(1, 1, 1)
    charButton.LayoutOrder = i
    charButton.Parent = optionsFrame

    charButton.MouseButton1Click:Connect(function()
        CombatRemotes.SelectCharacter:FireServer(charInfo.Name)
        screenGui:Destroy()
    end)
end

-- Toggle dropdown visibility
dropdownButton.MouseButton1Click:Connect(function()
    optionsFrame.Visible = not optionsFrame.Visible
end)

print("CharacterSelection UI created.")