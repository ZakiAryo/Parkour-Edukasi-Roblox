-- ServerScriptService.EduSystem.Services.PlayerDataService
-- Penyimpanan progress pemain via DataStoreService dengan pcall, retry backoff,
-- autosave berkala, PlayerRemoving, BindToClose, validasi schemaVersion, dan fallback in-memory.
-- Tidak memuat logika XP, reward, atau sesi kuis (masuk fase berikutnya).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.EduSystem.Constants)

local PlayerDataService = {}

local DATASTORE_NAME = Constants.DATASTORE_NAME
local CURRENT_SCHEMA_VERSION = Constants.SCHEMA_VERSION
local MAX_RETRIES = Constants.DATASTORE_MAX_RETRIES
local RETRY_BASE_DELAY = Constants.DATASTORE_RETRY_BASE_DELAY
local AUTOSAVE_INTERVAL = Constants.AUTOSAVE_INTERVAL

local dataStore = nil
local usingFallback = false
local initialized = false
local autosaveRunning = false

local sessionData = {}   -- [userId] = validatedData
local sessionMeta = {}   -- [userId] = { loadedFromStore = bool, dirty = bool, saving = bool }

-- Deep copy helper
local function deepCopy(tbl)
	if typeof(tbl) ~= "table" then
		return tbl
	end
	local copy = {}
	for k, v in pairs(tbl) do
		copy[deepCopy(k)] = deepCopy(v)
	end
	return copy
end

-- Struktur data default
function PlayerDataService.createDefaultData()
	return {
		schemaVersion = CURRENT_SCHEMA_VERSION,
		unlockedLevel = 1,
		currentLevel = 1,
		lastCheckpointId = "",
		xp = 0,
		score = 0,
		completedLevels = {},
		claimedRewards = {},
		answerHistory = {},
		stats = {
			totalCorrect = 0,
			totalWrong = 0,
			bestFinalExamScore = 0,
		},
	}
end

-- Validasi dan normalisasi struktur data + migrasi schemaVersion
function PlayerDataService.validateData(raw)
	local defaultData = PlayerDataService.createDefaultData()
	if typeof(raw) ~= "table" then
		return defaultData
	end

	local data = deepCopy(defaultData)

	if typeof(raw.schemaVersion) == "number" then
		data.schemaVersion = raw.schemaVersion
	end

	-- Migrasi sederhana jika schema lama < CURRENT_SCHEMA_VERSION
	if data.schemaVersion < CURRENT_SCHEMA_VERSION then
		data.schemaVersion = CURRENT_SCHEMA_VERSION
	elseif data.schemaVersion > CURRENT_SCHEMA_VERSION then
		-- Jaga agar tidak merusak field yang tidak dikenal, namun tetap pakai versi valid saat ini
		warn("[PlayerDataService] schemaVersion lebih tinggi dari yang didukung:", data.schemaVersion)
		data.schemaVersion = CURRENT_SCHEMA_VERSION
	end

	if typeof(raw.unlockedLevel) == "number" then
		data.unlockedLevel = math.clamp(math.floor(raw.unlockedLevel), Constants.MIN_LEVEL, Constants.MAX_LEVEL)
	end
	if typeof(raw.currentLevel) == "number" then
		data.currentLevel = math.clamp(math.floor(raw.currentLevel), Constants.MIN_LEVEL, Constants.MAX_LEVEL)
	end
	if typeof(raw.lastCheckpointId) == "string" then
		data.lastCheckpointId = raw.lastCheckpointId
	end
	if typeof(raw.xp) == "number" and raw.xp >= 0 then
		data.xp = math.floor(raw.xp)
	end
	if typeof(raw.score) == "number" and raw.score >= 0 then
		data.score = math.floor(raw.score)
	end

	if typeof(raw.completedLevels) == "table" then
		data.completedLevels = deepCopy(raw.completedLevels)
	end
	if typeof(raw.claimedRewards) == "table" then
		data.claimedRewards = deepCopy(raw.claimedRewards)
	end
	if typeof(raw.answerHistory) == "table" then
		data.answerHistory = deepCopy(raw.answerHistory)
	end

	if typeof(raw.stats) == "table" then
		if typeof(raw.stats.totalCorrect) == "number" and raw.stats.totalCorrect >= 0 then
			data.stats.totalCorrect = math.floor(raw.stats.totalCorrect)
		end
		if typeof(raw.stats.totalWrong) == "number" and raw.stats.totalWrong >= 0 then
			data.stats.totalWrong = math.floor(raw.stats.totalWrong)
		end
		if typeof(raw.stats.bestFinalExamScore) == "number" and raw.stats.bestFinalExamScore >= 0 then
			data.stats.bestFinalExamScore = math.floor(raw.stats.bestFinalExamScore)
		end
	end

	return data
end

local function getStoreKey(userId)
	return "player_" .. tostring(userId)
end

local function initDataStore()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(DATASTORE_NAME)
	end)
	if ok and result then
		dataStore = result
		usingFallback = false
	else
		dataStore = nil
		usingFallback = true
		warn("[PlayerDataService] Gagal mengakses DataStoreService, memakai fallback in-memory:", result)
	end
end

-- Retry helper dengan exponential backoff
local function retryCall(fn, operationName)
	local lastErr = nil
	for attempt = 1, MAX_RETRIES do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		if attempt < MAX_RETRIES then
			local delaySeconds = RETRY_BASE_DELAY * (2 ^ (attempt - 1))
			warn(string.format("[PlayerDataService] %s gagal (percobaan %d/%d): %s. Retry %.1fs...",
				operationName, attempt, MAX_RETRIES, tostring(result), delaySeconds))
			task.wait(delaySeconds)
		end
	end
	return false, lastErr
end

function PlayerDataService.isUsingFallback()
	return usingFallback
end

function PlayerDataService.getData(player)
	if not player then
		return nil
	end
	return sessionData[player.UserId]
end

function PlayerDataService.markDirty(player)
	if not player then
		return
	end
	local meta = sessionMeta[player.UserId]
	if meta then
		meta.dirty = true
	end
end

function PlayerDataService.loadPlayer(player)
	if not player then
		return nil, false
	end
	local userId = player.UserId
	if sessionData[userId] then
		return sessionData[userId], true
	end

	if usingFallback or not dataStore then
		local defaultData = PlayerDataService.createDefaultData()
		sessionData[userId] = defaultData
		sessionMeta[userId] = { loadedFromStore = false, dirty = false, saving = false }
		return defaultData, true
	end

	local key = getStoreKey(userId)
	local ok, rawOrErr = retryCall(function()
		return dataStore:GetAsync(key)
	end, "GetAsync(" .. key .. ")")

	if ok then
		local validated = PlayerDataService.validateData(rawOrErr)
		sessionData[userId] = validated
		sessionMeta[userId] = { loadedFromStore = true, dirty = false, saving = false }
		return validated, true
	else
		-- Fallback aman ke in-memory agar player tetap bisa bermain tanpa crash
		warn("[PlayerDataService] Load gagal untuk userId " .. tostring(userId) .. ", memakai data default in-memory:", rawOrErr)
		local defaultData = PlayerDataService.createDefaultData()
		sessionData[userId] = defaultData
		sessionMeta[userId] = { loadedFromStore = false, dirty = false, saving = false }
		return defaultData, false
	end
end

function PlayerDataService.savePlayer(player, forceSave)
	if not player then
		return false, "invalid_player"
	end
	local userId = player.UserId
	local data = sessionData[userId]
	local meta = sessionMeta[userId]
	if not data or not meta then
		return false, "no_session_data"
	end

	-- Jika sedang menyimpan, hindari overlap
	if meta.saving then
		return false, "already_saving"
	end

	-- Jika load gagal dari store, jangan timpa data cloud pemain dengan data default
	if not usingFallback and not meta.loadedFromStore and not forceSave then
		return false, "fallback_session_not_saved"
	end

	if not forceSave and not meta.dirty then
		return true, "not_dirty"
	end

	if usingFallback or not dataStore then
		meta.dirty = false
		return true, "in_memory_fallback"
	end

	meta.saving = true
	local key = getStoreKey(userId)
	local payload = PlayerDataService.validateData(data)

	local ok, err = retryCall(function()
		dataStore:SetAsync(key, payload)
	end, "SetAsync(" .. key .. ")")

	meta.saving = false

	if ok then
		meta.dirty = false
		return true, "saved"
	else
		warn("[PlayerDataService] Save gagal untuk userId " .. tostring(userId) .. ":", err)
		return false, err
	end
end

function PlayerDataService.saveAll(forceSave)
	local results = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local ok, reason = PlayerDataService.savePlayer(player, forceSave)
		results[player.UserId] = { ok = ok, reason = reason }
	end
	return results
end

-- API uji internal untuk simulasi kegagalan DataStore (aman untuk unit test di Studio)
function PlayerDataService._setFallbackMode(enabled)
	usingFallback = (enabled == true)
	if not usingFallback and not dataStore then
		initDataStore()
	end
end

function PlayerDataService.init()
	if initialized then
		return
	end
	initialized = true

	initDataStore()

	Players.PlayerAdded:Connect(function(player)
		PlayerDataService.loadPlayer(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		PlayerDataService.savePlayer(player, false)
		sessionData[player.UserId] = nil
		sessionMeta[player.UserId] = nil
	end)

	-- Tangani pemain yang sudah berada di server sebelum init selesai
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			PlayerDataService.loadPlayer(player)
		end)
	end

	-- Autosave berkala
	if not autosaveRunning then
		autosaveRunning = true
		task.spawn(function()
			while true do
				task.wait(AUTOSAVE_INTERVAL)
				PlayerDataService.saveAll(false)
			end
		end)
	end

	-- Simpan seluruh pemain saat server ditutup
	game:BindToClose(function()
		local players = Players:GetPlayers()
		local pending = #players
		if pending == 0 then
			return
		end
		for _, player in ipairs(players) do
			task.spawn(function()
				PlayerDataService.savePlayer(player, false)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 20
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return PlayerDataService
