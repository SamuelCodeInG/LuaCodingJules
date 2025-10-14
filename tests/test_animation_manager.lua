-- tests/test_animation_manager.lua

-- Adjust package path to find project modules
package.path = package.path .. ';./src/ReplicatedStorage/Modules/?.lua'

-- Mock Roblox instance types
_G.Enum = {
    AnimationPriority = {
        Idle = 1,
        Movement = 2,
        Action = 3,
    }
}
local Instance = {
    new = function(className)
        local obj = {
            ClassName = className,
            Name = "",
            AnimationId = "",
            Parent = nil,
            Children = {},
            FindFirstChild = function(self, name)
                for _, child in ipairs(self.Children) do
                    if child.Name == name then
                        return child
                    end
                end
                return nil
            end,
            FindFirstChildOfClass = function(self, className)
                for _, child in ipairs(self.Children) do
                    if child.ClassName == className then
                        return child
                    end
                end
                return nil
            end,
            Destroy = function() end,
        }
        return obj
    end
}

-- Busted test suite
describe("AnimationManager", function()
    local AnimationManager
    local character

    -- Setup before each test
    setup(function()
        AnimationManager = require("AnimationManager")
        _G.Instance = Instance -- Make the mock Instance global for the module to use

        -- Create a mock character with a Humanoid and Animator
        character = Instance.new("Model")
        character.Name = "Character"

        local humanoid = Instance.new("Humanoid")
        humanoid.Name = "Humanoid"
        humanoid.Parent = character
        table.insert(character.Children, humanoid)

        local animator = Instance.new("Animator")
        animator.Name = "Animator"
        animator.Parent = humanoid
        table.insert(humanoid.Children, animator)

        function animator:LoadAnimation(animation)
            return {
                Play = function() end,
                Stop = function() end,
                Ended = {
                    Wait = function() end
                }
            }
        end
    end)

    -- Test case: Preloading animations
    it("should preload all animations", function()
        -- Spy on the Animator's LoadAnimation function
        local animator = character:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
        local spy = spy.on(animator, "LoadAnimation")

        -- Preload the animations
        AnimationManager:PreloadAnimations(character)

        -- Verify that LoadAnimation was called for each animation
        local animationCount = 0
        for _ in pairs(AnimationManager.Animations) do
            animationCount = animationCount + 1
        end
        assert.spy(spy).was.called(animationCount)

        -- Verify that the animations are stored in LoadedAnimations
        for name, _ in pairs(AnimationManager.Animations) do
            assert.is_not_nil(AnimationManager.LoadedAnimations[name])
        end
    end)

    -- Test case: Playing an animation
    it("should play a specified animation", function()
        -- Preload animations first
        AnimationManager:PreloadAnimations(character)

        -- Get a loaded animation track
        local track = AnimationManager.LoadedAnimations["Hit1"]
        local spy = spy.on(track, "Play")

        -- Play the animation
        AnimationManager:PlayAnimation(character, "Hit1")

        -- Verify that the animation's Play method was called
        assert.spy(spy).was.called(1)
    end)

    -- Test case: Stopping an animation
    it("should stop a specified animation", function()
        -- Preload animations
        AnimationManager:PreloadAnimations(character)

        -- Get a loaded animation track and spy on its Stop method
        local track = AnimationManager.LoadedAnimations["Hit1"]
        local stopSpy = spy.on(track, "Stop")

        -- Simulate the animation playing
        track.IsPlaying = true

        -- Stop the animation
        AnimationManager:StopAnimation(character, "Hit1")

        -- Verify that the Stop method was called
        assert.spy(stopSpy).was.called(1)
    end)

    -- Test case: Handle non-existent animation
    it("should warn when trying to play a non-existent animation", function()
        -- Spy on the global `warn` function
        local warnSpy = spy.on(_G, "warn")

        -- Try to play an animation that doesn't exist
        AnimationManager:PlayAnimation(character, "NonExistentAnimation")

        -- Check if `warn` was called with the expected message
        assert.spy(warnSpy).was.called_with("Could not play animation:", "NonExistentAnimation")
    end)
end)