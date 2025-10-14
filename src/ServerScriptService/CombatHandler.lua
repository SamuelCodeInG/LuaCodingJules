--[[
  CombatHandler.server.lua
  This server-side script validates all combat requests from clients.
  - Validates M1 attacks and ability usage to prevent exploiting.
  - Performs hitbox detection.
  - Applies damage to valid targets.
  - Manages server-side cooldowns.
]]

return function(Players, CombatRemotes, CombatLogic)
    local playerCooldowns = {}

    -- Handle M1 Attack requests
    CombatRemotes.M1Attack.OnServerEvent:Connect(function(player, comboCount)
        local character = player.Character
        if not character or not character:FindFirstChildOfClass("Humanoid") then
            return
        end

        -- Replicate animation to other clients
        CombatRemotes.PlayAnimation:FireAllClients(player, "Hit" .. comboCount)

        -- Perform hitbox check
        local hitboxOrigin = character.HumanoidRootPart.Position + character.HumanoidRootPart.CFrame.LookVector * (CombatLogic.HITBOX_RADIUS / 2)
        local targets = CombatLogic.findValidTargets(Players:GetPlayers(), player, hitboxOrigin)

        for _, target in ipairs(targets) do
            target.Character.Humanoid:TakeDamage(CombatLogic.M1_DAMAGE)
        end
    end)

    -- Handle Ability Use requests
    CombatRemotes.UseAbility.OnServerEvent:Connect(function(player, abilityName)
        local character = player.Character
        if not character or not character:FindFirstChildOfClass("Humanoid") then
            return
        end

        -- Server-side cooldown validation
        local now = tick()
        if CombatLogic.isAbilityOnCooldown(playerCooldowns, player.UserId, abilityName, now) then
            return
        end

        if not playerCooldowns[player.UserId] then playerCooldowns[player.UserId] = {} end
        playerCooldowns[player.UserId][abilityName] = now

        -- Replicate animation
        CombatRemotes.PlayAnimation:FireAllClients(player, abilityName)

        -- Perform hitbox check
        local hitboxOrigin = character.HumanoidRootPart.Position + character.HumanoidRootPart.CFrame.LookVector * (CombatLogic.HITBOX_RADIUS / 2)
        local targets = CombatLogic.findValidTargets(Players:GetPlayers(), player, hitboxOrigin)
        local damage = CombatLogic.ABILITY_DAMAGE[abilityName] or 20

        for _, target in ipairs(targets) do
            target.Character.Humanoid:TakeDamage(damage)
        end
    end)

    Players.PlayerAdded:Connect(function(player)
        playerCooldowns[player.UserId] = {}
    end)

    Players.PlayerRemoving:Connect(function(player)
        playerCooldowns[player.UserId] = nil
    end)

    return true
end