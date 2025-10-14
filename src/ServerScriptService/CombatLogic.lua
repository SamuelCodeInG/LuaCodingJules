--[[
  CombatLogic.lua
  This module contains the pure, testable logic for the combat system.
  OPTIMIZATION: Added hitDebounce check to findValidTargets.
]]

local CombatLogic = {}

-- Configuration
CombatLogic.HITBOX_RADIUS = 5
CombatLogic.M1_DAMAGE = 10
CombatLogic.ABILITY_DAMAGE = {
  ["Ability1"] = 20,
  ["Ability2"] = 25,
  ["Ability3"] = 30,
  ["Ability4"] = 40,
}
CombatLogic.ABILITY_COOLDOWNS = {
  ["Ability1"] = 5,
  ["Ability2"] = 8,
  ["Ability3"] = 12,
  ["Ability4"] = 20,
}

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