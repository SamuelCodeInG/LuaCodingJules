--[[
  Settings.lua
  This module centralizes all configurable game settings for easy management.
  POLISH: Created to make the project easier to manage and tweak.
]]

local Settings = {}

-- Animation settings
Settings.Animations = {
  -- Basic Movement
  ["CombatIdle"] = { Id = 104638424244471, Priority = Enum.AnimationPriority.Idle, FadeTime = 0.3 },
  ["CombatWalk"] = { Id = 107247241287270, Priority = Enum.AnimationPriority.Movement, FadeTime = 0.2 },

  -- Attacks
  ["Block"] = { Id = 83853738727777, Priority = Enum.AnimationPriority.Action, FadeTime = 0.1 },
  ["Hit1"] = { Id = 127328581868284, Priority = Enum.AnimationPriority.Action, FadeTime = 0.05 },
  ["Hit2"] = { Id = 92495005576588, Priority = Enum.AnimationPriority.Action, FadeTime = 0.05 },
  ["Hit3"] = { Id = 126497578245805, Priority = Enum.AnimationPriority.Action, FadeTime = 0.05 },
  ["Hit4"] = { Id = 124440069226805, Priority = Enum.AnimationPriority.Action, FadeTime = 0.05 },
  ["Hit5"] = { Id = 136496730239597, Priority = Enum.AnimationPriority.Action, FadeTime = 0.1 },
  ["M2"] = { Id = 127441592164998, Priority = Enum.AnimationPriority.Action, FadeTime = 0.2 },

  -- Abilities
  ["Ability1"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.15 },
  ["Ability2"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.15 },
  ["Ability3"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.15 },
  ["Ability4"] = { Id = 0, Priority = Enum.AnimationPriority.Action, FadeTime = 0.15 },
}

-- Combat settings
Settings.Combat = {
    HITBOX_RADIUS = 5,
    M1_DAMAGE = 10,
    ABILITY_DAMAGE = {
        ["Ability1"] = 20,
        ["Ability2"] = 25,
        ["Ability3"] = 30,
        ["Ability4"] = 40,
    },
    ABILITY_COOLDOWNS = {
        ["Ability1"] = 5,
        ["Ability2"] = 8,
        ["Ability3"] = 12,
        ["Ability4"] = 20,
    },
}

return Settings