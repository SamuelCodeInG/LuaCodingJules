--[[
  CharacterSelection.client.lua
  This script creates and manages the polished character selection UI.
  POLISH: Redesigned for a professional, horizontal layout with interactive feedback.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)

-- Main ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CharacterSelection"
screenGui.Parent = playerGui

-- Background blur for focus
local blur = Instance.new("BlurEffect")
blur.Size = 12
blur.Parent = game.Lighting

-- Main container frame
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0.8, 0, 0.5, 0)
mainFrame.Position = UDim2.new(0.1, 0, 0.25, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
mainFrame.BackgroundTransparency = 0.4
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0.2, 0)
titleLabel.Text = "SELECT YOUR HERO"
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 36
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.BackgroundTransparency = 1
titleLabel.Parent = mainFrame

-- Horizontal layout for character cards
local characterContainer = Instance.new("Frame")
characterContainer.Size = UDim2.new(1, 0, 0.8, 0)
characterContainer.Position = UDim2.new(0, 0, 0.2, 0)
characterContainer.BackgroundTransparency = 1
characterContainer.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.FillDirection = Enum.FillDirection.Horizontal
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
listLayout.Padding = UDim.new(0.02, 0)
listLayout.Parent = characterContainer

-- Character data with placeholder image IDs
local characters = {
    { Name = "Knight", Icon = "rbxassetid://123456789" },
    { Name = "Mage",   Icon = "rbxassetid://987654321" },
    { Name = "Rogue",  Icon = "rbxassetid://112233445" },
    { Name = "Archer", Icon = "rbxassetid://554433221" },
}

-- Create a card for each character
for _, charInfo in ipairs(characters) do
    local card = Instance.new("Frame")
    card.Name = charInfo.Name
    card.Size = UDim2.new(0.22, 0, 0.8, 0)
    card.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    card.BorderSizePixel = 1
    card.BorderColor3 = Color3.fromRGB(150, 150, 150)
    card.Parent = characterContainer

    local charName = Instance.new("TextLabel")
    charName.Size = UDim2.new(1, 0, 0.2, 0)
    charName.Position = UDim2.new(0, 0, 0.8, 0)
    charName.Text = charInfo.Name
    charName.Font = Enum.Font.SourceSans
    charName.TextSize = 22
    charName.TextColor3 = Color3.new(1, 1, 1)
    charName.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    charName.Parent = card

    local charIcon = Instance.new("ImageLabel")
    charIcon.Size = UDim2.new(0.8, 0, 0.6, 0)
    charIcon.Position = UDim2.new(0.1, 0, 0.1, 0)
    charIcon.Image = charInfo.Icon
    charIcon.BackgroundTransparency = 1
    charIcon.Parent = card

    local selectButton = Instance.new("TextButton")
    selectButton.Name = "SelectButton"
    selectButton.Size = UDim2.new(1, 0, 1, 0)
    selectButton.Text = ""
    selectButton.BackgroundTransparency = 1
    selectButton.Parent = card

    -- Hover effects for polish
    selectButton.MouseEnter:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(85, 85, 85) }):Play()
    end)
    selectButton.MouseLeave:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(55, 55, 55) }):Play()
    end)

    -- Selection logic
    selectButton.MouseButton1Click:Connect(function()
        -- Fire the remote event to the server
        CombatRemotes.SelectCharacter:FireServer(charInfo.Name)

        -- Clean up the UI
        blur:Destroy()
        screenGui:Destroy()
    end)
end

print("Polished CharacterSelection UI created.")