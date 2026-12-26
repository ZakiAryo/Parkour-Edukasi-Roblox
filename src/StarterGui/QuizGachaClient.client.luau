-- Client untuk Kuis Checkpoint + Gacha Power-Up
-- Menampilkan dialog box kuis pilihan ganda saat server mengirim soal,
-- dan animasi reveal gacha saat jawaban benar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local remotes = ReplicatedStorage:WaitForChild("QuizRemotes")
local showQuizEvent = remotes:WaitForChild("ShowQuiz")
local submitAnswerEvent = remotes:WaitForChild("SubmitAnswer")
local quizFeedbackEvent = remotes:WaitForChild("QuizFeedback")
local gachaResultEvent = remotes:WaitForChild("GachaResult")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ====== BANGUN GUI ======
local gui = Instance.new("ScreenGui")
gui.Name = "QuizGachaGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

-- ======================================================
-- >>> ASSET GAMBAR: GANTI "rbxassetid://0" DENGAN ID GAMBAR KAMU <<<
-- ======================================================
local ASSETS = {
	-- Background dialog box kuis -> desain 920 x 720 px (ditampilkan 460 x 360)
	QuizBackground = "rbxassetid://0",

	-- Background tombol jawaban (opsional) -> desain 872 x 68 px (ditampilkan 436 x 34)
	OptionButton = "rbxassetid://0",

	-- Kotak gacha -> desain 240 x 240 px (ditampilkan 120 x 120)
	GachaBox = "rbxassetid://0",

	-- Kartu power-up -> desain 840 x 600 px (ditampilkan 420 x 300)
	GachaCard = "rbxassetid://0",
}

-- Pasang gambar sebagai background; diabaikan dulu selama ID masih 0
local function makeImage(parent, assetId)
	if assetId == "rbxassetid://0" then return end
	local img = Instance.new("ImageLabel")
	img.Name = "BackgroundImage"
	img.Size = UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = assetId
	img.Parent = parent
end

local function makeCorner(parent)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = parent
end

local function playSound(id, volume)
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume or 0.6
	sound.Parent = gui
	sound:Play()
	sound.Ended:Connect(function() sound:Destroy() end)
	return sound
end

-- ----- Frame Kuis -----
local quizFrame = Instance.new("Frame")
quizFrame.Name = "QuizFrame"
quizFrame.AnchorPoint = Vector2.new(0.5, 0.5)
quizFrame.Position = UDim2.fromScale(0.5, 0.5)
quizFrame.Size = UDim2.fromScale(0.85, 0.6)
quizFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
quizFrame.BackgroundTransparency = 0.05
quizFrame.BorderSizePixel = 0
quizFrame.Visible = false
makeCorner(quizFrame)
makeImage(quizFrame, ASSETS.QuizBackground) -- >>> background dialog kuis
local quizConstraint = Instance.new("UISizeConstraint")
quizConstraint.MaxSize = Vector2.new(460, 360)
quizConstraint.Parent = quizFrame
local quizStroke = Instance.new("UIStroke")
quizStroke.Color = Color3.fromRGB(255, 215, 0)
quizStroke.Thickness = 3
quizStroke.Parent = quizFrame
quizFrame.Parent = gui

local quizTitle = Instance.new("TextLabel")
quizTitle.Name = "Title"
quizTitle.Size = UDim2.new(1, -20, 0, 34)
quizTitle.Position = UDim2.new(0, 10, 0, 8)
quizTitle.BackgroundTransparency = 1
quizTitle.Text = "KUIS CHECKPOINT!"
quizTitle.Font = Enum.Font.Arcade
quizTitle.TextScaled = true
quizTitle.TextColor3 = Color3.fromRGB(255, 215, 0)
quizTitle.Parent = quizFrame

local questionLabel = Instance.new("TextLabel")
questionLabel.Name = "Question"
questionLabel.Size = UDim2.new(1, -24, 0, 56)
questionLabel.Position = UDim2.new(0, 12, 0, 48)
questionLabel.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
questionLabel.BorderSizePixel = 0
makeCorner(questionLabel)
questionLabel.Text = ""
questionLabel.Font = Enum.Font.Arcade
questionLabel.TextScaled = true
questionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
questionLabel.TextWrapped = true
questionLabel.Parent = quizFrame

local optionButtons = {}
local feedbackLabel = Instance.new("TextLabel")
feedbackLabel.Name = "Feedback"
feedbackLabel.Size = UDim2.new(1, -24, 0, 26)
feedbackLabel.Position = UDim2.new(0, 12, 1, -32)
feedbackLabel.BackgroundTransparency = 1
feedbackLabel.Text = ""
feedbackLabel.Font = Enum.Font.Arcade
feedbackLabel.TextScaled = true
feedbackLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
feedbackLabel.Parent = quizFrame

for i = 1, 4 do
	local button = Instance.new("TextButton")
	button.Name = "Option" .. i
	button.Size = UDim2.new(1, -24, 0, 34)
	button.Position = UDim2.new(0, 12, 0, 112 + (i - 1) * 40)
	button.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
	button.BorderSizePixel = 0
	makeCorner(button)
	makeImage(button, ASSETS.OptionButton) -- >>> background tombol jawaban
	button.Text = ""
	button.Font = Enum.Font.Arcade
	button.TextScaled = true
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.AutoButtonColor = true
	button.Parent = quizFrame
	optionButtons[i] = button
end

local function setOptionsEnabled(enabled)
	for _, button in ipairs(optionButtons) do
		button.AutoButtonColor = enabled
		button.BackgroundColor3 = enabled and Color3.fromRGB(60, 60, 90) or Color3.fromRGB(45, 45, 65)
	end
end

-- ----- Frame Gacha -----
local gachaOverlay = Instance.new("Frame")
gachaOverlay.Name = "GachaOverlay"
gachaOverlay.Size = UDim2.fromScale(1, 1)
gachaOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
gachaOverlay.BackgroundTransparency = 0.4
gachaOverlay.Active = true
gachaOverlay.Visible = false
gachaOverlay.Parent = gui

local gachaBox = Instance.new("Frame")
gachaBox.Name = "GachaBox"
gachaBox.AnchorPoint = Vector2.new(0.5, 0.5)
gachaBox.Position = UDim2.fromScale(0.5, 0.5)
gachaBox.Size = UDim2.fromOffset(120, 120)
gachaBox.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
gachaBox.BorderSizePixel = 0
makeCorner(gachaBox)
makeImage(gachaBox, ASSETS.GachaBox) -- >>> background kotak gacha
local boxStroke = Instance.new("UIStroke")
boxStroke.Color = Color3.fromRGB(255, 255, 255)
boxStroke.Thickness = 4
boxStroke.Parent = gachaBox
gachaBox.Parent = gachaOverlay

local boxLabel = Instance.new("TextLabel")
boxLabel.Size = UDim2.fromScale(1, 1)
boxLabel.BackgroundTransparency = 1
boxLabel.Text = "?"
boxLabel.Font = Enum.Font.Arcade
boxLabel.TextScaled = true
boxLabel.TextColor3 = Color3.fromRGB(30, 30, 45)
boxLabel.Parent = gachaBox

local gachaCard = Instance.new("Frame")
gachaCard.Name = "GachaCard"
gachaCard.AnchorPoint = Vector2.new(0.5, 0.5)
gachaCard.Position = UDim2.fromScale(0.5, 0.5)
gachaCard.Size = UDim2.fromScale(0.8, 0.5)
gachaCard.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
gachaCard.BorderSizePixel = 0
makeCorner(gachaCard)
makeImage(gachaCard, ASSETS.GachaCard) -- >>> background kartu power-up
local cardConstraint = Instance.new("UISizeConstraint")
cardConstraint.MaxSize = Vector2.new(420, 300)
cardConstraint.Parent = gachaCard
gachaCard.Visible = false
gachaCard.Parent = gachaOverlay

local cardRarity = Instance.new("TextLabel")
cardRarity.Size = UDim2.new(1, -20, 0, 28)
cardRarity.Position = UDim2.new(0, 10, 0, 10)
cardRarity.BackgroundTransparency = 1
cardRarity.Text = ""
cardRarity.Font = Enum.Font.Arcade
cardRarity.TextScaled = true
cardRarity.TextColor3 = Color3.fromRGB(200, 200, 200)
cardRarity.Parent = gachaCard

local cardName = Instance.new("TextLabel")
cardName.Size = UDim2.new(1, -20, 0, 44)
cardName.Position = UDim2.new(0, 10, 0, 44)
cardName.BackgroundTransparency = 1
cardName.Text = ""
cardName.Font = Enum.Font.Arcade
cardName.TextScaled = true
cardName.TextColor3 = Color3.fromRGB(255, 255, 255)
cardName.Parent = gachaCard

local cardDesc = Instance.new("TextLabel")
cardDesc.Size = UDim2.new(1, -30, 1, -130)
cardDesc.Position = UDim2.new(0, 15, 0, 96)
cardDesc.BackgroundTransparency = 1
cardDesc.Text = ""
cardDesc.Font = Enum.Font.Arcade
cardDesc.TextScaled = true
cardDesc.TextWrapped = true
cardDesc.TextColor3 = Color3.fromRGB(230, 230, 230)
cardDesc.Parent = gachaCard

local cardTapHint = Instance.new("TextLabel")
cardTapHint.Size = UDim2.new(1, -20, 0, 24)
cardTapHint.Position = UDim2.new(0, 10, 1, -30)
cardTapHint.BackgroundTransparency = 1
cardTapHint.Text = "( ketuk untuk lanjut )"
cardTapHint.Font = Enum.Font.Arcade
cardTapHint.TextScaled = true
cardTapHint.TextColor3 = Color3.fromRGB(150, 150, 150)
cardTapHint.Parent = gachaCard

-- ====== LOGIKA ======
local answering = false

showQuizEvent.OnClientEvent:Connect(function(data)
	questionLabel.Text = data.question
	for i, button in ipairs(optionButtons) do
		local letters = {"A", "B", "C", "D"}
		button.Text = letters[i] .. ". " .. tostring(data.options[i])
	end
	feedbackLabel.Text = ""
	setOptionsEnabled(true)
	answering = true
	quizFrame.Visible = true
end)

for i, button in ipairs(optionButtons) do
	button.MouseButton1Click:Connect(function()
		if not answering then return end
		if not quizFrame.Visible then return end
		answering = false
		setOptionsEnabled(false)
		submitAnswerEvent:FireServer(i)
	end)
end

quizFeedbackEvent.OnClientEvent:Connect(function()
	feedbackLabel.Text = "Jawaban salah! Soal baru dimuat..."
	playSound("rbxasset://sounds/splat.mp3", 0.5)
end)

local function hideQuiz()
	quizFrame.Visible = false
end

local gachaRunToken = 0
local gachaCanClose = false

local function closeGachaOverlay()
	if not gachaCanClose then return end
	gachaCanClose = false
	gachaRunToken += 1
	gachaOverlay.Visible = false
end

-- Satu listener saja (tidak didaftarkan berulang kali setiap reveal)
gachaOverlay.InputBegan:Connect(function(input)
	if not gachaCanClose or not gachaOverlay.Visible then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		closeGachaOverlay()
	end
end)

local function showGachaResult(result)
	if typeof(result) ~= "table" then return end
	hideQuiz()
	gachaRunToken += 1
	local myToken = gachaRunToken
	gachaCanClose = false

	gachaOverlay.Visible = true
	gachaCard.Visible = false
	gachaBox.Visible = true
	gachaBox.Position = UDim2.fromScale(0.5, 0.5)

	-- animasi: kotak gacha bergetar lalu kartu power-up muncul
	local shakeSequence = {
		UDim2.fromScale(0.47, 0.5),
		UDim2.fromScale(0.53, 0.5),
		UDim2.fromScale(0.45, 0.48),
		UDim2.fromScale(0.55, 0.52),
		UDim2.fromScale(0.5, 0.5),
	}
	for _, pos in ipairs(shakeSequence) do
		if myToken ~= gachaRunToken then return end
		local rattle = playSound("rbxasset://sounds/snap.mp3", 0.5)
		if rattle then rattle.PlaybackSpeed = 1.4 end
		local tween = TweenService:Create(gachaBox, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Position = pos})
		tween:Play()
		tween.Completed:Wait()
	end
	if myToken ~= gachaRunToken then return end
	task.wait(0.2)
	if myToken ~= gachaRunToken then return end

	-- reveal kartu
	gachaBox.Visible = false
	local colorTbl = result.color or {255, 215, 0}
	local rarityColor = Color3.fromRGB(colorTbl[1], colorTbl[2], colorTbl[3])
	cardRarity.Text = "[ " .. string.upper(tostring(result.rarity or "Biasa")) .. " ]"
	cardRarity.TextColor3 = rarityColor
	cardName.Text = tostring(result.name or "Power-Up")
	cardName.TextColor3 = rarityColor
	cardDesc.Text = tostring(result.desc or "")
	gachaCard.Visible = true
	gachaCard.BackgroundTransparency = 1
	for _, child in ipairs(gachaCard:GetChildren()) do
		if child:IsA("TextLabel") then child.TextTransparency = 1 end
	end

	playSound("rbxasset://sounds/electronicpingshort.wav", 0.7)
	local victory = playSound("rbxasset://sounds/victory.wav", result.rarity == "Langka" and 0.9 or 0.6)
	if victory and result.rarity == "Langka" then
		victory.PlaybackSpeed = 1.15
	end

	TweenService:Create(gachaCard, TweenInfo.new(0.25), {BackgroundTransparency = 0}):Play()
	for _, child in ipairs(gachaCard:GetChildren()) do
		if child:IsA("TextLabel") then
			TweenService:Create(child, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
		end
	end

	gachaCanClose = true
	task.delay(4, function()
		if myToken == gachaRunToken then
			closeGachaOverlay()
		end
	end)
end

gachaResultEvent.OnClientEvent:Connect(showGachaResult)