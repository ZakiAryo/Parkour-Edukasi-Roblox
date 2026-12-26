-- Sistem Checkpoint Terpusat (ServerScriptService.CheckpointSystem)
-- Mengelola checkpoint di Workspace.Checkpoints, tag CollectionService "Checkpoint",
-- serta pad Checkpoint existing di Level 1 & Level 3 tanpa memindahkannya.
-- Hanya memasang SATU listener CharacterAdded per pemain (tidak pernah di dalam onTouched).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local CHECKPOINT_TAG = "Checkpoint"
local checkpointsFolder = workspace:FindFirstChild("Checkpoints")

-- menyimpan checkpoint terakhir per pemain
local lastCheckpoint = {}
local playerConnections = {} -- [player] = { CharacterAdded conn, ... }

-- tampilkan pesan "checkpoint updated" bergaya pixel di layar pemain
local function showCheckpointMessage(player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if not playerGui then return end

	-- hindari duplikat kalau pesan lama masih ada
	local old = playerGui:FindFirstChild("CheckpointMessage")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CheckpointMessage"
	gui.ResetOnSpawn = false
	gui.Parent = playerGui

	local label = Instance.new("TextLabel")
	label.Name = "Message"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.25)
	label.Size = UDim2.fromScale(0.95, 0.18)
	label.BackgroundTransparency = 1
	label.Text = "checkpoint updated"
	label.Font = Enum.Font.Arcade
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 215, 0)
	label.TextTransparency = 1
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.4
	label.Parent = gui

	local sound = Instance.new("Sound")
	sound.Name = "CheckpointSound"
	sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	sound.Volume = 0.6
	sound.Parent = gui
	sound:Play()

	local fadeIn = TweenService:Create(label, TweenInfo.new(0.25), { TextTransparency = 0, TextStrokeTransparency = 0.2 })
	fadeIn:Play()
	fadeIn.Completed:Wait()
	task.wait(1.2)
	local fadeOut = TweenService:Create(label, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 })
	fadeOut:Play()
	fadeOut.Completed:Wait()
	gui:Destroy()
end

local function onPlayerRespawn(player, character)
	local pad = lastCheckpoint[player]
	if pad and pad.Parent then
		-- tunggu sebentar sampai karakter benar-benar muncul
		task.wait()
		if character and character.Parent then
			character:MoveTo(pad.Position + Vector3.new(0, 4, 0))
		end
	end
end

local function onPadTouched(pad, otherPart)
	if not otherPart then return end
	local character = otherPart.Parent
	if not character then return end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	if lastCheckpoint[player] ~= pad then
		lastCheckpoint[player] = pad
		-- efek visual: kedip hijau sebentar saat checkpoint aktif
		local origColor = pad.Color
		pad.Color = Color3.fromRGB(120, 255, 120)
		task.delay(0.5, function()
			if pad.Parent then pad.Color = origColor end
		end)
		task.spawn(showCheckpointMessage, player)
	end
end

local function setupPad(pad)
	if not (pad and pad:IsA("BasePart")) then return end
	if pad:GetAttribute("CheckpointConnected") then return end
	pad:SetAttribute("CheckpointConnected", true)
	pad.Touched:Connect(function(otherPart)
		onPadTouched(pad, otherPart)
	end)
end

local function onPlayerAdded(player)
	if playerConnections[player] then return end
	playerConnections[player] = player.CharacterAdded:Connect(function(character)
		onPlayerRespawn(player, character)
	end)
end

local function onPlayerRemoving(player)
	if playerConnections[player] then
		playerConnections[player]:Disconnect()
		playerConnections[player] = nil
	end
	lastCheckpoint[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

-- 1. Workspace.Checkpoints
if checkpointsFolder then
	for _, child in ipairs(checkpointsFolder:GetChildren()) do
		setupPad(child)
	end
	checkpointsFolder.ChildAdded:Connect(setupPad)
end

-- 2. Tag CollectionService "Checkpoint"
for _, tagged in ipairs(CollectionService:GetTagged(CHECKPOINT_TAG)) do
	setupPad(tagged)
end
CollectionService:GetInstanceAddedSignal(CHECKPOINT_TAG):Connect(setupPad)

-- 3. Daftarkan pad Checkpoint existing Level 1 & Level 3 tanpa memindahkannya
for _, levelName in ipairs({ "Level 1", "Level 3" }) do
	local lvlFolder = workspace:FindFirstChild(levelName)
	local cpPart = lvlFolder and lvlFolder:FindFirstChild("Checkpoint")
	if cpPart and cpPart:IsA("BasePart") then
		setupPad(cpPart)
	end
end
