-- Sistem Kuis Checkpoint + Gacha Power-Up
-- Saat pemain menginjak pad checkpoint yang punya atribut QuizTopic,
-- kuis muncul di layar pemain. Jawaban benar -> roll gacha power-up yang langsung aktif.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:FindFirstChild("QuizRemotes")
local showQuizEvent = remotes and remotes:FindFirstChild("ShowQuiz")
local submitAnswerEvent = remotes and remotes:FindFirstChild("SubmitAnswer")
local quizFeedbackEvent = remotes and remotes:FindFirstChild("QuizFeedback")
local gachaResultEvent = remotes and remotes:FindFirstChild("GachaResult")

if not (showQuizEvent and submitAnswerEvent and quizFeedbackEvent and gachaResultEvent) then
	warn("QuizGachaSystem: QuizRemotes tidak lengkap di ReplicatedStorage")
	return
end

-- Bank soal per topik. Topik diambil dari atribut QuizTopic pada pad checkpoint.
local QUESTION_BANK = {
	umum = {
		{question = "Apa ibu kota Indonesia?", options = {"Bandung", "Jakarta", "Surabaya", "Medan"}, correct = 2},
		{question = "Gunung tertinggi di Indonesia adalah...", options = {"Gunung Bromo", "Gunung Rinjani", "Puncak Jaya", "Gunung Semeru"}, correct = 3},
		{question = "Indonesia merdeka pada tanggal...", options = {"1 Juni", "17 Agustus", "20 Mei", "10 November"}, correct = 2},
		{question = "Planet terdekat dari Matahari adalah...", options = {"Venus", "Bumi", "Merkurius", "Mars"}, correct = 3},
		{question = "Lambang negara Indonesia adalah...", options = {"Garuda Pancasila", "Komodo", "Cendrawasih", "Harimau"}, correct = 1},
	},
	hewan = {
		{question = "Hewan yang dijuluki 'raja hutan' adalah...", options = {"Singa", "Harimau", "Beruang", "Serigala"}, correct = 2},
		{question = "Mamalia terbesar di dunia adalah...", options = {"Gajah Afrika", "Paus biru", "Jerapah", "Hiu putih"}, correct = 2},
		{question = "Hewan berkantung yang melompat dan berasal dari Australia adalah...", options = {"Kangguru", "Koala", "Kelinci", "Trenggiling"}, correct = 1},
		{question = "Burung yang tidak bisa terbang dan hidup di daerah dingin adalah...", options = {"Elang", "Beo", "Penguin", "Burung Unta"}, correct = 3},
		{question = "Serangga penghasil madu adalah...", options = {"Kupu-kupu", "Semut", "Laba-laba", "Lebah"}, correct = 4},
	},
}

-- Daftar power-up gacha beserta bobot kemunculannya
local POWERUPS = {
	{key = "speed", name = "Speed Boost", desc = "Kecepatan lari naik 1.6x selama 10 detik!", rarity = "Biasa", weight = 45, color = {0, 200, 80}},
	{key = "jump", name = "Super Jump", desc = "Lompatan 1.4x lebih tinggi selama 10 detik!", rarity = "Biasa", weight = 45, color = {255, 200, 0}},
	{key = "slowfall", name = "Slow Fall", desc = "Jatuh lebih lambat selama 10 detik!", rarity = "Langka", weight = 10, color = {0, 150, 255}},
}

local activeQuiz = {}    -- player -> {pad, topic, correct}
local passedPads = {}    -- player -> {[pad] = true}
local effectTokens = {}  -- player -> {[effectKey] = token}

local function sendQuestion(player, pad, topic)
	local bank = QUESTION_BANK[topic]
	if not bank or #bank == 0 then return end
	local q = bank[math.random(#bank)]
	activeQuiz[player] = {pad = pad, topic = topic, correct = q.correct}
	-- kirim soal + pilihan ke client (jawaban benar TIDAK dikirim, validasi di server)
	showQuizEvent:FireClient(player, {question = q.question, options = q.options})
end

local function rollGacha()
	local total = 0
	for _, pu in ipairs(POWERUPS) do total += pu.weight end
	local r = math.random() * total
	for _, pu in ipairs(POWERUPS) do
		r -= pu.weight
		if r <= 0 then return pu end
	end
	return POWERUPS[1]
end

local function applyPowerUp(player, pu)
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	effectTokens[player] = effectTokens[player] or {}
	local token = {}
	effectTokens[player][pu.key] = token

	if pu.key == "speed" then
		local original = humanoid.WalkSpeed
		humanoid.WalkSpeed = original * 1.6
		task.delay(10, function()
			if effectTokens[player] and effectTokens[player][pu.key] == token and humanoid.Parent then
				humanoid.WalkSpeed = original
			end
		end)
	elseif pu.key == "jump" then
		if humanoid.UseJumpPower then
			local original = humanoid.JumpPower
			humanoid.JumpPower = original * 1.4
			task.delay(10, function()
				if effectTokens[player] and effectTokens[player][pu.key] == token and humanoid.Parent then
					humanoid.JumpPower = original
				end
			end)
		else
			local original = humanoid.JumpHeight
			humanoid.JumpHeight = original * 1.4
			task.delay(10, function()
				if effectTokens[player] and effectTokens[player][pu.key] == token and humanoid.Parent then
					humanoid.JumpHeight = original
				end
			end)
		end
	elseif pu.key == "slowfall" then
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp then
			local attachment = Instance.new("Attachment")
			attachment.Name = "SlowFallAttachment"
			attachment.Parent = hrp
			local force = Instance.new("VectorForce")
			force.Name = "SlowFallForce"
			force.Attachment0 = attachment
			force.RelativeTo = Enum.ActuatorRelativeTo.World
			-- dorong ke atas sebagian gravitasi supaya jatuh lebih lambat
			force.Force = Vector3.new(0, workspace.Gravity * hrp.AssemblyMass * 0.6, 0)
			force.Parent = hrp
			task.delay(10, function()
				if effectTokens[player] and effectTokens[player][pu.key] == token then
					if force.Parent then force:Destroy() end
					if attachment.Parent then attachment:Destroy() end
				end
			end)
		end
	end
end

-- kirim hasil gacha ke client (untuk animasi reveal)
local function announceGacha(player, pu)
	gachaResultEvent:FireClient(player, {
		name = pu.name,
		desc = pu.desc,
		rarity = pu.rarity,
		color = pu.color,
	})
end

-- validasi jawaban dari client (server yang menentukan benar/salah)
submitAnswerEvent.OnServerEvent:Connect(function(player, answerIndex)
	local quiz = activeQuiz[player]
	if not quiz then return end
	if typeof(answerIndex) ~= "number" then return end
	answerIndex = math.floor(answerIndex)

	if answerIndex == quiz.correct then
		-- jawaban benar: tandai lulus, roll gacha, terapkan power-up
		local pad = quiz.pad
		activeQuiz[player] = nil
		passedPads[player][pad] = true
		local pu = rollGacha()
		applyPowerUp(player, pu)
		announceGacha(player, pu)
	else
		-- jawaban salah: kasih soal baru setelah jeda singkat
		quizFeedbackEvent:FireClient(player, false)
		local pad, topic = quiz.pad, quiz.topic
		activeQuiz[player] = nil
		task.delay(2, function()
			if player.Parent and passedPads[player] and not passedPads[player][pad] then
				sendQuestion(player, pad, topic)
			end
		end)
	end
end)

local function onPadTouched(pad, otherPart)
	local character = otherPart.Parent
	if not character then return end
	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	local topic = pad:GetAttribute("QuizTopic")
	if not topic or not QUESTION_BANK[topic] then return end
	if not passedPads[player] then passedPads[player] = {} end
	if passedPads[player][pad] then return end
	if activeQuiz[player] then return end -- masih ada kuis yang belum selesai

	sendQuestion(player, pad, topic)
end

local function setupPad(pad)
	if pad:IsA("BasePart") and pad:GetAttribute("QuizTopic") and not pad:GetAttribute("QuizGachaConnected") then
		pad:SetAttribute("QuizGachaConnected", true)
		pad.Touched:Connect(function(otherPart)
			onPadTouched(pad, otherPart)
		end)
	end
end

local checkpointsFolder = workspace:FindFirstChild("Checkpoints")
if checkpointsFolder then
	for _, child in ipairs(checkpointsFolder:GetChildren()) do
		setupPad(child)
	end
	-- pad checkpoint baru yang ditambahkan nanti
	checkpointsFolder.ChildAdded:Connect(setupPad)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		effectTokens[player] = nil
	end)
end)

for _, player in ipairs(Players:GetPlayers()) do
	player.CharacterAdded:Connect(function()
		effectTokens[player] = nil
	end)
end

Players.PlayerRemoving:Connect(function(player)
	activeQuiz[player] = nil
	passedPads[player] = nil
	effectTokens[player] = nil
end)
-- ===== Integrasi Server-Authoritative dengan EduSystem.QuizService =====
-- Menggunakan ServerStorage.EduGachaBridge (server-only, tanpa RemoteEvent baru).
local ServerStorage = game:GetService("ServerStorage")
local grantedGachaKeys = {} -- [userId] = { [grantKey] = true }

local gachaBridge = ServerStorage:FindFirstChild("EduGachaBridge")
if not gachaBridge then
	gachaBridge = Instance.new("BindableFunction")
	gachaBridge.Name = "EduGachaBridge"
	gachaBridge.Parent = ServerStorage
end

gachaBridge.OnInvoke = function(player, grantKey)
	if not player or not player:IsA("Player") or not player.Parent then
		return false, "invalid_player"
	end
	if typeof(grantKey) ~= "string" or grantKey == "" then
		return false, "invalid_grant_key"
	end
	local uid = player.UserId
	grantedGachaKeys[uid] = grantedGachaKeys[uid] or {}
	if grantedGachaKeys[uid][grantKey] then
		return false, "duplicate_grant"
	end
	grantedGachaKeys[uid][grantKey] = true

	local pu = rollGacha()
	applyPowerUp(player, pu)
	announceGacha(player, pu)
	return true, {
		key = pu.key,
		name = pu.name,
		desc = pu.desc,
		rarity = pu.rarity,
		color = pu.color,
	}
end

Players.PlayerRemoving:Connect(function(player)
	grantedGachaKeys[player.UserId] = nil
end)
