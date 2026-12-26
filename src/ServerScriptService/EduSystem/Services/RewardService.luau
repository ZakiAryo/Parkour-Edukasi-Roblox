-- ServerScriptService.EduSystem.Services.RewardService
-- Menghitung dan memberikan XP, Score, bonus akurasi, Coin reward (via leaderstats.Coins existing),
-- dan reward penyelesaian level. Seluruh validasi & anti-duplikat dilakukan di server.

local ServerScriptService = game:GetService("ServerScriptService")

local QuestionBank = require(ServerScriptService.EduSystem.Data.QuestionBank)
local PlayerDataService = require(ServerScriptService.EduSystem.Services.PlayerDataService)

local RewardService = {}

-- Guard sesi agar 1 sessionId tidak pernah diberi reward dua kali dalam runtime server
local awardedSessions = {} -- [sessionId] = true

-- Helper: tambah coin secara aman ke leaderstats.Coins yang dibuat oleh CoinsScript existing
local function addCoins(player, amount)
	if not player or amount <= 0 then
		return false, 0
	end
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return false, 0
	end
	local coins = leaderstats:FindFirstChild("Coins")
	if not coins or not coins:IsA("IntValue") then
		return false, 0
	end
	coins.Value += math.floor(amount)
	return true, coins.Value
end

function RewardService.getCoins(player)
	if not player then return 0 end
	local leaderstats = player:FindFirstChild("leaderstats")
	local coins = leaderstats and leaderstats:FindFirstChild("Coins")
	if coins and coins:IsA("IntValue") then
		return coins.Value
	end
	return 0
end

-- Hitung XP, score, dan coin untuk satu hasil sesi kuis
function RewardService.grantQuizReward(player, summary)
	if not player or typeof(summary) ~= "table" then
		return false, "invalid_args"
	end

	local sessionId = summary.sessionId
	if typeof(sessionId) ~= "string" or sessionId == "" then
		return false, "invalid_session_id"
	end

	-- Cek guard duplikat sesi (sinkron sebelum mutasi)
	if awardedSessions[sessionId] then
		return false, "session_already_awarded"
	end
	awardedSessions[sessionId] = true

	local data = PlayerDataService.getData(player)
	if not data then
		return false, "no_player_data"
	end

	local baseXp = 0
	local baseScore = 0
	local totalCorrect = 0
	local totalWrong = 0

	local results = summary.results or {}
	local nowUnix = os.time()

	for _, res in ipairs(results) do
		local qId = res.questionId
		local q = QuestionBank.getById(qId)
		local isCorrect = (res.isCorrect == true)

		-- Update riwayat jawaban
		if typeof(qId) == "string" and qId ~= "" then
			local hist = data.answerHistory[qId]
			if typeof(hist) ~= "table" then
				hist = { attempts = 0, solved = false }
				data.answerHistory[qId] = hist
			end
			hist.attempts += 1
			if isCorrect then
				hist.solved = true
				hist.lastCorrectAt = nowUnix
			end
		end

		if isCorrect then
			totalCorrect += 1
			-- Reward XP & score hanya untuk jawaban benar pertama kali per soal (anti-farming)
			local rewardKey = "question_" .. tostring(qId)
			if not data.claimedRewards[rewardKey] then
				data.claimedRewards[rewardKey] = true
				baseXp += (q and typeof(q.xp) == "number" and q.xp) or 25
				baseScore += (q and typeof(q.points) == "number" and q.points) or 100
			end
		else
			totalWrong += 1
		end
	end

	-- Bonus XP berdasarkan akurasi (hanya diberikan jika ada XP dasar baru)
	local accuracy = tonumber(summary.accuracy) or 0
	local accuracyBonusXp = 0
	if baseXp > 0 then
		if accuracy >= 100 then
			accuracyBonusXp = math.floor(baseXp * 0.5)
		elseif accuracy >= 75 then
			accuracyBonusXp = math.floor(baseXp * 0.25)
		end
	end

	local totalXp = baseXp + accuracyBonusXp
	local coinReward = 0
	if summary.contextId and typeof(summary.contextId) == "string" and summary.contextId ~= "" then
		local ctxKey = "quiz_ctx_" .. summary.contextId
		if accuracy >= 60 and not data.claimedRewards[ctxKey] then
			data.claimedRewards[ctxKey] = true
			coinReward = 10
		end
	elseif totalXp > 0 and accuracy >= 60 then
		-- Berikan coin kecil untuk sesi pertama yang memberikan XP baru
		coinReward = math.max(5, math.floor(totalCorrect * 3))
	end

	-- Terapkan ke data pemain & leaderstats
	data.xp += totalXp
	data.score += baseScore
	data.stats.totalCorrect += totalCorrect
	data.stats.totalWrong += totalWrong

	if coinReward > 0 then
		addCoins(player, coinReward)
	end

	PlayerDataService.markDirty(player)

	return true, {
		xpAwarded = totalXp,
		baseXp = baseXp,
		accuracyBonusXp = accuracyBonusXp,
		scoreAwarded = baseScore,
		coinsAwarded = coinReward,
		totalXp = data.xp,
		totalScore = data.score,
	}
end

-- Reward penyelesaian level (hanya 1x per level)
function RewardService.grantLevelClearReward(player, levelId)
	if not player or typeof(levelId) ~= "number" then
		return false, "invalid_args"
	end
	local lvl = math.floor(levelId)
	local data = PlayerDataService.getData(player)
	if not data then
		return false, "no_player_data"
	end

	local rewardKey = "level_clear_" .. tostring(lvl)
	if data.claimedRewards[rewardKey] then
		return false, "already_claimed"
	end
	-- Tandai sinkron sebelum mutasi reward
	data.claimedRewards[rewardKey] = true

	local xpReward = 50 + (lvl * 10)
	local scoreReward = 200 + (lvl * 50)
	local coinReward = 15 + (lvl * 5)

	data.xp += xpReward
	data.score += scoreReward
	addCoins(player, coinReward)

	PlayerDataService.markDirty(player)

	return true, {
		levelId = lvl,
		xpAwarded = xpReward,
		scoreAwarded = scoreReward,
		coinsAwarded = coinReward,
	}
end

return RewardService
