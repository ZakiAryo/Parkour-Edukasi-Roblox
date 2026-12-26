--[[
	Fly Handler (Client)
	Dipicu oleh server lewat AdminFlyRemote saat admin mengetik /fly atau /unfly.
	Kontrol: W/A/S/D gerak sesuai arah kamera, Space naik, LeftControl turun.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local flyRemote = ReplicatedStorage:WaitForChild("AdminFlyRemote")

local player = Players.LocalPlayer

local FLY_SPEED = 60
local flying = false
local cleanup = nil

local function stopFly(character)
	if cleanup then
		cleanup()
		cleanup = nil
	end
end

local function startFly(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp then
		return
	end

	stopFly(character)

	local attachment = Instance.new("Attachment")
	attachment.Parent = hrp

	-- Kunci rotasi agar karakter tidak muter/tumbling saat terbang
	local alignOrientation = Instance.new("AlignOrientation")
	alignOrientation.Attachment0 = attachment
	alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	alignOrientation.MaxTorque = 100000
	alignOrientation.Responsiveness = 40
	alignOrientation.CFrame = CFrame.new(Vector3.zero, Vector3.new(0, 0, -1))
	alignOrientation.Parent = hrp

	local linearVelocity = Instance.new("LinearVelocity")
	linearVelocity.Attachment0 = attachment
	linearVelocity.MaxForce = 100000
	linearVelocity.VectorVelocity = Vector3.zero
	linearVelocity.Parent = hrp

	local renderConn = RunService.RenderStepped:Connect(function()
		-- Arah gerak relatif ke kamera (MoveDirection sudah world-space)
		local moveDir = humanoid.MoveDirection
		local velocity = Vector3.new(moveDir.X, 0, moveDir.Z) * FLY_SPEED

		-- Hadapkan karakter ke arah gerakan (belok mengikuti W/A/S/D)
		local horizontal = Vector3.new(moveDir.X, 0, moveDir.Z)
		if horizontal.Magnitude > 0.01 then
			alignOrientation.CFrame = CFrame.lookAt(Vector3.zero, horizontal)
		end

		-- Naik / turun manual
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			velocity = velocity + Vector3.new(0, FLY_SPEED, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			velocity = velocity - Vector3.new(0, FLY_SPEED, 0)
		end

		linearVelocity.VectorVelocity = velocity
	end)

	cleanup = function()
		renderConn:Disconnect()
		linearVelocity:Destroy()
		alignOrientation:Destroy()
		attachment:Destroy()
	end
end

flyRemote.OnClientEvent:Connect(function(enable)
	local character = player.Character
	if not character then
		return
	end

	if enable == "denied" then
		-- Bukan admin, tidak terjadi apa-apa
		return
	end

	if enable == true then
		flying = true
		startFly(character)
	elseif enable == false and flying then
		flying = false
		stopFly(character)
	end
end)

-- Matikan fly otomatis saat karakter respawn
player.CharacterAdded:Connect(function(character)
	flying = false
end)
