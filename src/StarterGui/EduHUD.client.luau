-- StarterGui.EduHUD
-- HUD progres pemain modern & minimalis (read-only, menerima snapshot dari server via ProgressUpdated).
-- Responsif untuk PC & Mobile, tidak mengganggu kontrol parkour.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local eduRemotes = ReplicatedStorage:WaitForChild("EduSystem"):WaitForChild("Remotes")
local progressEvent = eduRemotes:WaitForChild("ProgressUpdated")

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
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

-- ScreenGui
local gui = Instance.new("ScreenGui")
gui.Name = "EduHudGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 2
gui.Parent = playerGui

-- Container kompak di kiri atas (tidak menutupi area kontrol mobile maupun tengah layar)
local panel = Instance.new("Frame")
panel.Name = "ProgressPanel"
panel.AnchorPoint = Vector2.new(0, 0)
panel.Position = UDim2.new(0, 12, 0, 12)
panel.Size = UDim2.new(0, 224, 0, 88)
panel.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Active = false
panel.Parent = gui
addCorner(panel, 14)
addStroke(panel, Color3.fromRGB(56, 189, 248), 1.5, 0.45)

local constraint = Instance.new("UISizeConstraint")
constraint.MinSize = Vector2.new(180, 78)
constraint.MaxSize = Vector2.new(250, 96)
constraint.Parent = panel

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 12)
pad.Parent = panel

-- Baris 1: Level & Coin
local topRow = Instance.new("Frame")
topRow.Size = UDim2.new(1, 0, 0, 22)
topRow.BackgroundTransparency = 1
topRow.Parent = panel

local levelLabel = Instance.new("TextLabel")
levelLabel.Name = "LevelLabel"
levelLabel.Size = UDim2.new(0.58, 0, 1, 0)
levelLabel.BackgroundTransparency = 1
levelLabel.Font = Enum.Font.GothamBold
levelLabel.TextSize = 14
levelLabel.TextColor3 = Color3.fromRGB(241, 245, 249)
levelLabel.TextXAlignment = Enum.TextXAlignment.Left
levelLabel.Text = "Level 1 / 10"
levelLabel.Parent = topRow

local coinLabel = Instance.new("TextLabel")
coinLabel.Name = "CoinLabel"
coinLabel.Size = UDim2.new(0.42, 0, 1, 0)
coinLabel.Position = UDim2.fromScale(0.58, 0)
coinLabel.BackgroundTransparency = 1
coinLabel.Font = Enum.Font.GothamBold
coinLabel.TextSize = 13
coinLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
coinLabel.TextXAlignment = Enum.TextXAlignment.Right
coinLabel.Text = "Coin: 0"
coinLabel.Parent = topRow

-- Baris 2: XP text
local xpLabel = Instance.new("TextLabel")
xpLabel.Name = "XpLabel"
xpLabel.Position = UDim2.new(0, 0, 0, 24)
xpLabel.Size = UDim2.new(1, 0, 0, 16)
xpLabel.BackgroundTransparency = 1
xpLabel.Font = Enum.Font.GothamMedium
xpLabel.TextSize = 12
xpLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
xpLabel.TextXAlignment = Enum.TextXAlignment.Left
xpLabel.Text = "XP: 0  (0 / 250)"
xpLabel.Parent = panel

-- Baris 3: Progress bar XP
local barBg = Instance.new("Frame")
barBg.Name = "XpBarBg"
barBg.Position = UDim2.new(0, 0, 0, 44)
barBg.Size = UDim2.new(1, 0, 0, 8)
barBg.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
barBg.BorderSizePixel = 0
barBg.Parent = panel
addCorner(barBg, 4)

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
addCorner(barFill, 4)

-- Baris 4: Level terbuka
local unlockedLabel = Instance.new("TextLabel")
unlockedLabel.Name = "UnlockedLabel"
unlockedLabel.Position = UDim2.new(0, 0, 0, 56)
unlockedLabel.Size = UDim2.new(1, 0, 0, 16)
unlockedLabel.BackgroundTransparency = 1
unlockedLabel.Font = Enum.Font.GothamMedium
unlockedLabel.TextSize = 11
unlockedLabel.TextColor3 = Color3.fromRGB(125, 211, 252)
unlockedLabel.TextXAlignment = Enum.TextXAlignment.Left
unlockedLabel.Text = "Terbuka: 1 / 10  •  Selesai: 0"
unlockedLabel.Parent = panel

local function applySnapshot(snap)
	if typeof(snap) ~= "table" then return end

	local curLvl = snap.currentLevel or 1
	local maxLvl = snap.maxLevel or 10
	local unlocked = snap.unlockedLevel or 1
	local xp = snap.xp or 0
	local xpCur = snap.xpTierCurrent or 0
	local xpTarget = math.max(1, snap.xpTierTarget or 250)
	local coins = snap.coins or 0
	local completedCount = snap.completedCount or 0

	levelLabel.Text = string.format("Level %d / %d", curLvl, maxLvl)
	coinLabel.Text = string.format("Coin: %d", coins)
	xpLabel.Text = string.format("XP: %d  (%d / %d)", xp, xpCur, xpTarget)
	unlockedLabel.Text = string.format("Terbuka: %d / %d  •  Selesai: %d", unlocked, maxLvl, completedCount)

	local ratio = math.clamp(xpCur / xpTarget, 0, 1)
	TweenService:Create(barFill, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(ratio, 0, 1, 0),
	}):Play()
end

progressEvent.OnClientEvent:Connect(applySnapshot)
