--[[
  CombatRemotes
  This module centralizes all RemoteEvents and RemoteFunctions for combat.
  This makes it easy to find and manage network communication.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create a folder to hold the remotes if it doesn't exist
local remotesFolder = ReplicatedStorage:FindFirstChild("CombatRemotesFolder")
if not remotesFolder then
  remotesFolder = Instance.new("Folder")
  remotesFolder.Name = "CombatRemotesFolder"
  remotesFolder.Parent = ReplicatedStorage
end

-- Define the remotes
local CombatRemotes = {
  -- Client -> Server: Player requests to perform an M1 attack
  M1Attack = Instance.new("RemoteEvent", remotesFolder),

  -- Client -> Server: Player requests to use an ability
  UseAbility = Instance.new("RemoteEvent", remotesFolder),

  -- Server -> Client: Replicates animation to other clients
  PlayAnimation = Instance.new("RemoteEvent", remotesFolder),

  -- Client -> Server: Player selects a character
  SelectCharacter = Instance.new("RemoteEvent", remotesFolder),
}

-- Set names for easier debugging
CombatRemotes.M1Attack.Name = "M1Attack"
CombatRemotes.UseAbility.Name = "UseAbility"
CombatRemotes.PlayAnimation.Name = "PlayAnimation"
CombatRemotes.SelectCharacter.Name = "SelectCharacter"

return CombatRemotes