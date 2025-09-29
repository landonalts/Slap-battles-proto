-- Futuristic Scripty GUI with Glue-On-Head, Smooth Follow, Slaps Counter, Progress, Lowered Anti-Void, and Respawn Handling
-- LocalScript in StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove old GUI
local old = playerGui:FindFirstChild("SimpleScriptyGUI")
if old then old:Destroy() end

-- Helper function to style buttons
local function styleButton(btn)
	btn.BackgroundColor3 = Color3.fromRGB(70,70,100)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Font = Enum.Font.Gotham
	btn.TextScaled = true
	local uic = Instance.new("UICorner")
	uic.CornerRadius = UDim.new(0,12)
	uic.Parent = btn
	btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(90,90,130) end)
	btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(70,70,100) end)
end

-- ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SimpleScriptyGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Main frame
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 260)
frame.Position = UDim2.new(0.03,0,0.7,0)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = screenGui

-- Rounded corners and gradient
local uicorner = Instance.new("UICorner")
uicorner.CornerRadius = UDim.new(0, 15)
uicorner.Parent = frame

local uigradient = Instance.new("UIGradient")
uigradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(50,50,80)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(35,35,70))
})
uigradient.Rotation = 45
uigradient.Parent = frame

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 30)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "Scripty Hub"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextScaled = true
title.Font = Enum.Font.GothamSemibold
title.Parent = frame

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 0, 24)
closeBtn.Position = UDim2.new(1, -50, 0, 8)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.BackgroundColor3 = Color3.fromRGB(180,60,60)
closeBtn.Parent = frame
local closeUic = Instance.new("UICorner")
closeUic.CornerRadius = UDim.new(0,8)
closeUic.Parent = closeBtn
closeBtn.MouseEnter:Connect(function() closeBtn.BackgroundColor3 = Color3.fromRGB(210,80,80) end)
closeBtn.MouseLeave:Connect(function() closeBtn.BackgroundColor3 = Color3.fromRGB(180,60,60) end)
closeBtn.MouseButton1Click:Connect(function()
	frame.Visible = false
end)

-- Tabs
local mainTabBtn = Instance.new("TextButton")
mainTabBtn.Size = UDim2.new(0.5, -5, 0, 24)
mainTabBtn.Position = UDim2.new(0, 5, 0, 40)
mainTabBtn.Text = "Main"
mainTabBtn.Parent = frame
styleButton(mainTabBtn)

local autoTabBtn = Instance.new("TextButton")
autoTabBtn.Size = UDim2.new(0.5, -5, 0, 24)
autoTabBtn.Position = UDim2.new(0.5, 0, 0, 40)
autoTabBtn.Text = "Auto"
autoTabBtn.Parent = frame
styleButton(autoTabBtn)

-- Content frames
local mainContent = Instance.new("Frame")
mainContent.Size = UDim2.new(1, -10, 1, -90)
mainContent.Position = UDim2.new(0, 5, 0, 70)
mainContent.BackgroundTransparency = 1
mainContent.Parent = frame

local autoContent = Instance.new("Frame")
autoContent.Size = UDim2.new(1, -10, 1, -90)
autoContent.Position = UDim2.new(0, 5, 0, 70)
autoContent.BackgroundTransparency = 1
autoContent.Visible = false
autoContent.Parent = frame

-- Main tab: Add Slap
local actionBtn = Instance.new("TextButton")
actionBtn.Size = UDim2.new(0,220,0,40)
actionBtn.Position = UDim2.new(0,0,0,0)
actionBtn.Text = "Add +1 Slap"
actionBtn.Parent = mainContent
styleButton(actionBtn)

local slapsLabel = Instance.new("TextLabel")
slapsLabel.Size = UDim2.new(0,220,0,24)
slapsLabel.Position = UDim2.new(0,0,0,50)
slapsLabel.BackgroundTransparency = 1
slapsLabel.TextColor3 = Color3.fromRGB(200,200,255)
slapsLabel.Font = Enum.Font.Gotham
slapsLabel.TextScaled = true
slapsLabel.Text = "Slaps: 0"
slapsLabel.Parent = mainContent

actionBtn.MouseButton1Click:Connect(function()
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		local slaps = stats:FindFirstChild("Slaps")
		if slaps and slaps:IsA("IntValue") then
			slaps.Value = slaps.Value + 1
			slapsLabel.Text = "Slaps: " .. slaps.Value
			return
		end
	end
	warn("No leaderstats.Slaps found for player.")
end)

-- Lobby bounds
local lobbyCenter = Vector3.new(-997.53, 327.87, -1.92)
local lobbySize = Vector3.new(20,10,20)

local function isInLobby(p)
	if not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") then return false end
	local pos = p.Character.HumanoidRootPart.Position
	local min = lobbyCenter - (lobbySize/2)
	local max = lobbyCenter + (lobbySize/2)
	return pos.X >= min.X and pos.X <= max.X
	   and pos.Y >= min.Y and pos.Y <= max.Y
	   and pos.Z >= min.Z and pos.Z <= max.Z
end

local function getRandomPlayerOutsideLobby()
	local candidates = {}
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			if not isInLobby(p) then
				table.insert(candidates, p)
			end
		end
	end
	if #candidates == 0 then return nil end
	return candidates[math.random(1,#candidates)]
end

-- Smooth Follow Behind
local function smoothFollow(target)
	if not target or not target.Character then return end
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	local hrp = char.HumanoidRootPart
	local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
	if not targetHRP then return end

	local offset = Vector3.new(0,2,0)
	local behindPos = targetHRP.Position - targetHRP.CFrame.LookVector * 3 + offset
	hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(behindPos, targetHRP.Position), 0.3)

	local tool = player.Backpack:FindFirstChildOfClass("Tool") or char:FindFirstChildOfClass("Tool")
	if tool then tool.Parent = char; tool:Activate() end
end

-- Glue on Head
local function glueOnHead(target)
	if not target or not target.Character then return end
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	local targetHead = target.Character:FindFirstChild("Head")
	if not targetHead then return end

	hum.PlatformStand = true
	if hrp:FindFirstChild("GlueMotor") then hrp.GlueMotor:Destroy() end

	local motor = Instance.new("Motor6D")
	motor.Name = "GlueMotor"
	motor.Part0 = hrp
	motor.Part1 = targetHead
	motor.C0 = CFrame.new(0,2.5,0) * CFrame.Angles(math.rad(90),0,0)
	motor.C1 = CFrame.new()
	motor.Parent = hrp

	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not autoRunning or not target.Character or not target.Character:FindFirstChild("Head") then
			if conn then conn:Disconnect() end
			motor:Destroy()
			hum.PlatformStand = false
			return
		end
		motor.C0 = CFrame.new(0,2.5,0) * CFrame.Angles(math.rad(90),0,0)
		local tool = player.Backpack:FindFirstChildOfClass("Tool") or char:FindFirstChildOfClass("Tool")
		if tool then tool.Parent = char; tool:Activate() end
	end)
end

-- Progress bar
local progressBG = Instance.new("Frame")
progressBG.Size = UDim2.new(0,220,0,10)
progressBG.Position = UDim2.new(0,0,0,150)
progressBG.BackgroundColor3 = Color3.fromRGB(50,50,80)
progressBG.Parent = autoContent
local bgCorner = Instance.new("UICorner")
bgCorner.CornerRadius = UDim.new(0,5)
bgCorner.Parent = progressBG

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0,0,1,0)
progressFill.BackgroundColor3 = Color3.fromRGB(100,200,255)
progressFill.Parent = progressBG
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0,5)
fillCorner.Parent = progressFill

-- Status
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0,220,0,24)
statusLabel.Position = UDim2.new(0,0,0,120)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(255,0,0)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextScaled = true
statusLabel.Text = "Status: Stopped"
statusLabel.Parent = autoContent

-- Auto system
local autoRunning = false
local switchTime = 5
local autoMode = "Behind"

-- Mode buttons
local followBtn = Instance.new("TextButton")
followBtn.Size = UDim2.new(0,105,0,24)
followBtn.Position = UDim2.new(0,0,0,190)
followBtn.Text = "Follow Behind"
followBtn.Parent = autoContent
styleButton(followBtn)
followBtn.MouseButton1Click:Connect(function()
	autoMode = "Behind"
	statusLabel.Text = "Mode: Follow Behind"
end)

local glueBtn = Instance.new("TextButton")
glueBtn.Size = UDim2.new(0,105,0,24)
glueBtn.Position = UDim2.new(0,115,0,190)
glueBtn.Text = "Glue On Head"
glueBtn.Parent = autoContent
styleButton(glueBtn)
glueBtn.MouseButton1Click:Connect(function()
	autoMode = "Glue"
	statusLabel.Text = "Mode: Glue On Head"
end)

-- Start/Stop Auto
local function startAuto()
	if autoRunning then return end
	autoRunning = true
	statusLabel.Text = "Status: Running"
	statusLabel.TextColor3 = Color3.fromRGB(0,255,0)
	spawn(function()
		while autoRunning do
			local target = getRandomPlayerOutsideLobby()
			if target then
				local startTime = tick()
				while tick()-startTime < switchTime and autoRunning do
					if autoMode == "Behind" then
						smoothFollow(target)
					elseif autoMode == "Glue" then
						glueOnHead(target)
					end
					local elapsed = tick() - startTime
					local pct = math.clamp(elapsed / switchTime, 0, 1)
					progressFill.Size = UDim2.new(pct,0,1,0)
					RunService.RenderStepped:Wait()
				end
				progressFill.Size = UDim2.new(0,0,1,0)
			end
			RunService.RenderStepped:Wait()
		end
	end)
end

local function stopAuto()
	autoRunning = false
	statusLabel.Text = "Status: Stopped"
	statusLabel.TextColor3 = Color3.fromRGB(255,0,0)
end

-- Buttons
local autoBtn = Instance.new("TextButton")
autoBtn.Size = UDim2.new(0,220,0,40)
autoBtn.Position = UDim2.new(0,0,0,0)
autoBtn.Text = "Start Auto"
autoBtn.Parent = autoContent
styleButton(autoBtn)
autoBtn.MouseButton1Click:Connect(startAuto)

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0,220,0,40)
stopBtn.Position = UDim2.new(0,0,0,50)
stopBtn.Text = "Stop Auto"
stopBtn.Parent = autoContent
styleButton(stopBtn)
stopBtn.MouseButton1Click:Connect(stopAuto)

-- Tab switching
mainTabBtn.MouseButton1Click:Connect(function()
	mainContent.Visible = true
	autoContent.Visible = false
end)
autoTabBtn.MouseButton1Click:Connect(function()
	mainContent.Visible = false
	autoContent.Visible = true
end)

-- Toggle GUI
UserInputService.InputBegan:Connect(function(input,gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.H then
		frame.Visible = not frame.Visible
	end
end)

-- Respawn
player.CharacterAdded:Connect(function(char)
	stopAuto()
	local hrp = char:WaitForChild("HumanoidRootPart")
	hrp.CFrame = CFrame.new(-1009.21, 328.40, 4.78)
	wait(0.5)
	startAuto()
end)

-- Lowered Anti-Void
local function createAntiVoid()
	local existing = Workspace:FindFirstChild("LocalAntiVoid_"..player.Name)
	if existing then existing:Destroy() end
	local platform = Instance.new("Part")
	platform.Name = "LocalAntiVoid_"..player.Name
	platform.Size = Vector3.new(1000,10,1000)
	platform.Position = Vector3.new(0,-100,0) -- LOWERED here
	platform.Anchored = true
	platform.CanCollide = true
	platform.Transparency = 0.3
	platform.Material = Enum.Material.Neon
	platform.Color = Color3.fromRGB(0,255,255)
	platform.Parent = Workspace
end
createAntiVoid()
