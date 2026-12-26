-- StarterPlayer.StarterPlayerScripts.GateVisualController
-- Mengatur visual & kolisi gerbang secara LOKAL per pemain berdasarkan sinyal GateStateChanged dari server.
-- Tidak memengaruhi pemain lain dan tidak menyimpan otoritas pembukaan gerbang.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Constants = require(ReplicatedStorage:WaitForChild("EduSystem"):WaitForChild("Constants"))
local gateEvent = ReplicatedStorage.EduSystem.Remotes:WaitForChild("GateStateChanged")

local GATE_TAG = Constants.TAGS.QUIZ_GATE
local GATE_ID_ATTR = Constants.ATTRIBUTES.GATE_ID

local originalProps = {} -- [BasePart] = { Color, Transparency, CanCollide }

local function getParts(inst)
	local list = {}
	if inst:IsA("BasePart") then
		table.insert(list, inst)
	elseif inst:IsA("Model") then
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(list, d)
			end
		end
	end
	return list
end

local function cachePart(part)
	if not originalProps[part] then
		originalProps[part] = {
			Color = part.Color,
			Transparency = part.Transparency,
			CanCollide = part.CanCollide,
		}
	end
	return originalProps[part]
end

local function applyToGate(gateId, state)
	for _, inst in ipairs(CollectionService:GetTagged(GATE_TAG)) do
		if inst:GetAttribute(GATE_ID_ATTR) == gateId then
			for _, part in ipairs(getParts(inst)) do
				local orig = cachePart(part)
				if state == "open" then
					part.CanCollide = false
					TweenService:Create(part, TweenInfo.new(0.35), {
						Transparency = 0.78,
						Color = Color3.fromRGB(52, 211, 153),
					}):Play()
				elseif state == "locked" then
					part.CanCollide = orig.CanCollide
					TweenService:Create(part, TweenInfo.new(0.25), {
						Transparency = orig.Transparency,
						Color = orig.Color,
					}):Play()
				elseif state == "feedback_wrong" then
					local prevColor = part.Color
					part.Color = Color3.fromRGB(239, 68, 68)
					task.delay(0.45, function()
						if part.Parent then
							TweenService:Create(part, TweenInfo.new(0.25), { Color = prevColor }):Play()
						end
					end)
				end
			end
		end
	end
end

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local noticeGui = nil
local noticeLabel = nil
local noticeToken = 0

local function ensureNoticeUi()
	if noticeGui and noticeGui.Parent then return end
	local pg = localPlayer:WaitForChild("PlayerGui")
	noticeGui = Instance.new("ScreenGui")
	noticeGui.Name = "GateNoticeGui"
	noticeGui.ResetOnSpawn = false
	noticeGui.DisplayOrder = 15
	noticeGui.Enabled = false
	noticeGui.Parent = pg

	local frame = Instance.new("Frame")
	frame.Name = "Toast"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 20)
	frame.Size = UDim2.new(0.88, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundColor3 = Color3.fromRGB(30, 38, 58)
	frame.BackgroundTransparency = 0.06
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Parent = noticeGui

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = frame

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(251, 191, 36)
	s.Thickness = 2
	s.Parent = frame

	local sc = Instance.new("UISizeConstraint")
	sc.MinSize = Vector2.new(240, 0)
	sc.MaxSize = Vector2.new(520, 140)
	sc.Parent = frame

	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 10)
	p.PaddingBottom = UDim.new(0, 10)
	p.PaddingLeft = UDim.new(0, 14)
	p.PaddingRight = UDim.new(0, 14)
	p.Parent = frame

	noticeLabel = Instance.new("TextLabel")
	noticeLabel.Size = UDim2.new(1, 0, 0, 0)
	noticeLabel.AutomaticSize = Enum.AutomaticSize.Y
	noticeLabel.BackgroundTransparency = 1
	noticeLabel.Font = Enum.Font.GothamSemibold
	noticeLabel.TextSize = 14
	noticeLabel.TextColor3 = Color3.fromRGB(254, 243, 199)
	noticeLabel.TextWrapped = true
	noticeLabel.Text = ""
	noticeLabel.Parent = frame
end

local function showNotice(msg)
	if typeof(msg) ~= "string" or msg == "" then return end
	ensureNoticeUi()
	noticeToken += 1
	local myToken = noticeToken
	noticeLabel.Text = msg
	noticeGui.Enabled = true
	task.delay(3.5, function()
		if myToken == noticeToken and noticeGui then
			noticeGui.Enabled = false
		end
	end)
end

gateEvent.OnClientEvent:Connect(function(gateId, state, payload)
	if typeof(gateId) ~= "string" or typeof(state) ~= "string" then
		return
	end
	if state ~= "notice" then
		applyToGate(gateId, state)
	end
	if typeof(payload) == "table" and typeof(payload.message) == "string" and payload.message ~= "" then
		showNotice(payload.message)
	end
end)
