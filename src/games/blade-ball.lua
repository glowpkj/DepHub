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
    HitboxRadius = 3,
}

function State:GetRealBall()
    if self.Destroyed then return nil end
    local world = game:GetService("Workspace")

    local balls = world:FindFirstChild("Balls")
    if balls then
        for _, ball in ipairs(balls:GetChildren()) do
            if ball:IsA("BasePart") and ball:GetAttribute("realBall") == true then
                return ball
            end
        end
    end

    local training = world:FindFirstChild("TrainingBalls")
    if not training then return nil end

    local lonePart
    local count = 0
    for _, ball in ipairs(training:GetChildren()) do
        if ball:IsA("BasePart") then
            local real = ball:GetAttribute("realBall")
            if real == true then return ball end
            count = count + 1
            if real == nil then lonePart = ball end
        end
    end
    if count == 1 then return lonePart end
    return nil
end

function State:SetRealBallEnabled(value)
    local enabled = value == true
    if self.Destroyed or self.RealBallEnabled == enabled then return end
    self.RealBallEnabled = enabled

    if enabled then
        local function update()
            local ball = self:GetRealBall()
            local current = self.RealBallHighlight
            if current then
                if ball and current.Parent == ball then return end
                current:Destroy()
                self.RealBallHighlight = nil
            end
            if not ball then return end

            local highlight = Instance.new("Highlight")
            highlight.Name = "dephubESP"
            highlight.Adornee = ball
            highlight.FillColor = Color3.fromRGB(75, 220, 255)
            highlight.FillTransparency = 0.55
            highlight.OutlineColor = Color3.fromRGB(220, 250, 255)
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = ball
            self.RealBallHighlight = highlight
        end
        self.RealBallConnection = game:GetService("RunService").Heartbeat:Connect(update)
        update()
    else
        self.RealBallConnection:Disconnect()
        self.RealBallConnection = nil
        if self.RealBallHighlight then
            self.RealBallHighlight:Destroy()
            self.RealBallHighlight = nil
        end
    end
end

function State:SetAutoHitEnabled(enabled)
    if self.Destroyed then return end
    if not enabled then
        if self.AutoHitConnection then
            self.AutoHitConnection:Disconnect()
            self.AutoHitConnection = nil
        end
        return
    end
    if self.AutoHitConnection then return end

    local ok, input = pcall(game.GetService, game, "VirtualInputManager")
    if not ok or not input then
        warn("[DepHub] Auto Hit requires keyboard simulation.")
        return
    end

    local player = game:GetService("Players").LocalPlayer
    local previousBall, previousRoot, previousOffset
    local wasInside = false
    self.AutoHitConnection = game:GetService("RunService").Heartbeat:Connect(function()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local ball = self:GetRealBall()
        if not root or not ball then
            previousBall, previousRoot, previousOffset = nil, nil, nil
            wasInside = false
            return
        end

        local offset = ball.Position - root.Position
        local radius = self.HitboxRadius + math.max(ball.Size.X, ball.Size.Y, ball.Size.Z) / 2
        local inside = offset:Dot(offset) <= radius * radius
        local crossed = false

        -- Usa o movimento relativo para detectar travessias entre frames.
        if previousBall == ball and previousRoot == root then
            local step = offset - previousOffset
            local lengthSquared = step:Dot(step)
            if not wasInside and not inside and lengthSquared > 0 then
                local t = math.clamp(-previousOffset:Dot(step) / lengthSquared, 0, 1)
                local closest = previousOffset + step * t
                crossed = closest:Dot(closest) <= radius * radius
            end
        else
            wasInside = false
        end

        local entered = inside and not wasInside
        previousBall, previousRoot, previousOffset = ball, root, offset
        wasInside = inside
        if entered or crossed then
            local sent, err = pcall(function()
                input:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                input:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            end)
            if not sent then
                self:SetAutoHitEnabled(false)
                warn("[DepHub] Auto Hit could not send F: " .. tostring(err))
            end
        end
    end)
end

function State:SetHitboxVisible(visible)
    if self.Destroyed then return end
    if not visible then
        if self.HitboxPreviewConnection then
            self.HitboxPreviewConnection:Disconnect()
            self.HitboxPreviewConnection = nil
            self.HitboxPreview:Destroy()
            self.HitboxPreview = nil
        end
        return
    end
    if self.HitboxPreviewConnection then return end

    local preview = Instance.new("SphereHandleAdornment")
    preview.Name = "dephubHitbox"
    preview.Color3 = Color3.fromRGB(75, 220, 255)
    preview.Transparency = 0.8
    preview.Radius = self.HitboxRadius
    preview.Parent = game:GetService("Workspace")
    self.HitboxPreview = preview

    local player = game:GetService("Players").LocalPlayer
    local function update()
        local character = player.Character
        preview.Adornee = character and character:FindFirstChild("HumanoidRootPart")
    end
    self.HitboxPreviewConnection = game:GetService("RunService").Heartbeat:Connect(update)
    update()
end

function State:Destroy()
    self:SetHitboxVisible(false)
    self:SetAutoHitEnabled(false)
    self:SetRealBallEnabled(false)
    self.Destroyed = true
    if env[STATE_KEY] == self then env[STATE_KEY] = nil end
    if env.__DEPHUB.BladeBall == self then env.__DEPHUB.BladeBall = nil end
end

env[STATE_KEY] = State
env.__DEPHUB = env.__DEPHUB or {}
env.__DEPHUB.BladeBall = State

local Kit = env.__DEPHUB.UIKit
local section = Kit and Kit.Panel("ESP", "Visual", "REAL BALL", "Left")
if section then
    section:CreateToggle("Real Ball ESP", false, function(value)
        State:SetRealBallEnabled(value)
    end)
end

local combat = Kit and Kit.Panel("Combat", "Combat", "AUTO HIT", "Left")
if combat then
    local row = Kit.Row(combat) or combat
    row:CreateToggle("Auto Hit", false, function(value)
        State:SetAutoHitEnabled(value == true)
    end)
    row:CreateSlider("Hitbox Radius", 1, 20, State.HitboxRadius, function(value)
        State.HitboxRadius = math.clamp(value, 1, 20)
        if State.HitboxPreview then
            State.HitboxPreview.Radius = State.HitboxRadius
        end
    end)
    combat:CreateToggle("Show Hitbox", false, function(value)
        State:SetHitboxVisible(value == true)
    end)
end

return State
