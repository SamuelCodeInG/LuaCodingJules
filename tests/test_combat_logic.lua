-- tests/test_combat_logic.lua

-- Load the mock environment
require("tests.test_bootstrap")

-- Adjust package path to find project modules
package.path = package.path .. ';./src/ServerScriptService/?.lua;./tests/?.lua'

local Vector3Mock = require("mock_vector3")

-- Busted test suite
describe("CombatLogic", function()
    local CombatLogic

    -- Setup before each test
    setup(function()
        CombatLogic = require("CombatLogic")
    end)

    -- Test case: Ability Cooldown
    it("should correctly identify if an ability is on cooldown", function()
        local playerCooldowns = {
            [1] = { -- userId
                ["Ability1"] = 100 -- lastUseTime
            }
        }

        -- Test when ability is on cooldown
        local isOnCooldown = CombatLogic.isAbilityOnCooldown(playerCooldowns, 1, "Ability1", 102)
        assert.is_true(isOnCooldown)

        -- Test when ability is off cooldown
        local isOffCooldown = CombatLogic.isAbilityOnCooldown(playerCooldowns, 1, "Ability1", 106)
        assert.is_false(isOffCooldown)

        -- Test for a player with no cooldowns
        local noCooldowns = CombatLogic.isAbilityOnCooldown(playerCooldowns, 2, "Ability1", 100)
        assert.is_false(noCooldowns)
    end)

    -- Test case: Hitbox Detection
    it("should find valid targets within the hitbox", function()
        -- Mock players and their characters
        local attacker = {
            Name = "Attacker",
            Character = {
                HumanoidRootPart = {
                    Position = Vector3Mock.new(0, 0, 0),
                    CFrame = { LookVector = Vector3Mock.new(0, 0, 1) }
                },
                FindFirstChildOfClass = function() return { Health = 100 } end,
                FindFirstChild = function() return { Position = Vector3Mock.new(0, 0, 0) } end
            }
        }
        local targetInFront = {
            Name = "TargetInFront",
            Character = {
                HumanoidRootPart = { Position = Vector3Mock.new(0, 0, 3) },
                FindFirstChildOfClass = function() return { Health = 100 } end,
                FindFirstChild = function() return { Position = Vector3Mock.new(0, 0, 3) } end
            }
        }
        local targetTooFar = {
            Name = "TargetTooFar",
            Character = {
                HumanoidRootPart = { Position = Vector3Mock.new(0, 0, 10) },
                FindFirstChildOfClass = function() return { Health = 100 } end,
                FindFirstChild = function() return { Position = Vector3Mock.new(0, 0, 10) } end
            }
        }

        local players = { attacker, targetInFront, targetTooFar }
        local hitboxOrigin = attacker.Character.HumanoidRootPart.Position + attacker.Character.HumanoidRootPart.CFrame.LookVector * (CombatLogic.HITBOX_RADIUS / 2)

        local validTargets = CombatLogic.findValidTargets(players, attacker, hitboxOrigin)

        assert.are.same({ targetInFront }, validTargets)
    end)
end)