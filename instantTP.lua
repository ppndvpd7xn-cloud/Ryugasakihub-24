-- Auto InstaTP with Safe FakeModel
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local savedCFrame = nil
local tpEnabled = false
local godModeEnabled = false

-- Anti-Kick
for _,v in pairs(getconnections(player.Idled)) do v:Disable() end
pcall(function()
    local mt = getrawmetatable(game)
    setreadonly(mt,false)
    local old = mt.__namecall
    mt.__namecall = newcclosure(function(self,...)
        if getnamecallmethod()=="Kick" then return nil end
        return old(self,...)
    end)
end)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "InstaStealHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,280,0,200)
frame.Position = UDim2.new(0.5,-140,0.5,-100)
frame.BackgroundColor3 = Color3.fromRGB(45,45,45)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,14)

local header = Instance.new("TextLabel")
header.Size=UDim2.new(1,-20,0,28)
header.Position=UDim2.new(0,10,0,8)
header.BackgroundTransparency=1
header.Text="Instant Steal AutoTP"
header.Font=Enum.Font.GothamBold
header.TextSize=16
header.TextColor3=Color3.fromRGB(255,255,255)
header.Parent=frame

local function createButton(text,y)
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,-30,0,38)
    btn.Position=UDim2.new(0,15,0,y)
    btn.Text=text
    btn.Font=Enum.Font.GothamMedium
    btn.TextSize=14
    btn.TextColor3=Color3.fromRGB(255,255,255)
    btn.BackgroundColor3=Color3.fromRGB(70,70,70)
    btn.BorderSizePixel=0
    btn.Parent=frame
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,10)
    btn.MouseEnter:Connect(function() btn.BackgroundColor3=Color3.fromRGB(90,90,90) end)
    btn.MouseLeave:Connect(function()
        if not (btn==tpBtn and tpEnabled) then btn.BackgroundColor3=Color3.fromRGB(70,70,70) end
    end)
    return btn
end

local setBtn=createButton("Set Checkpoint",45)
local tpBtn=createButton("TP: OFF",90)

-- GodMode
local function activateGodMode()
    local connections={}
    local function apply(character)
        local humanoid=character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        humanoid.BreakJointsOnDeath=false
        humanoid.RequiresNeck=false
        for _,c in ipairs(getconnections and getconnections(humanoid.Died) or {}) do c:Disable() end
        table.insert(connections,humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if humanoid.Health<humanoid.MaxHealth then humanoid.Health=humanoid.MaxHealth end
        end))
        table.insert(connections,RunService.Heartbeat:Connect(function()
            if humanoid.Health<humanoid.MaxHealth then humanoid.Health=humanoid.MaxHealth end
        end))
    end
    apply(player.Character or player.CharacterAdded:Wait())
    table.insert(connections,player.CharacterAdded:Connect(function(c) task.wait(0.5) apply(c) end))
end

-- Button actions
setBtn.MouseButton1Click:Connect(function()
    local char=player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        savedCFrame=char.HumanoidRootPart.CFrame
    end
end)

tpBtn.MouseButton1Click:Connect(function()
    tpEnabled=not tpEnabled
    tpBtn.Text=tpEnabled and "TP: ON" or "TP: OFF"
    tpBtn.BackgroundColor3=tpEnabled and Color3.fromRGB(0,170,255) or Color3.fromRGB(70,70,70)
end)

-- Automatic FakeModel + TP
ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt,who)
    if who~=player then return end
    if not tpEnabled or not savedCFrame then return end
    if prompt.Name=="Steal" or prompt.ActionText=="Steal" then
        local char=player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end

        -- Create fake model
        local fakeModel=Instance.new("Model",workspace)
        player.Character=fakeModel
        task.wait(0.03)

        -- Teleport
        char.HumanoidRootPart.CFrame=savedCFrame
        player.Character=char
        fakeModel:Destroy()

        if not godModeEnabled then
            godModeEnabled=true
            activateGodMode()
        end
    end
end)

-- GUI dragging
local dragging=false
local dragStart,startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true
        dragStart=input.Position
        startPos=frame.Position
    end
end)
frame.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local delta=input.Position-dragStart
        frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)
