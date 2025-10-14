--[[
  CombatHandler.server.lua
  This server-side script validates all combat requests from clients.
  OPTIMIZATIONS:
  - Non-yielding hitbox checks with task.delay.
  - Server-side hit debounce to prevent multi-hits.
]]

return function(Players, CombatRemotes, CombatLogic)
    local playerCooldowns = {}
    local hitDebounce = {} -- OPTIMIZATION: Prevents single attack from hitting multiple times

    -- Handle M1 Attack requests
    CombatRemotes.M1Attack.OnServerEvent:Connect(function(player, comboCount)
        local character = player.Character
        if not character or not character:FindFirstChildOfClass("Humanoid") then
            return
        end

        -- Replicate animation to other clients
        CombatRemotes.PlayAnimation:FireAllClients(player, "Hit" .. comboCount)

        -- OPTIMIZATION: Use task.delay for a non-yielding hitbox check
        task.delay(0.15, function()
            local hitboxOrigin = character.HumanoidRootPart.Position + character.HumanoidRootPart.CFrame.LookVector * (CombatLogic.HITBOX_RADIUS / 2)
            local targets = CombatLogic.findValidTargets(Players:GetPlayers(), player, hitboxOrigin, hitDebounce)

            for _, target in ipairs(targets) do
                target.Character.Humanoid:TakeDamage(CombatLogic.M1_DAMAGE)
                -- Add target to debounce table
                if not hitDebounce[player] then hitDebounce[player] = {} end
                hitDebounce[player][target] = true
            end

            -- Clear the debounce table after the attack resolves
            task.delay(0.3, function()
                hitDebounce[player] = nil
            end)
        end)
    end)

    -- Handle Ability Use requests
    CombatRemotes.UseAbility.OnServerEvent:Connect(function(player, abilityName)
        local character = player.Character
        if not character or not character:FindFirstChildOfClass("Humanoid") then
            return
        end

        local now = tick()
        if CombatLogic.isAbilityOnCooldown(playerCooldowns, player.UserId, abilityName, now) then
            return
        end

        if not playerCooldowns[player.UserId] then playerCooldowns[player.UserId] = {} end
        playerCooldowns[player.UserId][abilityName] = now

        CombatRemotes.PlayAnimation:FireAllClients(player, abilityName)

        task.delay(0.2, function()
            local hitboxOrigin = character.HumanoidRootPart.Position + character.HumanoidRootPart.CFrame.LookVector * (CombatLogic.HITBOX_RADIUS / 2)
            local targets = CombatLogic.findValidTargets(Players:GetPlayers(), player, hitboxOrigin, hitDebounce)
            local damage = CombatLogic.ABILITY_DAMAGE[abilityName] or 20

            for _, target in ipairs(targets) do
                target.Character.Humanoid:TakeDamage(damage)
                if not hitDebounce[player] then hitDebounce[player] = {} end
                hitDebounce[player][target] = true
            end

            task.delay(0.4, function()
                hitDebounce[player] = nil
            end)
        end)
    end)

    Players.PlayerAdded:Connect(function(player)
        playerCooldowns[player.UserId] = {}
    end)

    Players.PlayerRemoving:Connect(function(player)
        playerCooldowns[player.UserId] = nil
        hitDebounce[player] = nil -- Clean up debounce table
    end)

    return true
end