local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")

local flying = false
local bodyVel
local orbitParts = {}
local keys = {W = false, S = false}

-- ambil benda sekitar
local function grabNearbyParts()
    orbitParts = {}
    for _, part in ipairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") and not part.Anchored and (part.Position - root.Position).Magnitude < 25 then
            table.insert(orbitParts, part)
        end
    end
end

-- orbit loop
RunService.RenderStepped:Connect(function()
    if flying then
        local baseY = 0
        if keys.W then
            baseY = 15
        elseif keys.S then
            baseY = -15
        end
        if bodyVel then
            bodyVel.Velocity = Vector3.new(0, baseY, 0)
        end

        for i, part in ipairs(orbitParts) do
            if part and part.Parent then
                local angle = tick() * 2 + i * (math.pi*2 / #orbitParts)
                local r = 10
                local offset = Vector3.new(math.cos(angle)*r, 3, math.sin(angle)*r)
                part.CFrame = root.CFrame + offset
            end
        end
    end
end)

-- input
UIS.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        flying = true

        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(0, math.huge, 0)
        bodyVel.Velocity = Vector3.new(0, 0, 0)
        bodyVel.Parent = root

        grabNearbyParts()
    elseif input.KeyCode == Enum.KeyCode.W then
        keys.W = true
    elseif input.KeyCode == Enum.KeyCode.S then
        keys.S = true
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        flying = false
        orbitParts = {}
        if bodyVel then bodyVel:Destroy() end
    elseif input.KeyCode == Enum.KeyCode.W then
        keys.W = false
    elseif input.KeyCode == Enum.KeyCode.S then
        keys.S = false
    end
end)
