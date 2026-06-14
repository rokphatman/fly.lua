

local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")

-- Settings
local flySpeed = 50
local flying = false
local flyKeydown, flyKeyup
local bodyVelocity

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlyGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 160, 0, 140)
frame.Position = UDim2.new(0, 20, 0.5, -70)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BackgroundTransparency = 0.3
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Fly Controls"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

-- Toggle Fly Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 35)
toggleBtn.Position = UDim2.new(0, 10, 0, 35)
toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 60)
toggleBtn.Text = "Toggle Fly"
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.Font = Enum.Font.Gotham
toggleBtn.TextSize = 14
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

-- Speed Slider (simple +/- buttons for mobile)
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -20, 0, 20)
speedLabel.Position = UDim2.new(0, 10, 0, 75)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed: " .. flySpeed
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 13
speedLabel.Parent = frame

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 60, 0, 30)
minusBtn.Position = UDim2.new(0, 10, 0, 100)
minusBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
minusBtn.Text = "-10"
minusBtn.TextColor3 = Color3.new(1, 1, 1)
minusBtn.Font = Enum.Font.Gotham
minusBtn.Parent = frame

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 6)
minusCorner.Parent = minusBtn

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 60, 0, 30)
plusBtn.Position = UDim2.new(1, -70, 0, 100)
plusBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
plusBtn.Text = "+10"
plusBtn.TextColor3 = Color3.new(1, 1, 1)
plusBtn.Font = Enum.Font.Gotham
plusBtn.Parent = frame

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 6)
plusCorner.Parent = plusBtn

-- Mobile movement joystick area (uses built-in Roblox touch controls)
-- This script hooks into existing humanoid movement, so the default
-- mobile joystick will still control horizontal direction while flying.

local function startFly()
    flying = true
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.Parent = hrp

    game:GetService("RunService").RenderStepped:Connect(function()
        if not flying then return end
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid or not hrp then return end

        local moveDir = humanoid.MoveDirection
        local camera = workspace.CurrentCamera
        local lookVector = camera.CFrame.LookVector

        local velocity = Vector3.new(0, 0, 0)

        if moveDir.Magnitude > 0 then
            velocity = moveDir * flySpeed
        end

        -- Vertical movement: jump button = up, no direct down on mobile,
        -- so we use the humanoid jump state for ascend
        if humanoid.Jump then
            velocity = velocity + Vector3.new(0, flySpeed, 0)
        end

        bodyVelocity.Velocity = velocity
    end)
end

local function stopFly()
    flying = false
    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end
end

toggleBtn.MouseButton1Click:Connect(function()
    if flying then
        stopFly()
        toggleBtn.Text = "Toggle Fly"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 60)
    else
        startFly()
        toggleBtn.Text = "Flying (ON)"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(130, 60, 60)
    end
end)

minusBtn.MouseButton1Click:Connect(function()
    flySpeed = math.max(10, flySpeed - 10)
    speedLabel.Text = "Speed: " .. flySpeed
end)

plusBtn.MouseButton1Click:Connect(function()
    flySpeed = flySpeed + 10
    speedLabel.Text = "Speed: " .. flySpeed
end)

-- Cleanup on character respawn
player.CharacterAdded:Connect(function()
    stopFly()
    toggleBtn.Text = "Toggle Fly"
    toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 60)
end)
