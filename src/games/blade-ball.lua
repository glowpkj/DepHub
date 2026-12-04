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

function State:SetRealBallEnabled(value)
    local enabled = value == true
    if self.Destroyed or self.RealBallEnabled == enabled then return end
    self.RealBallEnabled = enabled

    if enabled then
        local highlight = Instance.new("Highlight")
        highlight.Name = "DepHubRealBall"
        highlight.FillColor = Color3.fromRGB(75, 220, 255)
        highlight.FillTransparency = 0.72
        highlight.OutlineColor = Color3.fromRGB(220, 250, 255)
        highlight.OutlineTransparency = 0.1
        highlight.DepthMode = Enum.HighlightDepthMode.Occluded
        highlight.Enabled = false
        highlight.Parent = game:GetService("Workspace")
        self.RealBallHighlight = highlight

        local function update()
            local ball = self:GetRealBall()
            if highlight.Adornee ~= ball then
                highlight.Adornee = ball
                highlight.Enabled = ball ~= nil
            end
        end
        self.RealBallConnection = game:GetService("RunService").Heartbeat:Connect(update)
        update()
    else
        self.RealBallConnection:Disconnect()
        self.RealBallConnection = nil
        self.RealBallHighlight:Destroy()
        self.RealBallHighlight = nil
    end
end

function State:Destroy()
    self:SetRealBallEnabled(false)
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
        State:SetRealBallEnabled(value)
    end)
end

return State
