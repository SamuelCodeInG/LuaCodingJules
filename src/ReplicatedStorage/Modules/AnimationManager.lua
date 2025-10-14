--[[
  AnimationManager
  This client-side module handles loading, playing, and managing all combat-related animations.
  It ensures animations are preloaded to avoid stuttering during combat.
]]

local AnimationManager = {}

-- Animation IDs are centralized here for easy management.
-- OPTIMIZATION: Added AnimationPriority to ensure attacks play over movement.
AnimationManager.Animations = {
  -- Basic Movement (Lowest priority)
  ["CombatIdle"] = { Id = 104638424244471, Priority = Enum.AnimationPriority.Idle },
  ["CombatWalk"] = { Id = 107247241287270, Priority = Enum.AnimationPriority.Movement },

  -- Attacks (Higher priority to override movement)
  ["Block"] = { Id = 83853738727777, Priority = Enum.AnimationPriority.Action },
  ["Hit1"] = { Id = 127328581868284, Priority = Enum.AnimationPriority.Action },
  ["Hit2"] = { Id = 92495005576588, Priority = Enum.AnimationPriority.Action },
  ["Hit3"] = { Id = 126497578245805, Priority = Enum.AnimationPriority.Action },
  ["Hit4"] = { Id = 124440069226805, Priority = Enum.AnimationPriority.Action },
  ["Hit5"] = { Id = 136496730239597, Priority = Enum.AnimationPriority.Action },
  ["M2"] = { Id = 127441592164998, Priority = Enum.AnimationPriority.Action },

  -- Abilities (Highest priority)
  ["Ability1"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.1 },
  ["Ability2"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.1 },
  ["Ability3"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.1 },
  ["Ability4"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.1 },
}

AnimationManager.LoadedAnimations = {}

-- Preloads all animations to prevent delays during gameplay.
function AnimationManager:PreloadAnimations(character)
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  if not humanoid then return end

  for name, data in pairs(self.Animations) do
    if not self.LoadedAnimations[name] then
      local animation = Instance.new("Animation")
      animation.Name = name
      animation.AnimationId = "rbxassetid://" .. data.Id

      local animator = humanoid:FindFirstChildOfClass("Animator")
      if animator then
        local track = animator:LoadAnimation(animation)
        track.Priority = data.Priority
        self.LoadedAnimations[name] = track
      end

      animation:Destroy()
    end
  end
  print("All combat animations preloaded.")
end

-- Plays a specific animation by name with optional fade time.
-- OPTIMIZATION: Added fadeTime parameter for smooth blending.
function AnimationManager:PlayAnimation(character, animationName, fadeTime)
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  if not humanoid or not self.LoadedAnimations[animationName] then
    warn("Could not play animation:", animationName)
    return
  end

  local track = self.LoadedAnimations[animationName]
  local animationData = self.Animations[animationName]

  -- Use provided fadeTime, fallback to animation data, or default to 0.1
  local finalFadeTime = fadeTime or (animationData and animationData.FadeTime) or 0.1

  track:Play(finalFadeTime)

  return track
end

-- Stops a specific animation by name.
function AnimationManager:StopAnimation(character, animationName, fadeTime)
    if not self.LoadedAnimations[animationName] then
        warn("Could not stop animation:", animationName)
        return
    end

    local track = self.LoadedAnimations[animationName]
    if track.IsPlaying then
        track:Stop(fadeTime or 0.1)
    end
end

return AnimationManager