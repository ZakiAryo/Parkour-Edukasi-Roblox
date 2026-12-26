--[[
	FallDetection
	Mendeteksi pemain yang jatuh dari trek parkour dan menteleport mereka
	kembali ke posisi aman terakhir (posisi terakhir saat masih berpijak).
	Berguna selama trek belum punya checkpoint.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Konfigurasi
local FALL_DISTANCE = 35 -- jarak jatuh (studs) sebelum dianggap jatuh dari trek
local RESPAWN_OFFSET = 3 -- jarak ke atas saat teleport balik biar gak nyangkut di lantai

local trackedPlayers = {}

local CollectionService = game:GetService("CollectionService")

local function isSafeFloorPart(character, rootPart)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(rootPart.Position, Vector3.new(0, -6, 0), params)
	local part = hit and hit.Instance
	if not part then
		return true
	end
	if part:GetAttribute("NoSafePoint") == true or CollectionService:HasTag(part, "NoSafePoint") then
		return false
	end
	return true
end

local function stopTracking(player)
	if trackedPlayers[player] then
		trackedPlayers[player] = nil
	end
end

local function onCharacterAdded(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local rootPart = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoid or not rootPart then return end

	local data = {
		safeCFrame = rootPart.CFrame,
	}
	trackedPlayers[player] = data

	-- Update posisi aman selama pemain masih berpijak di sesuatu
	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Freefall then
			-- mulai pantau jatuhnya
			data.falling = true
		elseif newState == Enum.HumanoidStateType.Landed
			or newState == Enum.HumanoidStateType.Running
			or newState == Enum.HumanoidStateType.RunningNoPhysics then
			data.falling = false
			if isSafeFloorPart(character, rootPart) then
				data.safeCFrame = rootPart.CFrame
			end
		end
	end)

	-- Juga update posisi aman tiap frame saat pemain jalan normal di lantai
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not player.Parent or not character.Parent or not rootPart.Parent then
			conn:Disconnect()
			stopTracking(player)
			return
		end

		-- Simpan posisi aman terakhir selagi tidak sedang jatuh/bebas
		if humanoid.FloorMaterial ~= Enum.Material.Air and not data.falling and isSafeFloorPart(character, rootPart) then
			data.safeCFrame = rootPart.CFrame
		end

		-- Deteksi jatuh: posisi sekarang jauh di bawah posisi aman terakhir
		if data.falling and rootPart.Position.Y < data.safeCFrame.Position.Y - FALL_DISTANCE then
			data.falling = false
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.CFrame = data.safeCFrame + Vector3.new(0, RESPAWN_OFFSET, 0)
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		end)

	character.AncestryChanged:Connect(function(_, parent)
		if not parent then
			conn:Disconnect()
			stopTracking(player)
		end
	end)
end

local function onPlayerAdded(player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(stopTracking)