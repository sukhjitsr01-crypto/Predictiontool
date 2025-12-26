-- Client-Sided Prediction Tool (Executor Safe)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local predictionTime = 2
local glowColor = Color3.fromRGB(0,255,255)
local locked = {}
local markers = {}

-- GUI
local gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
gui.Name = "PredictionGUI"
gui.ResetOnSpawn = false

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,200,0,300)
frame.Position = UDim2.new(0,10,0.3,0)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.BackgroundTransparency = 0.2

-- Close Button (X)
local close = Instance.new("TextButton", frame)
close.Size = UDim2.new(0,25,0,25)
close.Position = UDim2.new(1,-30,0,5)
close.Text = "X"
close.BackgroundColor3 = Color3.fromRGB(200,0,0)
close.MouseButton1Click:Connect(function()
	frame.Visible = false
end)

-- Open Button (O)
local open = Instance.new("TextButton", gui)
open.Size = UDim2.new(0,25,0,25)
open.Position = UDim2.new(0,10,0.25,0)
open.Text = "O"
open.BackgroundColor3 = Color3.fromRGB(0,200,0)
open.MouseButton1Click:Connect(function()
	frame.Visible = true
end)

local list = Instance.new("UIListLayout", frame)
list.Padding = UDim.new(0,5)

-- Prediction function
local function predict(plr)
	local char = plr.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	return hrp.Position + (hrp.AssemblyLinearVelocity * predictionTime)
end

-- Marker update
local function update(plr)
	local pos = predict(plr)
	if not pos then return end

	if not markers[plr] then
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.Size = Vector3.new(2,3,2)
		p.Transparency = 0.5
		p.Color = glowColor

		local l = Instance.new("PointLight", p)
		l.Brightness = 5
		l.Range = 10
		l.Color = glowColor

		p.Parent = workspace
		markers[plr] = p
	end

	markers[plr].Position = pos
end

-- Refresh buttons
local function refresh()
	for _,v in pairs(frame:GetChildren()) do
		if v:IsA("TextButton") and v ~= close then
			v:Destroy()
		end
	end

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local b = Instance.new("TextButton", frame)
			b.Size = UDim2.new(1,0,0,30)
			b.TextScaled = true
			b.Text = plr.Name .. (locked[plr] and " (Locked)" or " (Unlocked)")
			b.BackgroundColor3 = locked[plr] and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)

			b.MouseButton1Click:Connect(function()
				if locked[plr] then
					locked[plr] = nil
					if markers[plr] then markers[plr]:Destroy() markers[plr] = nil end
				else
					locked[plr] = true
				end
				refresh()
			end)
		end
	end
end

Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(function(p)
	if markers[p] then markers[p]:Destroy() end
	locked[p] = nil
	refresh()
end)

refresh()

RunService.RenderStepped:Connect(function()
	for p in pairs(locked) do
		update(p)
	end
end)
