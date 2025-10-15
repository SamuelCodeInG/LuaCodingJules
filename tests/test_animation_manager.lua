-- tests/test_animation_manager.lua

-- Load the mock environment
require("tests.test_bootstrap")

-- Adjust package path to find project modules
package.path = package.path .. ';./src/ReplicatedStorage/Modules/?.lua'

-- Busted test suite
describe("AnimationManager", function()
    local AnimationManager
    local character

    -- Setup before each test
    setup(function()
        AnimationManager = require("AnimationManager")

        -- Create a mock character with a Humanoid and Animator
        character = _G.Instance.new("Model")
        character.Name = "Character"
        character.Children = {}

        local humanoid = _G.Instance.new("Humanoid")
        humanoid.Name = "Humanoid"
        humanoid.Parent = character
        humanoid.Children = {}
        table.insert(character.Children, humanoid)

        local animator = _G.Instance.new("Animator")
        animator.Name = "Animator"
        animator.Parent = humanoid
        table.insert(humanoid.Children, animator)

        character.FindFirstChildOfClass = function(self, className)
            for _, child in ipairs(self.Children) do
                if child.ClassName == className then
                    return child
                end
            end
            return nil
        end

        humanoid.FindFirstChildOfClass = function(self, className)
            for _, child in ipairs(self.Children) do
                if child.ClassName == className then
                    return child
                end
            end
            return nil
        end

        function animator:LoadAnimation(animation)
            animation.Destroy = function() end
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