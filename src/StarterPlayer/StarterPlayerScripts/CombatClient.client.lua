--[[
  CombatClient.client.lua
  This script handles all client-side combat logic.
  OPTIMIZATIONS:
  - Non-blocking attacks for fluid combos.
  - Heartbeat-based combo reset for precision.
  - BindableEvent for instant UI updates.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Local player and character variables
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Modules and Remotes
local AnimationManager = require(ReplicatedStorage.Modules.AnimationManager)
local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)

-- Create a BindableEvent for UI communication
local CooldownEvent = Instance.new("BindableEvent")
CooldownEvent.Name = "CooldownEvent"
CooldownEvent.Parent = player:WaitForChild("PlayerGui")

-- Combat State
local comboCount = 0
local lastAttackTime = 0
local comboResetTime = 0.8 -- OPTIMIZATION: Reduced combo reset time for a faster feel
local clientDebounce = false -- OPTIMIZATION: Non-blocking debounce
local attackCooldown = 0.3

-- Ability Cooldowns (in seconds)
local abilityCooldowns = {
  ["Ability1"] = 5,
  ["Ability2"] = 8,
  ["Ability3"] = 12,
  ["Ability4"] = 20,
}
local lastAbilityUse = {
  ["Ability1"] = 0,
  ["Ability2"] = 0,
  ["Ability3"] = 0,
  ["Ability4"] = 0,
}

-- Preload animations
AnimationManager:PreloadAnimations(character)

-- OPTIMIZATION: Heartbeat-based combo reset for precision
RunService.Heartbeat:Connect(function()
    if comboCount > 0 and tick() - lastAttackTime > comboResetTime then
        comboCount = 0
    end
end)

-- Function to handle the M1 combo
local function onM1Attack()
  if clientDebounce or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then
    return
  end

  local now = tick()

  -- Reset combo if too much time has passed
  if now - lastAttackTime > comboResetTime then
    comboCount = 0
  end

  lastAttackTime = now
  comboCount = (comboCount % 5) + 1

  -- Orient player towards camera direction
  local camera = workspace.CurrentCamera
  local rootPart = character.HumanoidRootPart
  if rootPart and camera then
    local cameraDirection = camera.CFrame.LookVector
    local targetPosition = rootPart.Position + Vector3.new(cameraDirection.X, 0, cameraDirection.Z).Unit * 10
    rootPart.CFrame = CFrame.new(rootPart.Position, targetPosition)
  end

  -- Fire remote to server
  CombatRemotes.M1Attack:FireServer(comboCount)

  -- Play animation locally
  local animTrack = AnimationManager:PlayAnimation(character, "Hit" .. comboCount, 0.05)

  -- OPTIMIZATION: Non-blocking debounce
  clientDebounce = true
  task.delay(attackCooldown, function()
      clientDebounce = false
  end)
end

-- Function to handle ability usage
local function onUseAbility(abilityKey)
  if clientDebounce or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then
    return
  end

  local now = tick()
  local abilityName = "Ability" .. string.sub(abilityKey, -1)

  if now - (lastAbilityUse[abilityName] or 0) < abilityCooldowns[abilityName] then
    print(abilityName .. " is on cooldown.")
    return
  end

  lastAbilityUse[abilityName] = now

  -- Fire remote to server
  CombatRemotes.UseAbility:FireServer(abilityName)

  -- Play animation locally
  AnimationManager:PlayAnimation(character, abilityName, 0.1)

  -- Fire event for UI to update
  CooldownEvent:Fire(abilityName, abilityCooldowns[abilityName])

  -- OPTIMIZATION: Non-blocking debounce
  clientDebounce = true
  task.delay(0.5, function() -- A generic ability cooldown
      clientDebounce = false
  end)
end

-- Input handling
UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
  if gameProcessedEvent then return end

  if input.UserInputType == Enum.UserInputType.MouseButton1 then
    onM1Attack()
  elseif input.KeyCode == Enum.KeyCode.One then
    onUseAbility("Ability1")
  elseif input.KeyCode == Enum.KeyCode.Two then
    onUseAbility("Ability2")
  elseif input.KeyCode == Enum.KeyCode.Three then
    onUseAbility("Ability3")
  elseif input.KeyCode == Enum.KeyCode.Four then
    onUseAbility("Ability4")
  end
end)

-- Handle animations for other players
CombatRemotes.PlayAnimation.OnClientEvent:Connect(function(targetPlayer, animationName)
    if targetPlayer ~= player then
        local targetCharacter = targetPlayer.Character
        if targetCharacter then
            AnimationManager:PlayAnimation(targetCharacter, animationName)
        end
    end
end)

print("CombatClient loaded and optimized.")