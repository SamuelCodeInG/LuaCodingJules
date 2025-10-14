--[[
  AnimationManager
  This client-side module handles loading, playing, and managing all combat-related animations.
  It ensures animations are preloaded to avoid stuttering during combat.
]]

local AnimationManager = {}

-- Animation IDs are centralized here for easy management.
AnimationManager.Animations = {
  -- Basic Movement
  ["CombatIdle"] = 104638424244471,
  ["CombatWalk"] = 107247241287270,
  ["CombatIdle2"] = 124583857569058, -- A secondary idle for variety
  ["Block"] = 83853738727777,

  -- M1 Combo (5 hits)
  ["Hit1"] = 127328581868284,
  ["Hit2"] = 92495005576588,
  ["Hit3"] = 126497578245805,
  ["Hit4"] = 124440069226805,
  ["Hit5"] = 136496730239597,

  -- M2 / Heavy Attack
  ["M2"] = 127441592164998,

  -- Abilities (placeholders, assuming they exist)
  ["Ability1"] = 0, -- Replace with actual ID
  ["Ability2"] = 0, -- Replace with actual ID
  ["Ability3"] = 0, -- Replace with actual ID
  ["Ability4"] = 0, -- Replace with actual ID
}

AnimationManager.LoadedAnimations = {}

-- Preloads all animations to prevent delays during gameplay.
function AnimationManager:PreloadAnimations(character)
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  if not humanoid then return end

  for name, id in pairs(self.Animations) do
    if not self.LoadedAnimations[name] then
      local animation = Instance.new("Animation")
      animation.Name = name
      animation.AnimationId = "rbxassetid://" .. id

      -- Load the animation onto the humanoid's Animator
      local animator = humanoid:FindFirstChildOfClass("Animator")
      if animator then
        local track = animator:LoadAnimation(animation)
        self.LoadedAnimations[name] = track
      end

      -- Clean up the temporary animation instance
      animation:Destroy()
    end
  end
  print("All combat animations preloaded.")
end

-- Plays a specific animation by name.
function AnimationManager:PlayAnimation(character, animationName)
  local humanoid = character:FindFirstChildOfClass("Humanoid")
  if not humanoid or not self.LoadedAnimations[animationName] then
    warn("Could not play animation:", animationName)
    return
  end

  local track = self.LoadedAnimations[animationName]
  track:Play()

  return track
end

-- Stops a specific animation by name.
function AnimationManager:StopAnimation(character, animationName)
    if not self.LoadedAnimations[animationName] then
        warn("Could not stop animation:", animationName)
        return
    end

    local track = self.LoadedAnimations[animationName]
    if track.IsPlaying then
        track:Stop()
    end
end

return AnimationManager