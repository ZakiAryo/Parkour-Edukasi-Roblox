-- ServerScriptService.EduSystem.Services.LevelService
-- Mengelola level yang terbuka, level yang selesai, sinkronisasi ProgressUpdated ke client,
-- dan validasi teleportasi antar level di server. Tidak mengubah desain Level 1–4.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local LevelConfig = require(ServerScriptService.EduSystem.Data.LevelConfig)
local PlayerDataService = require(ServerScriptService.EduSystem.Services.PlayerDataService)
local RewardService = require(ServerScriptService.EduSystem.Services.RewardService)

local remotesFolder = ReplicatedStorage.EduSystem.Remotes
local progressEvent = remotesFolder:WaitForChild("ProgressUpdated")
local teleportRemote = remotesFolder:WaitForChild("RequestTeleport")
local gateEvent = remotesFolder:WaitForChild("GateStateChanged")

local LevelService = {}

local initialized = false
local lastTeleportAt = {} -- [userId] = os.clock()
local lastFinishTouchAt = {} -- [userId] = os.clock()
local connectedFinishes = {}
local TELEPORT_COOLDOWN = 2.0

-- Hitung target XP untuk progress bar HUD (setiap 250 XP per tier)
local XP_PER_TIER = 250

function LevelService.getProgressSnapshot(player)
	if not player then return nil end
	local data = PlayerDataService.getData(player)
	if not data then return nil end

	local completedCount = 0
	for _, done in pairs(data.completedLevels) do
		if done then completedCount += 1 end
	end

	local xpIntoTier = data.xp % XP_PER_TIER
	return {
		currentLevel = data.currentLevel,
		unlockedLevel = data.unlockedLevel,
		maxLevel = Constants.MAX_LEVEL,
		xp = data.xp,
		xpTierCurrent = xpIntoTier,
		xpTierTarget = XP_PER_TIER,
		score = data.score,
		coins = RewardService.getCoins(player),
		completedCount = completedCount,
		completedLevels = table.clone(data.completedLevels),
	}
end

function LevelService.sendProgress(player)
	local snap = LevelService.getProgressSnapshot(player)
	if snap and player.Parent then
		progressEvent:FireClient(player, snap)
	end
	return snap
end

function LevelService.isLevelUnlocked(player, levelId)
	if not player or typeof(levelId) ~= "number" then
		return false
	end
	local data = PlayerDataService.getData(player)
	if not data then return false end
	return math.floor(levelId) <= data.unlockedLevel
end

function LevelService.completeLevel(player, levelId, source)
	if not player or typeof(levelId) ~= "number" then
		return false, "invalid_args"
	end
	local lvl = math.floor(levelId)
	local levelInfo = LevelConfig.getLevel(lvl)
	if not levelInfo then
		return false, "invalid_level"
	end

	local data = PlayerDataService.getData(player)
	if not data then
		return false, "no_player_data"
	end

	-- Server-side gate: pemain tidak boleh menyelesaikan level yang belum terbuka
	if lvl > data.unlockedLevel then
		return false, "level_locked"
	end

	local wasCompleted = (data.completedLevels[lvl] == true)
	data.completedLevels[lvl] = true

	local nextUnlocked = false
	if lvl < Constants.MAX_LEVEL and data.unlockedLevel <= lvl then
		data.unlockedLevel = lvl + 1
		nextUnlocked = true
	end

	data.currentLevel = math.min(Constants.MAX_LEVEL, lvl)
	PlayerDataService.markDirty(player)

	local rewardOk, rewardInfo = RewardService.grantLevelClearReward(player, lvl)
	PlayerDataService.savePlayer(player, false)
	LevelService.sendProgress(player)

	return true, {
		levelId = lvl,
		firstClear = not wasCompleted,
		nextUnlocked = nextUnlocked,
		unlockedLevel = data.unlockedLevel,
		rewardGranted = rewardOk,
		reward = rewardOk and rewardInfo or nil,
		source = source,
	}
end

-- Dipanggil dari integrasi QuizService setelah sesi selesai
function LevelService.handleQuizSessionComplete(player, summary)
	local rewardOk, rewardInfo = RewardService.grantQuizReward(player, summary)

	-- Aturan unlock dari kuis: jika sesi dikaitkan dengan levelId & akurasi >= 60%,
	-- tandai level selesai (opsional lewat flag summary.unlockOnPass) atau tetap sinkronkan progres.
	if summary.unlockOnPass == true and typeof(summary.levelId) == "number" then
		local accuracy = tonumber(summary.accuracy) or 0
		if accuracy >= 60 then
			LevelService.completeLevel(player, summary.levelId, "quiz_pass")
			return rewardOk, rewardInfo
		end
	end

	PlayerDataService.savePlayer(player, false)
	LevelService.sendProgress(player)
	return rewardOk, rewardInfo
end

function LevelService.teleportToLevel(player, targetLevelId)
	if not player or typeof(targetLevelId) ~= "number" or targetLevelId ~= targetLevelId then
		return false, "invalid_args"
	end
	local lvl = math.floor(targetLevelId)
	local levelInfo = LevelConfig.getLevel(lvl)
	if not levelInfo then
		return false, "invalid_level"
	end
	if not LevelService.isLevelUnlocked(player, lvl) then
		return false, "level_locked"
	end
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false, "no_character"
	end
	local folder = workspace:FindFirstChild(levelInfo.workspaceFolder)
	local startPart = folder and folder:FindFirstChild("Start")
	if startPart and startPart:IsA("BasePart") then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = startPart.CFrame + Vector3.new(0, 4, 0)
		local data = PlayerDataService.getData(player)
		if data then
			data.currentLevel = lvl
			PlayerDataService.markDirty(player)
		end
		LevelService.sendProgress(player)
		return true, "teleported"
	end
	return false, "missing_start"
end

local function handleTeleportRequest(player, targetLevelId)
	if typeof(targetLevelId) ~= "number" or targetLevelId ~= targetLevelId then
		return
	end
	local lvl = math.floor(targetLevelId)
	local levelInfo = LevelConfig.getLevel(lvl)
	if not levelInfo then
		return
	end

	local now = os.clock()
	if lastTeleportAt[player.UserId] and (now - lastTeleportAt[player.UserId]) < TELEPORT_COOLDOWN then
		return
	end
	lastTeleportAt[player.UserId] = now

	if not LevelService.isLevelUnlocked(player, lvl) then
		return
	end

	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local folder = workspace:FindFirstChild(levelInfo.workspaceFolder)
	local startPart = folder and folder:FindFirstChild("Start")
	if startPart and startPart:IsA("BasePart") then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = startPart.CFrame + Vector3.new(0, 4, 0)
		local data = PlayerDataService.getData(player)
		if data then
			data.currentLevel = lvl
			PlayerDataService.markDirty(player)
		end
		LevelService.sendProgress(player)
	end
end

function LevelService.init()
	if initialized then
		return
	end
	initialized = true

	teleportRemote.OnServerEvent:Connect(handleTeleportRequest)

	-- Listener tag CollectionService "LevelFinish" (End part setiap level)
	local function setupFinishPart(part)
		if not part:IsA("BasePart") or connectedFinishes[part] then return end
		connectedFinishes[part] = true
		part.Touched:Connect(function(hit)
			local char = hit and hit.Parent
			local player = char and Players:GetPlayerFromCharacter(char)
			if not player then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return end

			local now = os.clock()
			if lastFinishTouchAt[player.UserId] and (now - lastFinishTouchAt[player.UserId]) < 2.0 then
				return
			end
			lastFinishTouchAt[player.UserId] = now

			local levelId = part:GetAttribute(Constants.ATTRIBUTES.LEVEL_ID)
			if typeof(levelId) ~= "number" then return end

			local data = PlayerDataService.getData(player)
			-- Level 1-3 tidak memiliki tag LevelFinish di Workspace (desain terkunci).
			-- Saat pemain benar-benar mencapai Level 4.End, sinkronkan progression L1-L3 agar L4->L5->...->L10 tidak buntu di unlockedLevel=1.
			if data and levelId == 4 and data.unlockedLevel < 4 then
				for prev = 1, 3 do
					data.completedLevels[prev] = true
				end
				data.unlockedLevel = 4
				PlayerDataService.markDirty(player)
			end

			local beforeUnlocked = data and data.unlockedLevel or -1
			local ok, info = LevelService.completeLevel(player, levelId, "level_finish")
			local afterData = PlayerDataService.getData(player)
			local afterUnlocked = afterData and afterData.unlockedLevel or -1

			print(string.format(
				"[LevelService] LevelFinish userId=%d levelId=%d ok=%s status=%s unlocked=%d->%d",
				player.UserId, levelId, tostring(ok),
				tostring(type(info) == "table" and "completed" or info),
				beforeUnlocked, afterUnlocked
			))

			if ok and info and levelId < Constants.MAX_LEVEL then
				-- Tidak lagi melakukan auto-teleport mendadak ke depan saat menginjak End kuning.
				-- Progression tetap tercatat dan level berikutnya terbuka; pemain berjalan alami melewati jembatan.
				gateEvent:FireClient(player, "level_" .. tostring(levelId), "notice", {
					message = string.format("Level %d selesai! Level %d terbuka — lanjutkan ke depan!", levelId, levelId + 1),
				})
			elseif not ok and info == "level_locked" then
				gateEvent:FireClient(player, "level_" .. tostring(levelId), "notice", {
					message = string.format("Level %d belum terbuka. Selesaikan Level %d terlebih dahulu.", levelId, levelId - 1),
				})
			end
		end)
	end

	CollectionService:GetInstanceAddedSignal(Constants.TAGS.LEVEL_FINISH):Connect(setupFinishPart)
	CollectionService:GetInstanceRemovedSignal(Constants.TAGS.LEVEL_FINISH):Connect(function(inst)
		connectedFinishes[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(Constants.TAGS.LEVEL_FINISH)) do
		setupFinishPart(inst)
	end

	Players.PlayerAdded:Connect(function(player)
		-- Tunggu sebentar agar PlayerDataService & leaderstats selesai inisialisasi
		task.delay(0.5, function()
			if player.Parent then
				LevelService.sendProgress(player)
			end
		end)
		-- Kirim update setiap kali coin berubah dari CoinsScript existing
		task.spawn(function()
			local leaderstats = player:WaitForChild("leaderstats", 15)
			local coins = leaderstats and leaderstats:WaitForChild("Coins", 10)
			if coins and coins:IsA("IntValue") then
				coins.Changed:Connect(function()
					LevelService.sendProgress(player)
				end)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastTeleportAt[player.UserId] = nil
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		task.delay(0.2, function()
			if player.Parent then
				LevelService.sendProgress(player)
			end
		end)
	end
end

return LevelService
