local AttackHitboxes = {}

function AttackHitboxes.CreateHitbox(character, size, offset)
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return {} end

	local overlapParams = OverlapParams.new()
	overlapParams.FilterDescendantsInstances = {character}
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude

	local hitboxCFrame = rootPart.CFrame * CFrame.new(offset)
	local parts = workspace:GetPartBoundsInBox(hitboxCFrame, size, overlapParams)

	local charactersHit = {}
	for _, part in parts do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and model:FindFirstChild("Humanoid") and not table.find(charactersHit, model) then
			table.insert(charactersHit, model)
		end
	end

	return charactersHit
end

return AttackHitboxes
