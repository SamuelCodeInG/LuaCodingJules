-- mock_vector3.lua
local Vector3Mock = {}
Vector3Mock.__index = Vector3Mock

-- Constructor
function Vector3Mock.new(x, y, z)
    local self = setmetatable({}, Vector3Mock)
    self.x = x or 0
    self.y = y or 0
    self.z = z or 0
    return self
end

-- Subtraction
function Vector3Mock.__sub(a, b)
    return Vector3Mock.new(a.x - b.x, a.y - b.y, a.z - b.z)
end

-- Optional addition
function Vector3Mock.__add(a, b)
    return Vector3Mock.new(a.x + b.x, a.y + b.y, a.z + b.z)
end

-- Multiplication by a scalar
function Vector3Mock.__mul(a, s)
    if type(a) == "number" then -- Allow s * v
        return Vector3Mock.new(s.x * a, s.y * a, s.z * a)
    end
    return Vector3Mock.new(a.x * s, a.y * s, a.z * s)
end

-- Magnitude method
function Vector3Mock:Magnitude()
    return math.sqrt(self.x^2 + self.y^2 + self.z^2)
end

-- Optional unit vector
function Vector3Mock:Unit()
    local mag = self:Magnitude()
    if mag == 0 then return Vector3Mock.new(0, 0, 0) end
    return Vector3Mock.new(self.x/mag, self.y/mag, self.z/mag)
end

return Vector3Mock