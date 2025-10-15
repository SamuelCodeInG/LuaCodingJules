--[[
  CombatClient.client.lua
  This script handles all client-side combat logic.
  POLISH: Refactored to use the centralized Settings module.
]]

script.Disabled = true

local function InitializeCombat()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")

    local player = Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")

    local AnimationManager = require(ReplicatedStorage.Modules.AnimationManager)
    local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)
    local Settings = require(ReplicatedStorage.Modules.Settings)

    local CooldownEvent = Instance.new("BindableEvent")
    CooldownEvent.Name = "CooldownEvent"
    CooldownEvent.Parent = player:WaitForChild("PlayerGui")

    local comboCount = 0
    local lastAttackTime = 0
    local clientDebounce = false

    local lastAbilityUse = {
        ["Ability1"] = 0,
        ["Ability2"] = 0,
        ["Ability3"] = 0,
        ["Ability4"] = 0,
    }

    local ABILITY_COOLDOWNS = Settings.Combat.ABILITY_COOLDOWNS

    -- Heartbeat-based combo reset
    RunService.Heartbeat:Connect(function()
        if comboCount > 0 and tick() - lastAttackTime > 0.8 then
            comboCount = 0
        end
    end)

    -- M1 Attack
    local function onM1Attack()
        if clientDebounce or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then return end

        local now = tick()
        if now - lastAttackTime > 0.8 then
            comboCount = 0
        end

        lastAttackTime = now
        comboCount = (comboCount % 5) + 1

        local camera = workspace.CurrentCamera
        local rootPart = character.HumanoidRootPart
        if rootPart and camera then
            local cameraDirection = camera.CFrame.LookVector
            local targetPosition = rootPart.Position + Vector3.new(cameraDirection.X, 0, cameraDirection.Z).Unit * 10
            rootPart.CFrame = CFrame.new(rootPart.Position, targetPosition)
        end

        CombatRemotes.M1Attack:FireServer(comboCount)
        AnimationManager:PlayAnimation(character, "Hit" .. comboCount)

        clientDebounce = true
        task.delay(0.3, function() clientDebounce = false end)
    end

    -- Ability Use
    local function onUseAbility(abilityKey)
        if clientDebounce or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then return end

        local abilityName = "Ability" .. string.sub(abilityKey, -1)
        local now = tick()

        if now - (lastAbilityUse[abilityName] or 0) < ABILITY_COOLDOWNS[abilityName] then
            print(abilityName .. " is on cooldown.")
            return
        end

        lastAbilityUse[abilityName] = now

        CombatRemotes.UseAbility:FireServer(abilityName)
        AnimationManager:PlayAnimation(character, abilityName)
        CooldownEvent:Fire(abilityName, ABILITY_COOLDOWNS[abilityName])

        clientDebounce = true
        task.delay(0.5, function() clientDebounce = false end)
    end

    -- Input handling
    UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
        if gameProcessedEvent then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then onM1Attack()
        elseif input.KeyCode == Enum.KeyCode.One then onUseAbility("Ability1")
        elseif input.KeyCode == Enum.KeyCode.Two then onUseAbility("Ability2")
        elseif input.KeyCode == Enum.KeyCode.Three then onUseAbility("Ability3")
        elseif input.KeyCode == Enum.KeyCode.Four then onUseAbility("Ability4")
        end
    end)

    -- Animation replication
    CombatRemotes.PlayAnimation.OnClientEvent:Connect(function(targetPlayer, animationName)
        if targetPlayer ~= player then
            local targetCharacter = targetPlayer.Character
            if targetCharacter then AnimationManager:PlayAnimation(targetCharacter, animationName) end
        end
    end)

    print("CombatClient loaded and optimized.")
end

-- Wait for the server to enable the script
script.GetPropertyChangedSignal("Disabled"):Connect(function()
    if not script.Disabled then
        InitializeCombat()
    end
end)