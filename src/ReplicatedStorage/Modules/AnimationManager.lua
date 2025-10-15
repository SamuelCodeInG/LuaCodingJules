--[[
  AnimationManager.lua
  This client-side module handles loading, playing, and managing all combat-related animations.
  POLISH: Refactored to use the centralized Settings module.
]]

local Settings = require(game:GetService("ReplicatedStorage").Modules.Settings)

local AnimationManager = {}
AnimationManager.Animations = Settings.Animations
AnimationManager.LoadedAnimations = {}

function AnimationManager:PreloadAnimations(character)
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  if not humanoid then return end

  local animator = humanoid:FindFirstChildOfClass("Animator")
  if not animator then return end

  for name, data in pairs(self.Animations) do
    if not self.LoadedAnimations[name] then
      local animation = Instance.new("Animation")
      animation.Name = name
      animation.AnimationId = "rbxassetid://" .. data.Id

      local track = animator:LoadAnimation(animation)
      track.Priority = data.Priority
      self.LoadedAnimations[name] = track

      animation:Destroy()
    end
  end
  print("All combat animations preloaded.")
end

function AnimationManager:PlayAnimation(character, animationName)
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  if not humanoid or not self.LoadedAnimations[animationName] then
    warn("Could not play animation:", animationName)
    return
  end

  local track = self.LoadedAnimations[animationName]
  local animationData = self.Animations[animationName]

  track:Play(animationData.FadeTime or 0.1)

  return track
end

function AnimationManager:StopAnimation(character, animationName)
    if not self.LoadedAnimations[animationName] then
        warn("Could not stop animation:", animationName)
        return
    end

    local track = self.LoadedAnimations[animationName]
    if track.IsPlaying then
        local animationData = self.Animations[animationName]
        track:Stop(animationData.FadeTime or 0.1)
    end
end

return AnimationManager