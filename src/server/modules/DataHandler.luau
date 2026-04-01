local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	for _, v in script.PlayerValues:GetChildren() do
		v:Clone().Parent = player
	end
	
end)