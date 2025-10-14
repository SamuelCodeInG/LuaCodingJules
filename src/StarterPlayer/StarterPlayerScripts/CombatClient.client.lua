--[[
  CombatClient.client.lua
  This script handles all client-side combat logic, including:
  - Capturing player input (M1, abilities).
  - Managing the M1 combo sequence.
  - Communicating with the server to request attacks.
  - Orienting the player to face the camera's direction during attacks.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

-- Local player and character variables
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Modules and Remotes
local AnimationManager = require(ReplicatedStorage.Modules.AnimationManager)
local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)

-- Combat State
local comboCount = 0
local lastAttackTime = 0
local comboResetTime = 1 -- Time in seconds to reset the combo
local isAttacking = false
local attackCooldown = 0.3 -- Cooldown between M1 attacks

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

-- Preload animations for smooth playback
AnimationManager:PreloadAnimations(character)

-- Function to handle the M1 combo
local function onM1Attack()
  if isAttacking or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then
    return
  end

  local now = tick()
  if now - lastAttackTime < attackCooldown then
    return -- Enforce delay between clicks
  end

  -- Reset combo if too much time has passed
  if now - lastAttackTime > comboResetTime then
    comboCount = 0
  end

  isAttacking = true
  comboCount = (comboCount % 5) + 1 -- Cycle through 1 to 5
  lastAttackTime = now

  -- Orient player towards camera direction
  local camera = workspace.CurrentCamera
  local rootPart = character.HumanoidRootPart
  if rootPart and camera then
    local cameraDirection = camera.CFrame.LookVector
    local targetPosition = rootPart.Position + Vector3.new(cameraDirection.X, 0, cameraDirection.Z).Unit * 10
    rootPart.CFrame = CFrame.new(rootPart.Position, targetPosition)
  end

  -- Fire remote to server to validate the attack
  CombatRemotes.M1Attack:FireServer(comboCount)

  -- Play animation locally for responsiveness
  local animTrack = AnimationManager:PlayAnimation(character, "Hit" .. comboCount)

  -- Wait for the animation to finish before allowing another attack
  if animTrack then
    animTrack.Ended:Wait()
  end

  isAttacking = false
end

-- Function to handle ability usage
local function onUseAbility(abilityKey)
  if isAttacking or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then
    return
  end

  local now = tick()
  local abilityName = "Ability" .. string.sub(abilityKey, -1)

  -- Check cooldown
  if now - (lastAbilityUse[abilityName] or 0) < abilityCooldowns[abilityName] then
    print(abilityName .. " is on cooldown.")
    return
  end

  lastAbilityUse[abilityName] = now
  isAttacking = true

  -- Fire remote to server
  CombatRemotes.UseAbility:FireServer(abilityName)

  -- Play animation locally
  local animTrack = AnimationManager:PlayAnimation(character, abilityName)

  if animTrack then
    animTrack.Ended:Wait()
  end

  isAttacking = false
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
    if targetPlayer ~= player then -- Only play for other players
        local targetCharacter = targetPlayer.Character
        if targetCharacter then
            AnimationManager:PlayAnimation(targetCharacter, animationName)
        end
    end
end)

print("CombatClient loaded.")