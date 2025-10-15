--[[
  CombatLogic.lua
  This module contains the pure, testable logic for the combat system.
  POLISH: Refactored to use the centralized Settings module.
]]

local Settings = require(game:GetService("ReplicatedStorage").Modules.Settings)

local CombatLogic = {}
CombatLogic.HITBOX_RADIUS = Settings.Combat.HITBOX_RADIUS
CombatLogic.M1_DAMAGE = Settings.Combat.M1_DAMAGE
CombatLogic.ABILITY_DAMAGE = Settings.Combat.ABILITY_DAMAGE
CombatLogic.ABILITY_COOLDOWNS = Settings.Combat.ABILITY_COOLDOWNS

-- Checks if an ability is on cooldown
function CombatLogic.isAbilityOnCooldown(playerCooldowns, userId, abilityName, currentTime)
    local userCooldowns = playerCooldowns[userId]
    if not userCooldowns then
        return false
    end

    local lastUseTime = userCooldowns[abilityName] or 0
    local cooldown = CombatLogic.ABILITY_COOLDOWNS[abilityName] or 5

    return (currentTime - lastUseTime) < cooldown
end

-- Returns a list of valid targets within a hitbox, respecting the debounce table.
function CombatLogic.findValidTargets(players, attackerPlayer, hitboxOrigin, hitDebounce)
    local validTargets = {}
    local attackerDebounce = hitDebounce and hitDebounce[attackerPlayer]

    for _, otherPlayer in ipairs(players) do
        -- Check if the player is not the attacker and has not already been hit by this attack
        if otherPlayer ~= attackerPlayer and (not attackerDebounce or not attackerDebounce[otherPlayer]) then
            local otherCharacter = otherPlayer.Character
            local otherHumanoid = otherCharacter and otherCharacter:FindFirstChildOfClass("Humanoid")
            local otherRootPart = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")

            if otherHumanoid and otherRootPart and otherHumanoid.Health > 0 then
                if (otherRootPart.Position - hitboxOrigin):Magnitude() <= CombatLogic.HITBOX_RADIUS then
                    table.insert(validTargets, otherPlayer)
                end
            end
        end
    end
    return validTargets
end

return CombatLogic