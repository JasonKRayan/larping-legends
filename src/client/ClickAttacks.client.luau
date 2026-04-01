local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Events = ReplicatedStorage:WaitForChild("Events")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local MainGui = PlayerGui:WaitForChild("MainGui")
local AttacksFrame = MainGui:WaitForChild("Attacks")

local CombatModeActive = false
local IsBlocking = false

-- Function to update UI highlight
local function updateUI()
	for _, child in AttacksFrame:GetChildren() do
		if child:IsA("TextButton") then
			local label = child:FindFirstChild("TextLabel")
			if label and label.Text == "Normal Punch" then
				child.BackgroundColor3 = CombatModeActive and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(35, 35, 35)
			end
		end
	end
end

-- Keybind handling (1 for Normal Punch)
UserInputService.InputBegan:Connect(function(Input, GameProcessedEvent)
	if GameProcessedEvent then return end
	
	-- Press 1 to toggle Combat Mode
	if Input.KeyCode == Enum.KeyCode.One then
		CombatModeActive = not CombatModeActive
		print("[Combat] Mode: " .. (CombatModeActive and "Active" or "Inactive"))
		updateUI()
	end
	
	-- Attack if Combat Mode is active
	if CombatModeActive and (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not IsBlocking then
		print("[Combat] Sending ClickAttack to Server")
		Events.ClickAttack:FireServer()
	end
		
	if Input.KeyCode == Enum.KeyCode.F then
		IsBlocking = true
		Events.Block:FireServer(true)
	end
end)

UserInputService.InputEnded:Connect(function(Input, GameProcessedEvent)
	if GameProcessedEvent then return end

	if Input.KeyCode == Enum.KeyCode.F then
		IsBlocking = false
		Events.Block:FireServer(false)
	end
end)

-- Click UI to toggle
for _, child in AttacksFrame:GetChildren() do
	if child:IsA("TextButton") then
		local label = child:FindFirstChild("TextLabel")
		if label and label.Text == "Normal Punch" then
			child.MouseButton1Click:Connect(function()
				CombatModeActive = not CombatModeActive
				print("[Combat] UI Click Mode: " .. (CombatModeActive and "Active" or "Inactive"))
				updateUI()
			end)
		end
	end
end

-- Fallback for MouseButton1 if InputBegan is weird
UserInputService.MouseButton1Down:Connect(function()
	if CombatModeActive and not IsBlocking then
		print("[Combat] MouseButton1Down Sending ClickAttack")
		Events.ClickAttack:FireServer()
	end
end)
