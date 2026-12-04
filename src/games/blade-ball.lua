local env = type(getgenv) == "function" and getgenv() or _G
local STATE_KEY = "__DEPHUB_BLADE_BALL"
local previous = env[STATE_KEY]
if previous and previous.Destroy then
    previous:Destroy()
end

local State = {
    PlaceId = game.PlaceId,
    UniverseId = game.GameId,
    Destroyed = false,
    RealBallEnabled = false,
}

function State:GetRealBall()
    if not self.RealBallEnabled or self.Destroyed then return nil end
    local balls = game:GetService("Workspace"):FindFirstChild("Balls")
    if not balls then return nil end

    for _, ball in ipairs(balls:GetChildren()) do
        if ball:IsA("BasePart") and ball:GetAttribute("realBall") == true then
            return ball
        end
    end
    return nil
end

function State:Destroy()
    self.RealBallEnabled = false
    self.Destroyed = true
    if env[STATE_KEY] == self then env[STATE_KEY] = nil end
    if env.__DEPHUB.BladeBall == self then env.__DEPHUB.BladeBall = nil end
end

env[STATE_KEY] = State
env.__DEPHUB = env.__DEPHUB or {}
env.__DEPHUB.BladeBall = State

local Kit = env.__DEPHUB.UIKit
local section = Kit and Kit.Panel("Detection", "Combat", "REAL BALL", "Left")
if section then
    section:CreateToggle("Real Ball", false, function(value)
        if not State.Destroyed then
            State.RealBallEnabled = value == true
        end
    end)
end

return State
