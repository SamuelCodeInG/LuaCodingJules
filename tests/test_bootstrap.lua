-- tests/test_bootstrap.lua
-- This file contains the mock Roblox environment for Busted tests.

-- Mock Roblox globals
_G.game = {
    GetService = function(self, serviceName)
        local services = {
            ReplicatedStorage = {
                Modules = {
                    Settings = "src.ReplicatedStorage.Modules.Settings"
                }
            },
            ServerScriptService = {},
            Players = {},
            TweenService = {},
            RunService = {},
        }
        return services[serviceName]
    end
}

_G.workspace = {}

_G.Instance = {
    new = function(className)
        return {ClassName = className}
    end
}

_G.Enum = {
    AnimationPriority = {
        Idle = 1,
        Movement = 2,
        Action = 3,
    }
}

-- Override require to handle Roblox-style module references
local originalRequire = require
_G.require = function(module)
    if type(module) == "string" then
        return originalRequire(module)
    elseif type(module) == "table" and type(module[1]) == "string" then
        return originalRequire(module[1])
    elseif type(module) == "table" and module == _G.game:GetService("ReplicatedStorage").Modules.Settings then
        return originalRequire("src.ReplicatedStorage.Modules.Settings")
    else
        error("Invalid require target: expected string or known module table")
    end
end

print("Test bootstrap loaded.")