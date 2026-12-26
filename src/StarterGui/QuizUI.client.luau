-- StarterGui.QuizUI
-- Antarmuka kuis modern, bersih, dan responsif (PC 2-kolom & Mobile 1-kolom) untuk QuizService.
-- Auto-next setelah feedback (1.25 dtk) dan auto-complete langsung ke SummaryFrame.
-- Tidak mengandung teks placeholder/dummy. Berjalan aman berdampingan dengan QuizGachaClient.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local eduRemotes = ReplicatedStorage:WaitForChild("EduSystem"):WaitForChild("Remotes")
local sessionEvent = eduRemotes:WaitForChild("QuizSessionEvent")
local actionEvent = eduRemotes:WaitForChild("QuizActionEvent")

local AUTO_NEXT_DELAY = 1.25
local NARROW_BREAKPOINT = 620
local LETTERS = { "A", "B", "C", "D" }

-- ===== Helper Pembuat UI =====
local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0
	s.Parent = inst
	return s
end

local function addPadding(inst, top, bottom, left, right)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top)
	p.PaddingBottom = UDim.new(0, bottom or top)
	p.PaddingLeft = UDim.new(0, left or top)
	p.PaddingRight = UDim.new(0, right or left or top)
	p.Parent = inst
	return p
end

-- ===== ScreenGui =====
local gui = Instance.new("ScreenGui")
gui.Name = "EduQuizGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 10
gui.Enabled = false
gui.Parent = playerGui

-- Dim backdrop ringan (hanya aktif saat kuis muncul)
local backdrop = Instance.new("Frame")
backdrop.Name = "Backdrop"
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
backdrop.BackgroundTransparency = 0.45
backdrop.BorderSizePixel = 0
backdrop.Active = true
backdrop.Parent = gui

-- Card utama responsif (AutomaticSize Y agar tidak pernah memotong Option D / Feedback / Footer)
local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.new(0.92, 0, 0, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = Color3.fromRGB(22, 27, 42)
card.BorderSizePixel = 0
card.ClipsDescendants = true
card.Parent = backdrop
addCorner(card, 18)
addStroke(card, Color3.fromRGB(96, 165, 250), 2, 0.35)
addPadding(card, 16, 16, 18, 18)

local cardSizeConstraint = Instance.new("UISizeConstraint")
cardSizeConstraint.MinSize = Vector2.new(280, 0)
cardSizeConstraint.MaxSize = Vector2.new(660, 660)
cardSizeConstraint.Parent = card

local cardScale = Instance.new("UIScale")
cardScale.Scale = 1
cardScale.Parent = card

local cardLayout = Instance.new("UIListLayout")
cardLayout.FillDirection = Enum.FillDirection.Vertical
cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
cardLayout.Padding = UDim.new(0, 10)
cardLayout.Parent = card

-- ===== Header =====
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundTransparency = 1
header.LayoutOrder = 1
header.Parent = card

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -46, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextColor3 = Color3.fromRGB(241, 245, 249)
titleLabel.TextSize = 19
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Text = ""
titleLabel.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.AnchorPoint = Vector2.new(1, 0.5)
closeBtn.Position = UDim2.new(1, 0, 0.5, 0)
closeBtn.Size = UDim2.fromOffset(34, 34)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
closeBtn.TextSize = 22
closeBtn.AutoButtonColor = true
closeBtn.Parent = header
addCorner(closeBtn, 10)

-- ===== Indikator Progres =====
local progressRow = Instance.new("Frame")
progressRow.Name = "ProgressRow"
progressRow.Size = UDim2.new(1, 0, 0, 20)
progressRow.BackgroundTransparency = 1
progressRow.LayoutOrder = 2
progressRow.Parent = card

local progressText = Instance.new("TextLabel")
progressText.Name = "ProgressText"
progressText.Size = UDim2.new(0.55, 0, 1, 0)
progressText.BackgroundTransparency = 1
progressText.Font = Enum.Font.GothamMedium
progressText.TextSize = 13
progressText.TextColor3 = Color3.fromRGB(148, 163, 184)
progressText.TextXAlignment = Enum.TextXAlignment.Left
progressText.Text = ""
progressText.Parent = progressRow

local scoreBadge = Instance.new("TextLabel")
scoreBadge.Name = "ScoreBadge"
scoreBadge.Size = UDim2.new(0.45, 0, 1, 0)
scoreBadge.Position = UDim2.fromScale(0.55, 0)
scoreBadge.BackgroundTransparency = 1
scoreBadge.Font = Enum.Font.GothamBold
scoreBadge.TextSize = 13
scoreBadge.TextColor3 = Color3.fromRGB(134, 239, 172)
scoreBadge.TextXAlignment = Enum.TextXAlignment.Right
scoreBadge.Text = ""
scoreBadge.Parent = progressRow

local barBg = Instance.new("Frame")
barBg.Name = "ProgressBarBg"
barBg.Size = UDim2.new(1, 0, 0, 7)
barBg.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
barBg.BorderSizePixel = 0
barBg.LayoutOrder = 3
barBg.Parent = card
addCorner(barBg, 4)

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
addCorner(barFill, 4)

-- ===== Kotak Pertanyaan (AutomaticSize Y + wrap penuh) =====
local questionBox = Instance.new("Frame")
questionBox.Name = "QuestionBox"
questionBox.Size = UDim2.new(1, 0, 0, 0)
questionBox.AutomaticSize = Enum.AutomaticSize.Y
questionBox.BackgroundColor3 = Color3.fromRGB(30, 38, 58)
questionBox.BorderSizePixel = 0
questionBox.LayoutOrder = 4
questionBox.Parent = card
addCorner(questionBox, 12)
addPadding(questionBox, 12, 12, 14, 14)

local qBoxConstraint = Instance.new("UISizeConstraint")
qBoxConstraint.MinSize = Vector2.new(0, 62)
qBoxConstraint.Parent = questionBox

local questionLabel = Instance.new("TextLabel")
questionLabel.Name = "Prompt"
questionLabel.Size = UDim2.new(1, 0, 0, 0)
questionLabel.AutomaticSize = Enum.AutomaticSize.Y
questionLabel.BackgroundTransparency = 1
questionLabel.Font = Enum.Font.GothamSemibold
questionLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
questionLabel.TextSize = 18
questionLabel.TextWrapped = true
questionLabel.TextXAlignment = Enum.TextXAlignment.Left
questionLabel.TextYAlignment = Enum.TextYAlignment.Center
questionLabel.Text = ""
questionLabel.Parent = questionBox

-- ===== Area Pilihan Jawaban (UIGridLayout: 2 kolom desktop / 1 kolom mobile) =====
local optionsFrame = Instance.new("Frame")
optionsFrame.Name = "OptionsFrame"
optionsFrame.Size = UDim2.new(1, 0, 0, 0)
optionsFrame.AutomaticSize = Enum.AutomaticSize.Y
optionsFrame.BackgroundTransparency = 1
optionsFrame.LayoutOrder = 5
optionsFrame.Parent = card

local optionsGrid = Instance.new("UIGridLayout")
optionsGrid.FillDirection = Enum.FillDirection.Horizontal
optionsGrid.SortOrder = Enum.SortOrder.LayoutOrder
optionsGrid.HorizontalAlignment = Enum.HorizontalAlignment.Left
optionsGrid.VerticalAlignment = Enum.VerticalAlignment.Top
optionsGrid.CellPadding = UDim2.new(0, 10, 0, 8)
optionsGrid.CellSize = UDim2.new(0.5, -5, 0, 54)
optionsGrid.Parent = optionsFrame

local optionButtons = {}
local optionStrokes = {}

for i = 1, 4 do
	local btn = Instance.new("TextButton")
	btn.Name = "Option" .. i
	btn.Size = UDim2.new(1, 0, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(40, 50, 76)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamMedium
	btn.TextColor3 = Color3.fromRGB(241, 245, 249)
	btn.TextSize = 14
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.TextYAlignment = Enum.TextYAlignment.Center
	btn.TextWrapped = true
	btn.AutoButtonColor = true
	btn.LayoutOrder = i
	btn.Text = ""
	btn.Parent = optionsFrame
	addCorner(btn, 10)
	optionStrokes[i] = addStroke(btn, Color3.fromRGB(71, 85, 105), 1, 0.25)
	addPadding(btn, 8, 8, 12, 12)
	optionButtons[i] = btn
end

-- Area input teks (khusus text_input / logic_puzzle tanpa opsi)
local textInputFrame = Instance.new("Frame")
textInputFrame.Name = "TextInputFrame"
textInputFrame.Size = UDim2.new(1, 0, 0, 92)
textInputFrame.BackgroundTransparency = 1
textInputFrame.Visible = false
textInputFrame.LayoutOrder = 5
textInputFrame.Parent = card

local textBox = Instance.new("TextBox")
textBox.Name = "AnswerInput"
textBox.Size = UDim2.new(1, 0, 0, 42)
textBox.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
textBox.BorderSizePixel = 0
textBox.Font = Enum.Font.Gotham
textBox.TextSize = 15
textBox.TextColor3 = Color3.fromRGB(248, 250, 252)
textBox.PlaceholderColor3 = Color3.fromRGB(148, 163, 184)
textBox.PlaceholderText = "Ketik jawabanmu..."
textBox.Text = ""
textBox.ClearTextOnFocus = false
textBox.Parent = textInputFrame
addCorner(textBox, 10)
addStroke(textBox, Color3.fromRGB(96, 165, 250), 1.5, 0.35)
addPadding(textBox, 8, 8, 12, 12)

local submitTextBtn = Instance.new("TextButton")
submitTextBtn.Name = "SubmitTextButton"
submitTextBtn.Size = UDim2.new(1, 0, 0, 40)
submitTextBtn.Position = UDim2.new(0, 0, 0, 50)
submitTextBtn.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
submitTextBtn.BorderSizePixel = 0
submitTextBtn.Font = Enum.Font.GothamBold
submitTextBtn.TextSize = 15
submitTextBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
submitTextBtn.Text = "Kirim Jawaban"
submitTextBtn.Parent = textInputFrame
addCorner(submitTextBtn, 10)

-- ===== Area Hint (AutomaticSize Y) =====
local hintBox = Instance.new("TextLabel")
hintBox.Name = "HintBox"
hintBox.Size = UDim2.new(1, 0, 0, 0)
hintBox.AutomaticSize = Enum.AutomaticSize.Y
hintBox.BackgroundColor3 = Color3.fromRGB(66, 52, 22)
hintBox.BorderSizePixel = 0
hintBox.Font = Enum.Font.GothamMedium
hintBox.TextSize = 13
hintBox.TextColor3 = Color3.fromRGB(254, 240, 138)
hintBox.TextWrapped = true
hintBox.TextXAlignment = Enum.TextXAlignment.Left
hintBox.Text = ""
hintBox.Visible = false
hintBox.LayoutOrder = 6
hintBox.Parent = card
addCorner(hintBox, 10)
addPadding(hintBox, 8, 8, 12, 12)

-- ===== Area Feedback Terpisah (AutomaticSize Y) =====
local feedbackBox = Instance.new("TextLabel")
feedbackBox.Name = "FeedbackBox"
feedbackBox.Size = UDim2.new(1, 0, 0, 0)
feedbackBox.AutomaticSize = Enum.AutomaticSize.Y
feedbackBox.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
feedbackBox.BorderSizePixel = 0
feedbackBox.Font = Enum.Font.GothamMedium
feedbackBox.TextSize = 13
feedbackBox.TextColor3 = Color3.fromRGB(240, 253, 244)
feedbackBox.TextWrapped = true
feedbackBox.TextXAlignment = Enum.TextXAlignment.Left
feedbackBox.Text = ""
feedbackBox.Visible = false
feedbackBox.LayoutOrder = 7
feedbackBox.Parent = card
addCorner(feedbackBox, 10)
addPadding(feedbackBox, 10, 10, 12, 12)

-- ===== Ringkasan Akhir Sesi =====
local summaryFrame = Instance.new("Frame")
summaryFrame.Name = "SummaryFrame"
summaryFrame.Size = UDim2.new(1, 0, 0, 0)
summaryFrame.AutomaticSize = Enum.AutomaticSize.Y
summaryFrame.BackgroundColor3 = Color3.fromRGB(30, 38, 58)
summaryFrame.BorderSizePixel = 0
summaryFrame.Visible = false
summaryFrame.LayoutOrder = 8
summaryFrame.Parent = card
addCorner(summaryFrame, 12)
addPadding(summaryFrame, 18, 18, 16, 16)

local summaryLabel = Instance.new("TextLabel")
summaryLabel.Name = "SummaryText"
summaryLabel.Size = UDim2.new(1, 0, 0, 0)
summaryLabel.AutomaticSize = Enum.AutomaticSize.Y
summaryLabel.BackgroundTransparency = 1
summaryLabel.Font = Enum.Font.GothamSemibold
summaryLabel.TextSize = 17
summaryLabel.TextColor3 = Color3.fromRGB(241, 245, 249)
summaryLabel.TextWrapped = true
summaryLabel.Text = ""
summaryLabel.Parent = summaryFrame

-- ===== Footer =====
local footer = Instance.new("Frame")
footer.Name = "Footer"
footer.Size = UDim2.new(1, 0, 0, 38)
footer.BackgroundTransparency = 1
footer.LayoutOrder = 9
footer.Parent = card

local hintBtn = Instance.new("TextButton")
hintBtn.Name = "HintButton"
hintBtn.Size = UDim2.new(0.42, 0, 1, 0)
hintBtn.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
hintBtn.BorderSizePixel = 0
hintBtn.Font = Enum.Font.GothamBold
hintBtn.TextSize = 13
hintBtn.TextColor3 = Color3.fromRGB(254, 240, 138)
hintBtn.Text = "Petunjuk (Hint)"
hintBtn.Parent = footer
addCorner(hintBtn, 10)

local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.AnchorPoint = Vector2.new(1, 0)
statusLabel.Position = UDim2.fromScale(1, 0)
statusLabel.Size = UDim2.new(0.55, 0, 1, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.GothamMedium
statusLabel.TextSize = 13
statusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
statusLabel.TextXAlignment = Enum.TextXAlignment.Right
statusLabel.Text = ""
statusLabel.Visible = false
statusLabel.Parent = footer

local closeSummaryBtn = Instance.new("TextButton")
closeSummaryBtn.Name = "CloseSummaryButton"
closeSummaryBtn.AnchorPoint = Vector2.new(1, 0)
closeSummaryBtn.Position = UDim2.fromScale(1, 0)
closeSummaryBtn.Size = UDim2.new(1, 0, 1, 0)
closeSummaryBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
closeSummaryBtn.BorderSizePixel = 0
closeSummaryBtn.Font = Enum.Font.GothamBold
closeSummaryBtn.TextSize = 15
closeSummaryBtn.TextColor3 = Color3.fromRGB(15, 23, 42)
closeSummaryBtn.Text = "Tutup"
closeSummaryBtn.Visible = false
closeSummaryBtn.Parent = footer
addCorner(closeSummaryBtn, 10)

local startExamBtn = Instance.new("TextButton")
startExamBtn.Name = "StartExamButton"
startExamBtn.AnchorPoint = Vector2.new(1, 0)
startExamBtn.Position = UDim2.fromScale(1, 0)
startExamBtn.Size = UDim2.new(0.58, 0, 1, 0)
startExamBtn.BackgroundColor3 = Color3.fromRGB(234, 179, 8)
startExamBtn.BorderSizePixel = 0
startExamBtn.Font = Enum.Font.GothamBold
startExamBtn.TextSize = 15
startExamBtn.TextColor3 = Color3.fromRGB(15, 23, 42)
startExamBtn.Text = "Mulai Ujian"
startExamBtn.Visible = false
startExamBtn.Parent = footer
addCorner(startExamBtn, 10)

-- ===== State Sesi =====
local currentSessionId = nil
local currentQuestion = nil
local canSubmit = false
local waitingNext = false
local inSummary = false
local autoAdvanceToken = 0
local selectedOptionIndex = nil
local isCurrentFinalExam = false
local introShownForSession = nil
local pendingFirstQuestion = nil

-- ===== Responsif (Desktop 2-kolom vs Mobile 1-kolom) =====
local function updateResponsiveLayout()
	local cam = workspace.CurrentCamera
	local vw = cam and cam.ViewportSize.X or 1280
	local isNarrow = vw < NARROW_BREAKPOINT

	questionLabel.TextSize = isNarrow and 15 or 18
	titleLabel.TextSize = isNarrow and 16 or 19

	local maxOptLen = 0
	if currentQuestion and typeof(currentQuestion.options) == "table" then
		for _, opt in ipairs(currentQuestion.options) do
			local len = #tostring(opt)
			if len > maxOptLen then maxOptLen = len end
		end
	end

	-- Tinggi tombol menyesuaikan panjang teks agar tidak ada teks terpotong
	local cellHeight
	if isNarrow then
		cellHeight = (maxOptLen > 45) and 60 or 46
		optionsGrid.CellSize = UDim2.new(1, 0, 0, cellHeight)
		optionsGrid.CellPadding = UDim2.new(0, 0, 0, 7)
	else
		cellHeight = (maxOptLen > 52) and 76 or ((maxOptLen > 30) and 62 or 50)
		optionsGrid.CellSize = UDim2.new(0.5, -5, 0, cellHeight)
		optionsGrid.CellPadding = UDim2.new(0, 10, 0, 8)
	end

	local btnTextSize = (maxOptLen > 52) and 13 or 14
	for _, btn in ipairs(optionButtons) do
		btn.TextSize = btnTextSize
	end
end

local function hookCamera()
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
	end
end
hookCamera()

local function cancelAutoAdvance()
	autoAdvanceToken += 1
end

local function setOptionsInteractive(enabled, lockedSelection)
	for i, btn in ipairs(optionButtons) do
		btn.Active = enabled
		btn.AutoButtonColor = enabled
		if enabled then
			btn.BackgroundColor3 = Color3.fromRGB(40, 50, 76)
			optionStrokes[i].Color = Color3.fromRGB(71, 85, 105)
			optionStrokes[i].Transparency = 0.25
		elseif lockedSelection == i then
			btn.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
			optionStrokes[i].Color = Color3.fromRGB(147, 197, 253)
			optionStrokes[i].Transparency = 0
		else
			btn.BackgroundColor3 = Color3.fromRGB(31, 38, 56)
			optionStrokes[i].Color = Color3.fromRGB(51, 65, 85)
			optionStrokes[i].Transparency = 0.5
		end
	end
	submitTextBtn.Active = enabled
	submitTextBtn.AutoButtonColor = enabled
	textBox.TextEditable = enabled
end

local function setGuiVisible(visible)
	if visible then
		gui.Enabled = true
		cardScale.Scale = 0.94
		TweenService:Create(cardScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	else
		gui.Enabled = false
	end
end

local function showQuestion(payload)
	cancelAutoAdvance()
	currentSessionId = payload.sessionId
	currentQuestion = payload.question
	canSubmit = true
	waitingNext = false
	inSummary = false
	selectedOptionIndex = nil

	titleLabel.Text = payload.title or "Kuis Edukasi"
	progressText.Text = string.format("Soal %d / %d", currentQuestion.index, currentQuestion.total)
	scoreBadge.Text = string.format("Benar: %d", payload.correctCount or 0)

	local ratio = currentQuestion.index / math.max(1, currentQuestion.total)
	TweenService:Create(barFill, TweenInfo.new(0.22), { Size = UDim2.new(ratio, 0, 1, 0) }):Play()

	questionLabel.Text = currentQuestion.prompt or ""
	questionBox.Visible = true
	hintBox.Visible = false
	hintBox.Text = ""
	feedbackBox.Visible = false
	feedbackBox.Text = ""
	summaryFrame.Visible = false
	closeSummaryBtn.Visible = false
	startExamBtn.Visible = false
	isCurrentFinalExam = (payload.topic == "semua" and currentQuestion.total >= 10)
	statusLabel.Visible = false
	statusLabel.Text = ""
	hintBtn.Visible = (currentQuestion.hasHint == true)

	local options = currentQuestion.options
	if typeof(options) == "table" and #options > 0 then
		optionsFrame.Visible = true
		textInputFrame.Visible = false
		for i = 1, 4 do
			local btn = optionButtons[i]
			if options[i] ~= nil then
				btn.Visible = true
				btn.Text = LETTERS[i] .. ". " .. tostring(options[i])
			else
				btn.Visible = false
				btn.Text = ""
			end
		end
		setOptionsInteractive(true, nil)
	else
		optionsFrame.Visible = false
		textInputFrame.Visible = true
		textBox.Text = ""
		setOptionsInteractive(true, nil)
	end

	updateResponsiveLayout()
	setGuiVisible(true)
end

local function submitAnswer(answerValue, optionIdx)
	if not canSubmit or not currentSessionId or not currentQuestion then
		return
	end
	canSubmit = false
	selectedOptionIndex = optionIdx
	setOptionsInteractive(false, optionIdx)

	statusLabel.Text = "Memeriksa jawaban..."
	statusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
	statusLabel.Visible = true

	actionEvent:FireServer("submit", {
		sessionId = currentSessionId,
		questionId = currentQuestion.questionId,
		answer = answerValue,
	})
end

for i, btn in ipairs(optionButtons) do
	btn.MouseButton1Click:Connect(function()
		if not canSubmit or not currentQuestion then return end
		if currentQuestion.type == "true_false" then
			submitAnswer(i == 1, i)
		else
			submitAnswer(i, i)
		end
	end)
end

submitTextBtn.MouseButton1Click:Connect(function()
	if not canSubmit then return end
	submitAnswer(textBox.Text, nil)
end)

hintBtn.MouseButton1Click:Connect(function()
	if not currentSessionId or not currentQuestion then return end
	actionEvent:FireServer("hint", {
		sessionId = currentSessionId,
		questionId = currentQuestion.questionId,
	})
end)

local function closeQuizUi(notifyServer)
	cancelAutoAdvance()
	if notifyServer and currentSessionId and not inSummary then
		actionEvent:FireServer("close", {
			sessionId = currentSessionId,
		})
	end
	currentSessionId = nil
	currentQuestion = nil
	canSubmit = false
	waitingNext = false
	inSummary = false
	selectedOptionIndex = nil
	setGuiVisible(false)
end

startExamBtn.MouseButton1Click:Connect(function()
	if pendingFirstQuestion then
		local pkt = pendingFirstQuestion
		pendingFirstQuestion = nil
		startExamBtn.Visible = false
		showQuestion(pkt)
	end
end)

closeSummaryBtn.MouseButton1Click:Connect(function()
	closeQuizUi(false)
end)

closeBtn.MouseButton1Click:Connect(function()
	closeQuizUi(true)
end)

sessionEvent.OnClientEvent:Connect(function(packet)
	if typeof(packet) ~= "table" then return end
	local action = packet.action
	local data = packet.data
	if typeof(data) ~= "table" then return end

	if action == "show_question" then
		local isExamIntro = (data.topic == "semua" and data.question and data.question.index == 1 and data.question.total >= 10 and introShownForSession ~= data.sessionId)
		if isExamIntro then
			introShownForSession = data.sessionId
			currentSessionId = data.sessionId
			pendingFirstQuestion = data
			isCurrentFinalExam = true
			canSubmit = false
			waitingNext = false
			inSummary = false

			titleLabel.Text = data.title or "Ujian Akhir"
			progressText.Text = "Pengantar Ujian Akhir"
			scoreBadge.Text = "10 Soal"
			barFill.Size = UDim2.new(0, 0, 1, 0)

			questionBox.Visible = false
			optionsFrame.Visible = false
			textInputFrame.Visible = false
			hintBox.Visible = false
			feedbackBox.Visible = false
			hintBtn.Visible = false
			statusLabel.Visible = false
			closeSummaryBtn.Visible = false

			summaryFrame.Visible = true
			summaryLabel.Text = "UJIAN AKHIR (LEVEL 1–9)\n\n"
				.. "• Tujuan: Membuka Gerbang Kemenangan.\n"
				.. "• Jumlah soal: 10 pertanyaan.\n"
				.. "• Materi: gabungan Level 1–9.\n"
				.. "• Cara jawab: pilih opsi A/B/C/D atau ketik jawaban.\n"
				.. "• Syarat lulus: minimal 7 benar (70%)."
			startExamBtn.Visible = true
			setGuiVisible(true)
			return
		end
		showQuestion(data)

	elseif action == "feedback" then
		if data.sessionId ~= currentSessionId then return end
		canSubmit = false
		waitingNext = true
		setOptionsInteractive(false, selectedOptionIndex)

		-- Sorot tombol yang dipilih sesuai hasil validasi server
		if selectedOptionIndex and optionButtons[selectedOptionIndex] then
			if data.isCorrect then
				optionButtons[selectedOptionIndex].BackgroundColor3 = Color3.fromRGB(22, 101, 52)
				optionStrokes[selectedOptionIndex].Color = Color3.fromRGB(74, 222, 128)
				optionStrokes[selectedOptionIndex].Transparency = 0
			else
				optionButtons[selectedOptionIndex].BackgroundColor3 = Color3.fromRGB(153, 27, 27)
				optionStrokes[selectedOptionIndex].Color = Color3.fromRGB(248, 113, 113)
				optionStrokes[selectedOptionIndex].Transparency = 0
			end
		end

		scoreBadge.Text = string.format("Benar: %d", data.correctCount or 0)
		feedbackBox.Visible = true

		if data.isCorrect then
			feedbackBox.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
			feedbackBox.TextColor3 = Color3.fromRGB(220, 252, 231)
			local gachaTag = data.gachaGranted and "\n+1 Gacha Power-Up diterima!" or ""
			feedbackBox.Text = "Benar! " .. tostring(data.explanation or "") .. gachaTag
		else
			feedbackBox.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
			feedbackBox.TextColor3 = Color3.fromRGB(254, 226, 226)
			feedbackBox.Text = "Belum tepat. " .. tostring(data.explanation or "")
			if typeof(data.hint) == "string" and data.hint ~= "" then
				hintBox.Text = "Petunjuk: " .. data.hint
				hintBox.Visible = true
			end
		end

		statusLabel.Visible = true
		statusLabel.TextColor3 = Color3.fromRGB(125, 211, 252)
		statusLabel.Text = data.isLastQuestion and "Menampilkan ringkasan..." or "Soal berikutnya otomatis..."

		-- Auto-next / auto-complete setelah jeda aman, bisa dibatalkan jika sesi ditutup/diganti
		cancelAutoAdvance()
		local myToken = autoAdvanceToken
		local mySessionId = currentSessionId
		task.delay(AUTO_NEXT_DELAY, function()
			if myToken ~= autoAdvanceToken then return end
			if not waitingNext or currentSessionId ~= mySessionId then return end
			waitingNext = false
			actionEvent:FireServer("next", {
				sessionId = mySessionId,
			})
		end)

	elseif action == "hint" then
		if data.sessionId ~= currentSessionId then return end
		if typeof(data.hint) == "string" and data.hint ~= "" then
			hintBox.Text = "Petunjuk: " .. data.hint
			hintBox.Visible = true
		end

	elseif action == "error" then
		-- Jika server menolak jawaban, tampilkan error & aktifkan kembali input (jangan dianggap sukses)
		if not waitingNext and currentSessionId then
			cancelAutoAdvance()
			canSubmit = true
			selectedOptionIndex = nil
			setOptionsInteractive(true, nil)
			feedbackBox.Visible = true
			feedbackBox.BackgroundColor3 = Color3.fromRGB(113, 63, 18)
			feedbackBox.TextColor3 = Color3.fromRGB(254, 249, 195)
			feedbackBox.Text = tostring(data.message or "Jawaban gagal diproses oleh server.")
			statusLabel.Visible = false
		end

	elseif action == "session_complete" then
		cancelAutoAdvance()
		canSubmit = false
		waitingNext = false
		inSummary = true
		questionBox.Visible = false
		optionsFrame.Visible = false
		textInputFrame.Visible = false
		hintBox.Visible = false
		feedbackBox.Visible = false
		hintBtn.Visible = false
		statusLabel.Visible = false

		summaryFrame.Visible = true
		if data.contextId == "exam_final_exam_l10" or isCurrentFinalExam then
			local acc = data.accuracy or 0
			local passed = acc >= 70
			local statusLine = passed
				and "STATUS: LULUS!\nGerbang Kemenangan sekarang terbuka."
				or "STATUS: BELUM LULUS\nSkor minimal 70% (7/10 benar). Kamu boleh mencoba lagi."
			summaryLabel.Text = string.format(
				"Hasil Ujian Akhir\n\n%s\n\nBenar: %d / %d\nSalah: %d\nAkurasi: %d%%",
				statusLine,
				data.correctCount or 0,
				data.totalQuestions or 0,
				data.wrongCount or 0,
				acc
			)
		else
			summaryLabel.Text = string.format(
				"Kuis Selesai!\n\nBenar: %d / %d\nSalah: %d\nAkurasi: %d%%",
				data.correctCount or 0,
				data.totalQuestions or 0,
				data.wrongCount or 0,
				data.accuracy or 0
			)
		end
		startExamBtn.Visible = false
		closeSummaryBtn.Visible = true

	elseif action == "session_closed" then
		closeQuizUi(false)
	end
end)
