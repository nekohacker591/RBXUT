local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- screen gui in CoreGui
local gui = Instance.new("ScreenGui")
gui.Name = "CFrameHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true -- makes it overlay fullscreen
gui.Parent = CoreGui -- parent to CoreGui

-- main container
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(240, 120)
main.Position = UDim2.fromScale(0.03, 0.08)
main.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

-- top bar (drag handle)
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 28)
top.BackgroundColor3 = Color3.fromRGB(40, 40, 44)
top.BorderSizePixel = 0
top.Parent = main

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 10)
topCorner.Parent = top

-- title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "CFrame Monitor"
title.TextColor3 = Color3.fromRGB(230, 230, 235)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

-- content text
local text = Instance.new("TextLabel")
text.Position = UDim2.fromOffset(12, 36)
text.Size = UDim2.new(1, -24, 1, -48)
text.BackgroundTransparency = 1
text.TextColor3 = Color3.fromRGB(200, 200, 210)
text.Font = Enum.Font.Code
text.TextSize = 13
text.TextWrapped = true
text.TextXAlignment = Enum.TextXAlignment.Left
text.TextYAlignment = Enum.TextYAlignment.Top
text.Parent = main

-- character hook
local hrp

local function onCharacter(char)
	hrp = char:WaitForChild("HumanoidRootPart")
end

if player.Character then
	onCharacter(player.Character)
end

player.CharacterAdded:Connect(onCharacter)

-- update loop
RunService.RenderStepped:Connect(function()
	if not hrp then return end

	local cf = hrp.CFrame
	text.Text = string.format(
		"Position\nX %.2f\nY %.2f\nZ %.2f\n\nLook\n%.2f  %.2f  %.2f",
		cf.X, cf.Y, cf.Z,
		cf.LookVector.X, cf.LookVector.Y, cf.LookVector.Z
	)
end)

-- drag logic (header only)
local dragging = false
local dragStart
local startPos

top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)

top.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.fromOffset(
			startPos.X.Offset + delta.X,
			startPos.Y.Offset + delta.Y
		)
	end
end)
