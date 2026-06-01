local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

---------------------------------------------------
-- SETTINGS
---------------------------------------------------
local enabled = false
local minimized = false
local triggered = false

local FIXED_POS = Vector3.new(-337.84, -6.71, 113.47)

---------------------------------------------------
-- GUI
---------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "DefenseUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

---------------------------------------------------
-- FRAME (ANIMATED ENTRY)
---------------------------------------------------
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 0, 0, 0)
frame.Position = UDim2.new(0.03, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 40, 40)
stroke.Thickness = 2
stroke.Transparency = 0.3
stroke.Parent = frame

---------------------------------------------------
-- OPEN ANIMATION
---------------------------------------------------
TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {
	Size = UDim2.new(0, 175, 0, 95)
}):Play()

---------------------------------------------------
-- PULSING BORDER ANIMATION
---------------------------------------------------
task.spawn(function()
	while true do
		TweenService:Create(stroke, TweenInfo.new(0.6), {
			Transparency = 0.05
		}):Play()
		task.wait(0.6)

		TweenService:Create(stroke, TweenInfo.new(0.6), {
			Transparency = 0.6
		}):Play()
		task.wait(0.6)
	end
end)

---------------------------------------------------
-- TITLE
---------------------------------------------------
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 18)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "DEFENSE"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

---------------------------------------------------
-- TOGGLE BUTTON (HOVER EFFECT)
---------------------------------------------------
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -15, 0, 24)
toggle.Position = UDim2.new(0, 7, 0, 28)
toggle.Text = "auto defense off"
toggle.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle.Parent = frame
Instance.new("UICorner", toggle)

toggle.MouseEnter:Connect(function()
	TweenService:Create(toggle, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(200, 0, 0)
	}):Play()
end)

toggle.MouseLeave:Connect(function()
	TweenService:Create(toggle, TweenInfo.new(0.15), {
		BackgroundColor3 = enabled and Color3.fromRGB(0, 180, 0)
			or Color3.fromRGB(160, 0, 0)
	}):Play()
end)

toggle.MouseButton1Click:Connect(function()
	enabled = not enabled

	toggle.Text = enabled and "auto defense on" or "auto defense off"

	TweenService:Create(toggle, TweenInfo.new(0.2), {
		BackgroundColor3 = enabled and Color3.fromRGB(0, 180, 0)
			or Color3.fromRGB(160, 0, 0)
	}):Play()
end)

---------------------------------------------------
-- MINIMIZE (SMOOTH COLLAPSE)
---------------------------------------------------
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 22, 0, 22)
minBtn.Position = UDim2.new(1, -25, 0, 4)
minBtn.Text = "-"
minBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Parent = frame
Instance.new("UICorner", minBtn)

minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized

	if minimized then
		TweenService:Create(frame, TweenInfo.new(0.25), {
			Size = UDim2.new(0, 175, 0, 28)
		}):Play()

		toggle.Visible = false
		title.Text = "DEFENSE"
	else
		TweenService:Create(frame, TweenInfo.new(0.25), {
			Size = UDim2.new(0, 175, 0, 95)
		}):Play()

		toggle.Visible = true
		title.Text = "DEFENSE"
	end
end)

---------------------------------------------------
-- DRAG SYSTEM (SMOOTHER)
---------------------------------------------------
local dragging = false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

frame.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

---------------------------------------------------
-- DEFENSE BOX
---------------------------------------------------
local box = Instance.new("Part")
box.Name = "DefenseTPBox"
box.Anchored = true
box.CanCollide = false
box.Size = Vector3.new(3, 0.5, 3)
box.Position = FIXED_POS + Vector3.new(0, 3, 0)
box.Color = Color3.fromRGB(255, 0, 0)
box.Material = Enum.Material.Neon
box.Transparency = 0.3
box.Parent = workspace

---------------------------------------------------
-- DETECT POPUP
---------------------------------------------------
local function isStealing()
	for _, obj in ipairs(playerGui:GetDescendants()) do
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then
			local t = string.lower(obj.Text or "")
			if string.find(t, "someone is stealing", 1, true) then
				return true
			end
		end
	end
	return false
end

---------------------------------------------------
-- DEFENSE ACTION (UNCHANGED LOGIC)
---------------------------------------------------
local function runDefense()
	if triggered then return end
	triggered = true

	local char = player.Character
	if not char then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local backpack = player:WaitForChild("Backpack")

	if not hum or not hrp then return end

	local cloak = backpack:FindFirstChild("Invisibility Cloak")
	if cloak then
		hum:EquipTool(cloak)
		task.wait(0.2)
		pcall(function()
			cloak:Activate()
		end)
	end

	while (hrp.Position - FIXED_POS).Magnitude > 6 do
		hum:MoveTo(FIXED_POS)
		task.wait(0.1)
	end

	task.wait(0.2)

	local equipped = char:FindFirstChild("Invisibility Cloak")
	if equipped then
		equipped.Parent = backpack
	end

	local potion = backpack:FindFirstChild("Body Swap Potion")
	if potion then
		hum:EquipTool(potion)
		task.wait(0.2)
		pcall(function()
			potion:Activate()
		end)
	end
end

---------------------------------------------------
-- LOOP
---------------------------------------------------
RunService.Heartbeat:Connect(function()
	if not enabled then return end

	if isStealing() then
		runDefense()
	else
		triggered = false
	end
end)