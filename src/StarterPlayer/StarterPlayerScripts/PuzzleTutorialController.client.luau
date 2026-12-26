-- StarterPlayer.StarterPlayerScripts.PuzzleTutorialController
-- Sistem tutorial in-game reusable untuk seluruh mekanisme kuis & puzzle Level 5–10.
-- Bahasa Indonesia sederhana, tanpa istilah teknis. Dapat ditutup & dibuka kembali lewat tombol "?".
-- Mendukung kontrol PC (Tekan E) dan Mobile (Ketuk tombol). Zero RemoteEvent baru.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local interactHint = isMobile and "Ketuk tombol interaksi di layar" or "Tekan tombol E pada keyboard"

-- Data tutorial resmi berdasarkan mekanisme aktual Level 5–10 (TANPA kunci jawaban)
local GUIDES = {
	pz_l6_seq = {
		title = "URUTAN TOMBOL",
		body = "Aktifkan 3 tombol secara BERURUTAN untuk membuka Gerbang Labirin.\n\nUrutan benar: A → B → C\nProgres akan tampil di atas layar (1/3, 2/3, 3/3).\nJika salah, urutan kembali ke awal.",
		goal = "Tujuan: Membuka Gerbang Labirin",
		control = interactHint,
		radius = 32,
		color = Color3.fromRGB(45, 212, 191),
	},
	pz_l9_seq = {
		title = "URUTAN TOMBOL",
		body = "Aktifkan 3 tombol secara BERURUTAN untuk membuka Gerbang Logika 1.\n\nUrutan benar: 1 → 2 → 3\nProgres tampil di atas layar (1/3, 2/3, 3/3).\nJika salah, ulangi dari awal.",
		goal = "Tujuan: Membuka Gerbang Logika 1",
		control = interactHint,
		radius = 32,
		color = Color3.fromRGB(129, 140, 248),
	},
	pz_l7_toggle = {
		title = "SAKLAR FISIKA",
		body = "Nyalakan kedua saklar (S1 dan S2) hingga keduanya aktif (2/2).\nBoleh diaktifkan dengan urutan bebas.\nMenekan saklar yang sudah aktif akan mematikannya.",
		goal = "Tujuan: Membuka Gerbang Fisika",
		control = interactHint,
		radius = 32,
		color = Color3.fromRGB(56, 189, 248),
	},
	junc_l6_1 = {
		title = "PILIH JALUR",
		body = "Pilih jalur Kiri (L) atau Kanan (R) dengan menginjak petak arah.\nSalah satu jalur akan membuka gerbang. Jika salah, kamu kembali ke titik aman tanpa terjebak.",
		goal = "Tujuan: Menemukan jalur yang benar",
		control = "Berjalan & injak petak arah",
		radius = 28,
		color = Color3.fromRGB(45, 212, 191),
	},
	junc_l8_1 = {
		title = "PILIH JALUR",
		body = "Injak petak jalur (L) untuk menguji pilihan arah dan membuka gerbang menuju bagian akhir panggung sirkus.",
		goal = "Tujuan: Membuka Gerbang Sirkus",
		control = "Berjalan & injak petak jalur",
		radius = 26,
		color = Color3.fromRGB(250, 204, 21),
	},
	grp_l7_phys1 = {
		title = "PILIH PLATFORM",
		body = "Pertanyaan: \"Apa yang membuat benda jatuh ke tanah?\"\n\n1. Gaya magnet   2. Gaya gravitasi\n3. Gaya gesek    4. Energi cahaya\n\nInjak platform jawaban yang benar.",
		goal = "Tujuan: Membuka Gerbang Fisika",
		control = "Berjalan & injak platform pilihanmu",
		radius = 32,
		color = Color3.fromRGB(56, 189, 248),
	},
	grp_l8_riddle = {
		title = "PILIH PLATFORM",
		body = "Teka-teki: \"Apa yang memiliki jarum tetapi tidak bisa menjahit?\"\n\n1. Gunting     2. Jam dinding\n3. Penggaris   4. Kancing\n\nInjak platform jawaban yang benar.",
		goal = "Tujuan: Membuka Gerbang Sirkus",
		control = "Berjalan & injak platform pilihanmu",
		radius = 32,
		color = Color3.fromRGB(250, 204, 21),
	},
	npc_l5_guide = {
		title = "TANTANGAN NPC",
		body = "Dekati Pemandu Sejarah, lalu mulai kuis untuk menguji pengetahuan sejarah Indonesia dan dunia.\nJawaban benar berkesempatan mendapat Power-Up Gacha!",
		goal = "Tujuan: Mendapat XP, Coin & Gacha",
		control = interactHint,
		radius = 24,
		color = Color3.fromRGB(245, 185, 75),
	},
	npc_l8_clown = {
		title = "TANTANGAN NPC",
		body = "Dekati Badut Teka-Teki, lalu mulai kuis untuk menjawab teka-teki seru dan pengetahuan umum.",
		goal = "Tujuan: Mendapat XP, Coin & Gacha",
		control = interactHint,
		radius = 24,
		color = Color3.fromRGB(250, 204, 21),
	},
	gate_generic = {
		title = "GERBANG KUIS",
		body = "Mulai kuis di depan gerbang ini. Jawab pertanyaan dengan benar untuk membuka gerbang menuju area berikutnya.",
		goal = "Tujuan: Membuka gerbang",
		control = interactHint,
		radius = 22,
		color = Color3.fromRGB(96, 165, 250),
	},
	gate_l9_2 = {
		title = "GERBANG LOGIKA 2",
		body = "Gerbang ini terbuka setelah Gerbang Logika 1 selesai.\nSetelah itu, mulai kuis di depan gerbang ini untuk melanjutkan ke Level 10.",
		goal = "Tujuan: Membuka akses akhir Level 9",
		control = interactHint,
		radius = 26,
		color = Color3.fromRGB(129, 140, 248),
	},
	final_exam_l10 = {
		title = "UJIAN AKHIR (LEVEL 1–9)",
		body = "Ujian berisi 10 soal gabungan dari Level 1–9.\nSyarat lulus: minimal 7 benar (70%).\nJika belum lulus, kamu boleh mengulang sampai lulus.",
		goal = "Tujuan: Membuka Gerbang Kemenangan",
		control = interactHint,
		radius = 30,
		color = Color3.fromRGB(250, 204, 21),
	},
}

-- ===== Build Reusable UI (Compact, non-blocking, bottom-right safe) =====
local gui = Instance.new("ScreenGui")
gui.Name = "PuzzleTutorialGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 12
gui.Parent = playerGui

-- Help button "?" untuk membuka kembali tutorial kapan saja
local helpBtn = Instance.new("TextButton")
helpBtn.Name = "HelpButton"
helpBtn.AnchorPoint = Vector2.new(1, 0)
helpBtn.Position = UDim2.new(1, -14, 0, 14)
helpBtn.Size = UDim2.fromOffset(40, 40)
helpBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 54)
helpBtn.BackgroundTransparency = 0.08
helpBtn.BorderSizePixel = 0
helpBtn.Font = Enum.Font.GothamBold
helpBtn.TextSize = 20
helpBtn.TextColor3 = Color3.fromRGB(250, 204, 21)
helpBtn.Text = "?"
helpBtn.Visible = false
helpBtn.Parent = gui
do
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = helpBtn
	local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(250, 204, 21); s.Thickness = 2; s.Parent = helpBtn
end

-- Kartu Tutorial
local card = Instance.new("Frame")
card.Name = "TutorialCard"
card.AnchorPoint = Vector2.new(1, 0)
card.Position = UDim2.new(1, -14, 0, 62)
card.Size = UDim2.new(0, 290, 0, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = Color3.fromRGB(20, 27, 44)
card.BackgroundTransparency = 0.06
card.BorderSizePixel = 0
card.Visible = false
card.Parent = gui
do
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 14); c.Parent = card
	local sc = Instance.new("UISizeConstraint"); sc.MinSize = Vector2.new(230, 0); sc.MaxSize = Vector2.new(310, 320); sc.Parent = card
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 10); p.PaddingBottom = UDim.new(0, 12)
	p.PaddingLeft = UDim.new(0, 12); p.PaddingRight = UDim.new(0, 12)
	p.Parent = card
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Vertical
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 6)
	l.Parent = card
end

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(96, 165, 250)
cardStroke.Thickness = 2
cardStroke.Parent = card

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 24)
header.BackgroundTransparency = 1
header.LayoutOrder = 1
header.Parent = card

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -30, 1, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 14
titleLbl.TextColor3 = Color3.fromRGB(250, 204, 21)
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
titleLbl.Text = ""
titleLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0.5)
closeBtn.Position = UDim2.new(1, 0, 0.5, 0)
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
closeBtn.Text = "×"
closeBtn.Parent = header
do
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = closeBtn
end

local bodyLbl = Instance.new("TextLabel")
bodyLbl.Size = UDim2.new(1, 0, 0, 0)
bodyLbl.AutomaticSize = Enum.AutomaticSize.Y
bodyLbl.BackgroundTransparency = 1
bodyLbl.Font = Enum.Font.GothamMedium
bodyLbl.TextSize = 12
bodyLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
bodyLbl.TextWrapped = true
bodyLbl.LayoutOrder = 2
bodyLbl.Text = ""
bodyLbl.Parent = card

local goalLbl = Instance.new("TextLabel")
goalLbl.Size = UDim2.new(1, 0, 0, 0)
goalLbl.AutomaticSize = Enum.AutomaticSize.Y
goalLbl.BackgroundTransparency = 1
goalLbl.Font = Enum.Font.GothamSemibold
goalLbl.TextSize = 11
goalLbl.TextColor3 = Color3.fromRGB(134, 239, 172)
goalLbl.TextXAlignment = Enum.TextXAlignment.Left
goalLbl.TextWrapped = true
goalLbl.LayoutOrder = 3
goalLbl.Text = ""
goalLbl.Parent = card

local ctrlLbl = Instance.new("TextLabel")
ctrlLbl.Size = UDim2.new(1, 0, 0, 0)
ctrlLbl.AutomaticSize = Enum.AutomaticSize.Y
ctrlLbl.BackgroundTransparency = 1
ctrlLbl.Font = Enum.Font.GothamMedium
ctrlLbl.TextSize = 11
ctrlLbl.TextColor3 = Color3.fromRGB(125, 211, 252)
ctrlLbl.TextXAlignment = Enum.TextXAlignment.Left
ctrlLbl.TextWrapped = true
ctrlLbl.LayoutOrder = 4
ctrlLbl.Text = ""
ctrlLbl.Parent = card

-- ===== State =====
local dismissed = {} -- [guideKey] = true (tidak muncul berulang kali otomatis)
local currentKey = nil
local lastGuideKey = nil

local function renderGuide(key)
	local g = GUIDES[key]
	if not g then return end
	currentKey = key
	lastGuideKey = key
	titleLbl.Text = g.title
	titleLbl.TextColor3 = g.color
	cardStroke.Color = g.color
	bodyLbl.Text = g.body
	goalLbl.Text = g.goal
	ctrlLbl.Text = "Kontrol: " .. g.control
	card.Visible = true
	helpBtn.Visible = true
end

closeBtn.MouseButton1Click:Connect(function()
	if currentKey then
		dismissed[currentKey] = true
	end
	card.Visible = false
end)

helpBtn.MouseButton1Click:Connect(function()
	if card.Visible then
		card.Visible = false
	elseif lastGuideKey then
		renderGuide(lastGuideKey)
	end
end)

-- Kumpulkan target dari CollectionService (cached & ringan)
local function getInstPos(inst)
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then return inst:GetPivot().Position end
	return nil
end

local function resolveGuideKey(inst)
	local pid = inst:GetAttribute("PuzzleId")
	if pid and GUIDES[pid] then return pid end
	local jid = inst:GetAttribute("JunctionId")
	if jid and GUIDES[jid] then return jid end
	local gid = inst:GetAttribute("GroupId")
	if gid and GUIDES[gid] then return gid end
	local nid = inst:GetAttribute("NpcId")
	if nid and GUIDES[nid] then return nid end
	local eid = inst:GetAttribute("ExamId")
	if eid and GUIDES[eid] then return eid end
	local gateId = inst:GetAttribute("GateId")
	if gateId == "gate_l9_2" then return "gate_l9_2" end
	if CollectionService:HasTag(inst, "QuizGate") and gateId ~= "gate_l10_victory" then
		return "gate_generic"
	end
	return nil
end

local WATCH_TAGS = {
	"InteractivePuzzle",
	"DirectionQuiz",
	"AnswerPlatform",
	"NPCQuiz",
	"QuizGate",
	"FinalExamStation",
}

local function findNearestGuide(hrpPos)
	local bestKey = nil
	local bestDist = math.huge
	for _, tag in ipairs(WATCH_TAGS) do
		for _, inst in ipairs(CollectionService:GetTagged(tag)) do
			local key = resolveGuideKey(inst)
			if key then
				local pos = getInstPos(inst)
				if pos then
					local d = (hrpPos - pos).Magnitude
					local maxR = (GUIDES[key] and GUIDES[key].radius) or 28
					if d <= maxR and d < bestDist then
						bestDist = d
						bestKey = key
					end
				end
			end
		end
	end
	return bestKey
end

-- Cek jarak ringan tiap 0.35 detik (tanpa RenderStepped/Heartbeat)
task.spawn(function()
	while true do
		task.wait(0.35)
		local eduQuiz = playerGui:FindFirstChild("EduQuizGui")
		local quizOpen = eduQuiz and eduQuiz.Enabled

		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp or quizOpen then
			if card.Visible then card.Visible = false end
			continue
		end

		local nearKey = findNearestGuide(hrp.Position)
		if nearKey then
			lastGuideKey = nearKey
			helpBtn.Visible = true
			if not dismissed[nearKey] and currentKey ~= nearKey then
				renderGuide(nearKey)
			end
		else
			if currentKey and card.Visible then
				card.Visible = false
			end
			currentKey = nil
		end
	end
end)
