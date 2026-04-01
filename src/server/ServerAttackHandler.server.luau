local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Events = ReplicatedStorage:WaitForChild("Events")
local AttackHitboxes = require(script.Parent.AttackHitBoxes)

local PunchAnimationCycle = script:WaitForChild("PunchAnimationCycle")

local ClickAttackDebounces = {}
local ActiveAttackTracks = {}

local ATTACK_CONFIG = {
	["Punch1"] = {damage = 10, hitWindow = 0.25, size = Vector3.new(4, 4, 4), offset = Vector3.new(0, 0, -2.5)},
	["Punch2"] = {damage = 10, hitWindow = 0.25, size = Vector3.new(4, 4, 4), offset = Vector3.new(0, 0, -2.5)},
	["Punch3"] = {damage = 10, hitWindow = 0.25, size = Vector3.new(4, 4, 4), offset = Vector3.new(0, 0, -2.5)},
	["Punch4"] = {damage = 10, hitWindow = 0.25, size = Vector3.new(4, 4, 4), offset = Vector3.new(0, 0, -2.5)},
	["Punch5"] = {damage = 20, hitWindow = 0.4, size = Vector3.new(5, 5, 5), offset = Vector3.new(0, 0, -3)},
}

local function getAnimator(humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	return animator
end

local function stopPreviousAttackTrack(player)
	local oldTrack = ActiveAttackTracks[player]
	if oldTrack and oldTrack.IsPlaying then
		oldTrack:Stop(0.05)
	end
	ActiveAttackTracks[player] = nil
end

Events.ClickAttack.OnServerEvent:Connect(function(player)
	print("[Server] ClickAttack received from", player.Name)

	local character = player.Character
	if not character then
		warn("[Server] No character")
		return
	end
	
	
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		warn("[Server] No humanoid or dead")
		return
	end

	if ClickAttackDebounces[player] then
		warn("[Server] Debounced")
		return
	end

	ClickAttackDebounces[player] = true

	local punchCombo = player:FindFirstChild("PunchCombo")
	if not punchCombo then
		warn("[Server] PunchCombo not found on player")
		ClickAttackDebounces[player] = nil
		return
	end

	-- Safety clamp
	if punchCombo.Value < 1 or punchCombo.Value > 5 then
		punchCombo.Value = 1
	end

	local animationName = "Punch" .. tostring(punchCombo.Value)
	local animationObject = PunchAnimationCycle:FindFirstChild(animationName)

	if not animationObject then
		warn("[Server] Animation not found:", animationName)
		ClickAttackDebounces[player] = nil
		return
	end

	print("[Server] Combo:", punchCombo.Value)
	print("[Server] Animation chosen:", animationObject.Name)
	print("[Server] Animation ID:", animationObject.AnimationId)

	local animator = getAnimator(humanoid)

	stopPreviousAttackTrack(player)

	local loadedAnim
	local success, err = pcall(function()
		loadedAnim = animator:LoadAnimation(animationObject)
	end)

	if not success or not loadedAnim then
		warn("[Server] Failed to load animation:", err)
		ClickAttackDebounces[player] = nil
		return
	end
	

	-- Force higher priority so default movement/idle doesn't dominate
	loadedAnim.Priority = Enum.AnimationPriority.Action
	loadedAnim:Play(0.05, 1, 1.2)
	
	task.wait(0.1)
	print("[Server] Animation length after wait:", loadedAnim.Length)

	ActiveAttackTracks[player] = loadedAnim

	print("[Server] Animation played:", animationName)

	local config = ATTACK_CONFIG[animationName]
	if config then
		task.delay(config.hitWindow, function()
			if not character.Parent then
				return
			end

			local hitCharacters = AttackHitboxes.CreateHitbox(character, config.size, config.offset)

			for _, hitChar in hitCharacters do
				local targetHumanoid = hitChar:FindFirstChild("Humanoid")
				if targetHumanoid and targetHumanoid.Health > 0 then
					targetHumanoid:TakeDamage(config.damage)
					print("[Combat]", player.Name, "hit", hitChar.Name, "for", config.damage, "damage")
				end
			end
		end)
	end

	if punchCombo.Value >= 5 then
		punchCombo.Value = 1
	else
		punchCombo.Value += 1
	end

	task.wait(0.35)
	ClickAttackDebounces[player] = nil
end)
Players.PlayerRemoving:Connect(function(player)
	ClickAttackDebounces[player] = nil
	ActiveAttackTracks[player] = nil
end)