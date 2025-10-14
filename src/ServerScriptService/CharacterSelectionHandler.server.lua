--[[
  CharacterSelectionHandler.server.lua
  This server-side script handles the character selection logic.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)

CombatRemotes.SelectCharacter.OnServerEvent:Connect(function(player, characterName)
    print(player.Name .. " selected " .. characterName)

    -- Enable the client-side combat and UI scripts
    local playerGui = player:WaitForChild("PlayerGui")
    local combatClient = player.PlayerScripts:WaitForChild("CombatClient.client")
    local abilityUI = playerGui:WaitForChild("AbilityUI"):FindFirstChild("AbilityUI.client")

    combatClient.Disabled = false
    if abilityUI then
        abilityUI.Disabled = false
    end

    -- Apply character-specific attributes (placeholder)
    -- For example, you could change the player's appearance, stats, etc.

    -- Hide the character selection UI
    local characterSelectionUI = playerGui:FindFirstChild("CharacterSelection")
    if characterSelectionUI then
        characterSelectionUI:Destroy()
    end
end)