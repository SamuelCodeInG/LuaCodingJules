--[[
  init.server.lua
  This script initializes all server-side modules.
]]

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Require the modules
local CombatHandler = require(ServerScriptService.CombatHandler)
local CombatLogic = require(ServerScriptService.CombatLogic)
local CombatRemotes = require(ReplicatedStorage.Remotes.CombatRemotes)

-- Initialize the CombatHandler
CombatHandler(Players, CombatRemotes, CombatLogic)