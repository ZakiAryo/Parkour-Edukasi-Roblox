-- ServerScriptService.EduSystem.Services.QuizService
-- Reusable Quiz Engine (server-authoritative) untuk seluruh 10 level.
-- Mengelola sesi kuis, pemilihan soal (70% easy, 25% medium, 5% challenge),
-- anti-repeat dalam sesi, validasi jawaban di server, anti-spam/submit ganda,
-- hint, dan feedback/explanation. Tidak pernah mengirim kunci jawaban ke client.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local LevelConfig = require(ServerScriptService.EduSystem.Data.LevelConfig)
local QuestionBank = require(ServerScriptService.EduSystem.Data.QuestionBank)

local remotesFolder = ReplicatedStorage.EduSystem.Remotes
local sessionEvent = remotesFolder:WaitForChild("QuizSessionEvent")
local actionEvent = remotesFolder:WaitForChild("QuizActionEvent")

local QuizService = {}

local SUBMIT_COOLDOWN = Constants.SUBMIT_COOLDOWN or 0.5
local MAX_TEXT_LEN = Constants.MAX_TEXT_ANSWER_LENGTH or 120

local initialized = false
local activeSessions = {}   -- [userId] = session
local lastActionAt = {}     -- [userId] = os.clock()
local lastSubmitAt = {}     -- [userId] = os.clock()
local completeListeners = {}

function QuizService.onSessionComplete(callback)
	if typeof(callback) == "function" then
		table.insert(completeListeners, callback)
	end
end

-- Helper: acak isi array (Fisher-Yates)
local function shuffle(list)
	local copy = table.clone(list)
	for i = #copy, 2, -1 do
		local j = math.random(1, i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	return copy
end

-- Normalisasi string untuk perbandingan text_input
local function normalizeText(str, caseSensitive)
	local trimmed = string.gsub(str, "^%s*(.-)%s*$", "%1")
	trimmed = string.gsub(trimmed, "%s+", " ")
	if not caseSensitive then
		trimmed = string.lower(trimmed)
	end
	return trimmed
end

-- Sanitasi soal sebelum dikirim ke client (TANPA `answer`!)
local function sanitizeQuestion(q, index, total)
	local payload = {
		questionId = q.id,
		topic = q.topic,
		type = q.type,
		difficulty = q.difficulty,
		prompt = q.prompt,
		index = index,
		total = total,
		hasHint = (typeof(q.hint) == "string" and q.hint ~= ""),
	}

	if q.type == Constants.QUESTION_TYPES.MULTIPLE_CHOICE then
		payload.options = table.clone(q.options or {})
	elseif q.type == Constants.QUESTION_TYPES.TRUE_FALSE then
		payload.options = { "Benar", "Salah" }
	elseif q.type == Constants.QUESTION_TYPES.LOGIC_PUZZLE and typeof(q.options) == "table" then
		payload.options = table.clone(q.options)
	end

	return payload
end

-- Hitung kuota kesulitan 70% easy, 25% medium, 5% challenge
local function computeDifficultyCounts(totalCount, mix)
	local easyShare = (mix and mix.easy) or 0.70
	local medShare = (mix and mix.medium) or 0.25

	local easyCount = math.floor(totalCount * easyShare + 0.5)
	local medCount = math.floor(totalCount * medShare + 0.5)
	local chalCount = totalCount - easyCount - medCount

	if chalCount < 0 then
		chalCount = 0
		if easyCount + medCount > totalCount then
			medCount = math.max(0, totalCount - easyCount)
		end
	end

	return {
		easy = easyCount,
		medium = medCount,
		challenge = chalCount,
	}
end

-- Pilih daftar soal unik sesuai distribusi kesulitan; fallback rapi jika pool terbatas
local function selectQuestions(pool, desiredCount, difficultyMix, excludeIds)
	local excludeSet = {}
	if typeof(excludeIds) == "table" then
		for _, id in ipairs(excludeIds) do
			excludeSet[id] = true
		end
	end

	local buckets = {
		easy = {},
		medium = {},
		challenge = {},
	}
	local allAvailable = {}

	for _, q in ipairs(pool) do
		if not excludeSet[q.id] then
			table.insert(allAvailable, q)
			if buckets[q.difficulty] then
				table.insert(buckets[q.difficulty], q)
			else
				table.insert(buckets.easy, q)
			end
		end
	end

	-- Jika semua soal ter-exclude, gunakan pool penuh agar sesi tetap bisa berjalan
	if #allAvailable == 0 then
		for _, q in ipairs(pool) do
			table.insert(allAvailable, q)
			if buckets[q.difficulty] then
				table.insert(buckets[q.difficulty], q)
			else
				table.insert(buckets.easy, q)
			end
		end
	end

	buckets.easy = shuffle(buckets.easy)
	buckets.medium = shuffle(buckets.medium)
	buckets.challenge = shuffle(buckets.challenge)
	allAvailable = shuffle(allAvailable)

	local targetCount = math.min(desiredCount, #allAvailable)
	if targetCount <= 0 then
		return {}
	end

	local quotas = computeDifficultyCounts(targetCount, difficultyMix)
	local selected = {}
	local used = {}

	local function pullFromBucket(name, amount)
		local list = buckets[name]
		if not list then return end
		local taken = 0
		for _, q in ipairs(list) do
			if taken >= amount then break end
			if not used[q.id] then
				used[q.id] = true
				table.insert(selected, q)
				taken += 1
			end
		end
	end

	pullFromBucket("easy", quotas.easy)
	pullFromBucket("medium", quotas.medium)
	pullFromBucket("challenge", quotas.challenge)

	-- Lengkapi kekurangan dari sisa soal yang belum terpakai
	if #selected < targetCount then
		for _, q in ipairs(allAvailable) do
			if #selected >= targetCount then break end
			if not used[q.id] then
				used[q.id] = true
				table.insert(selected, q)
			end
		end
	end

	return shuffle(selected)
end

-- Validasi jawaban di server untuk 4 tipe soal
function QuizService.validateAnswer(question, rawAnswer)
	if not question then
		return false, "invalid_question"
	end

	local qType = question.type
	if qType == Constants.QUESTION_TYPES.MULTIPLE_CHOICE then
		if typeof(rawAnswer) ~= "number" or rawAnswer ~= rawAnswer then
			return false, "invalid_type"
		end
		local idx = math.floor(rawAnswer)
		if idx ~= rawAnswer or idx < 1 or idx > #(question.options or {}) then
			return false, "out_of_range"
		end
		return (idx == question.answer), "ok"

	elseif qType == Constants.QUESTION_TYPES.TRUE_FALSE then
		if typeof(rawAnswer) == "boolean" then
			return (rawAnswer == question.answer), "ok"
		elseif typeof(rawAnswer) == "number" then
			if rawAnswer == 1 then
				return (true == question.answer), "ok"
			elseif rawAnswer == 2 then
				return (false == question.answer), "ok"
			end
			return false, "out_of_range"
		end
		return false, "invalid_type"

	elseif qType == Constants.QUESTION_TYPES.TEXT_INPUT then
		if typeof(rawAnswer) ~= "string" then
			return false, "invalid_type"
		end
		if #rawAnswer > MAX_TEXT_LEN then
			return false, "too_long"
		end
		local submitted = normalizeText(rawAnswer, question.caseSensitive == true)
		if submitted == "" then
			return false, "empty_answer"
		end

		if typeof(question.answer) == "string" then
			return (submitted == normalizeText(question.answer, question.caseSensitive == true)), "ok"
		elseif typeof(question.answer) == "table" then
			for _, alias in ipairs(question.answer) do
				if typeof(alias) == "string" and submitted == normalizeText(alias, question.caseSensitive == true) then
					return true, "ok"
				end
			end
			return false, "ok"
		end
		return false, "invalid_bank_answer"

	elseif qType == Constants.QUESTION_TYPES.LOGIC_PUZZLE then
		if typeof(question.options) == "table" and typeof(question.answer) == "number" then
			if typeof(rawAnswer) ~= "number" or rawAnswer ~= rawAnswer then
				return false, "invalid_type"
			end
			local idx = math.floor(rawAnswer)
			if idx ~= rawAnswer or idx < 1 or idx > #question.options then
				return false, "out_of_range"
			end
			return (idx == question.answer), "ok"
		elseif typeof(question.answer) == "string" then
			if typeof(rawAnswer) ~= "string" or #rawAnswer > MAX_TEXT_LEN then
				return false, "invalid_type"
			end
			return (normalizeText(rawAnswer, false) == normalizeText(question.answer, false)), "ok"
		end
		return false, "unsupported_puzzle_answer"
	end

	return false, "unsupported_type"
end

local function sendToClient(player, action, data)
	if player and player.Parent then
		sessionEvent:FireClient(player, {
			action = action,
			data = data,
		})
	end
end

local function sendCurrentQuestion(player, session)
	local q = session.questions[session.currentIndex]
	if not q then
		return
	end
	session.answeredCurrent = false
	session.hintShown = false

	sendToClient(player, "show_question", {
		sessionId = session.sessionId,
		title = session.title,
		levelId = session.levelId,
		topic = session.topic,
		question = sanitizeQuestion(q, session.currentIndex, #session.questions),
		correctCount = session.correctCount,
		wrongCount = session.wrongCount,
	})
end

function QuizService.getSession(player)
	if not player then
		return nil
	end
	return activeSessions[player.UserId]
end

function QuizService.cancelSession(player, reason)
	if not player then
		return false
	end
	local userId = player.UserId
	local session = activeSessions[userId]
	if not session then
		return false
	end
	activeSessions[userId] = nil

	if reason ~= "silent" then
		sendToClient(player, "session_closed", {
			sessionId = session.sessionId,
			reason = reason or "cancelled",
		})
	end

	if typeof(session.onCancel) == "function" then
		task.spawn(session.onCancel, player, reason or "cancelled")
	end

	return true
end

-- Memulai sesi kuis baru untuk seorang pemain
function QuizService.startSession(player, config)
	if not player or not player.Parent then
		return nil, "invalid_player"
	end
	config = config or {}

	local levelInfo = nil
	if typeof(config.levelId) == "number" then
		levelInfo = LevelConfig.getLevel(config.levelId)
	end

	local topic = config.topic or (levelInfo and levelInfo.topic) or "sejarah"
	local pool = QuestionBank.getByTopic(topic)
	if #pool == 0 then
		return nil, "empty_topic_pool"
	end

	local desiredCount = config.questionCount or 3
	if typeof(desiredCount) ~= "number" or desiredCount < 1 then
		desiredCount = 1
	end
	desiredCount = math.floor(desiredCount)

	local difficultyMix = config.difficultyMix or (levelInfo and levelInfo.difficultyMix) or Constants.DEFAULT_DIFFICULTY_MIX
	local questions = selectQuestions(pool, desiredCount, difficultyMix, config.excludeIds)
	if #questions == 0 then
		return nil, "no_questions_selected"
	end

	-- Batalkan sesi lama secara diam-diam jika masih ada
	if activeSessions[player.UserId] then
		QuizService.cancelSession(player, "replaced")
	end

	local session = {
		sessionId = HttpService:GenerateGUID(false),
		userId = player.UserId,
		levelId = levelInfo and levelInfo.id or config.levelId,
		topic = topic,
		title = config.title or (levelInfo and (levelInfo.name .. " — Kuis")) or "Kuis Edukasi",
		contextId = config.contextId,
		questions = questions,
		currentIndex = 1,
		answeredCurrent = false,
		hintShown = false,
		correctCount = 0,
		wrongCount = 0,
		results = {},
		startedAt = os.clock(),
		unlockOnPass = (config.unlockOnPass == true),
		onComplete = config.onComplete,
		onCancel = config.onCancel,
	}

	activeSessions[player.UserId] = session
	sendCurrentQuestion(player, session)

	return session, "ok"
end

function QuizService.submitAnswer(player, sessionId, questionId, rawAnswer)
	if not player then
		return false, "invalid_player"
	end
	local userId = player.UserId
	local now = os.clock()

	-- Anti-spam submit
	if lastSubmitAt[userId] and (now - lastSubmitAt[userId]) < SUBMIT_COOLDOWN then
		sendToClient(player, "error", { reason = "rate_limited", message = "Tunggu sebentar sebelum menjawab lagi." })
		return false, "rate_limited"
	end
	lastSubmitAt[userId] = now

	local session = activeSessions[userId]
	if not session then
		return false, "no_active_session"
	end

	if typeof(sessionId) ~= "string" or sessionId ~= session.sessionId then
		return false, "invalid_session_id"
	end

	if session.answeredCurrent then
		return false, "already_answered"
	end

	local currentQuestion = session.questions[session.currentIndex]
	if not currentQuestion then
		return false, "invalid_question_index"
	end

	if typeof(questionId) ~= "string" or questionId ~= currentQuestion.id then
		return false, "question_mismatch"
	end

	local isCorrect, status = QuizService.validateAnswer(currentQuestion, rawAnswer)
	if status ~= "ok" then
		sendToClient(player, "error", { reason = status, message = "Jawaban tidak valid." })
		return false, status
	end

	session.answeredCurrent = true
	if isCorrect then
		session.correctCount += 1
	else
		session.wrongCount += 1
	end

	table.insert(session.results, {
		questionId = currentQuestion.id,
		isCorrect = isCorrect,
		difficulty = currentQuestion.difficulty,
	})

	local gachaGranted = false
	if isCorrect then
		local ServerStorage = game:GetService("ServerStorage")
		local bridge = ServerStorage:FindFirstChild("EduGachaBridge")
		if bridge and bridge:IsA("BindableFunction") then
			local grantKey = session.sessionId .. ":" .. currentQuestion.id
			local ok, granted = pcall(function()
				return bridge:Invoke(player, grantKey)
			end)
			if ok and granted == true then
				gachaGranted = true
			end
		end
	end

	local isLast = (session.currentIndex >= #session.questions)

	sendToClient(player, "feedback", {
		sessionId = session.sessionId,
		questionId = currentQuestion.id,
		isCorrect = isCorrect,
		gachaGranted = gachaGranted,
		explanation = currentQuestion.explanation or "",
		hint = (not isCorrect and currentQuestion.hint) or nil,
		correctCount = session.correctCount,
		wrongCount = session.wrongCount,
		questionIndex = session.currentIndex,
		totalQuestions = #session.questions,
		isLastQuestion = isLast,
	})

	return true, isCorrect and "correct" or "wrong"
end

function QuizService.advanceSession(player, sessionId)
	if not player then
		return false, "invalid_player"
	end
	local session = activeSessions[player.UserId]
	if not session then
		return false, "no_active_session"
	end
	if typeof(sessionId) ~= "string" or sessionId ~= session.sessionId then
		return false, "invalid_session_id"
	end
	if not session.answeredCurrent then
		return false, "must_answer_first"
	end

	if session.currentIndex < #session.questions then
		session.currentIndex += 1
		sendCurrentQuestion(player, session)
		return true, "next_question"
	end

	-- Sesi selesai
	local summary = {
		sessionId = session.sessionId,
		levelId = session.levelId,
		topic = session.topic,
		contextId = session.contextId,
		unlockOnPass = (session.unlockOnPass == true),
		totalQuestions = #session.questions,
		correctCount = session.correctCount,
		wrongCount = session.wrongCount,
		accuracy = math.floor((session.correctCount / math.max(1, #session.questions)) * 100 + 0.5),
		durationSeconds = math.floor((os.clock() - session.startedAt) + 0.5),
		results = session.results,
	}

	activeSessions[player.UserId] = nil
	sendToClient(player, "session_complete", summary)

	for _, listener in ipairs(completeListeners) do
		task.spawn(listener, player, summary)
	end

	if typeof(session.onComplete) == "function" then
		task.spawn(session.onComplete, player, summary)
	end

	return true, "completed", summary
end

function QuizService.requestHint(player, sessionId, questionId)
	if not player then
		return false, "invalid_player"
	end
	local session = activeSessions[player.UserId]
	if not session or session.sessionId ~= sessionId then
		return false, "no_active_session"
	end
	local q = session.questions[session.currentIndex]
	if not q or q.id ~= questionId then
		return false, "question_mismatch"
	end
	if typeof(q.hint) ~= "string" or q.hint == "" then
		return false, "no_hint"
	end

	session.hintShown = true
	sendToClient(player, "hint", {
		sessionId = session.sessionId,
		questionId = q.id,
		hint = q.hint,
	})
	return true, "ok"
end

function QuizService.init()
	if initialized then
		return
	end
	initialized = true

	actionEvent.OnServerEvent:Connect(function(player, action, payload)
		if typeof(action) ~= "string" or typeof(payload) ~= "table" then
			return
		end

		local userId = player.UserId
		local now = os.clock()
		-- General anti-spam throttle untuk semua aksi kuis non-submit
		if action ~= "submit" and lastActionAt[userId] and (now - lastActionAt[userId]) < 0.2 then
			return
		end
		lastActionAt[userId] = now

		if action == "submit" then
			QuizService.submitAnswer(player, payload.sessionId, payload.questionId, payload.answer)
		elseif action == "next" then
			QuizService.advanceSession(player, payload.sessionId)
		elseif action == "hint" then
			QuizService.requestHint(player, payload.sessionId, payload.questionId)
		elseif action == "close" then
			local session = activeSessions[userId]
			if session and payload.sessionId == session.sessionId then
				QuizService.cancelSession(player, "player_closed")
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		activeSessions[player.UserId] = nil
		lastActionAt[player.UserId] = nil
		lastSubmitAt[player.UserId] = nil
	end)
end

return QuizService
