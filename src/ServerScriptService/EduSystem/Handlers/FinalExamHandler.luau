-- ServerScriptService.EduSystem.Handlers.FinalExamHandler
-- Menangani stasiun Ujian Akhir (tag: FinalExamStation) gabungan materi Level 1–9.
-- Menggunakan QuizService existing; tidak mengubah Level 10 secara otomatis & anti-reward ganda lewat RewardService.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local QuizService = require(ServerScriptService.EduSystem.Services.QuizService)
local LevelService = require(ServerScriptService.EduSystem.Services.LevelService)
local QuizGateHandler = require(ServerScriptService.EduSystem.Handlers.QuizGateHandler)

local gateEvent = ReplicatedStorage.EduSystem.Remotes:WaitForChild("GateStateChanged")

local FinalExamHandler = {}

local TAG = Constants.TAGS.FINAL_EXAM_STATION
local ATTR = Constants.ATTRIBUTES
local MAX_DIST = Constants.MAX_INTERACTION_DISTANCE or 30
local COOLDOWN = 1.5

local initialized = false
local connected = {}        -- [inst] = true
local lastInteractAt = {}   -- [userId] = os.clock()
local passedExams = {}      -- [userId] = { [examId] = true }

local function getPart(inst)
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
	end
	return nil
end

function FinalExamHandler.hasPassed(player, examId)
	return player ~= nil and passedExams[player.UserId] ~= nil and passedExams[player.UserId][examId] == true
end

function FinalExamHandler.tryStartExam(player, stationInstance)
	if not player or not player.Parent or not stationInstance then
		return false, "invalid_args"
	end

	local part = getPart(stationInstance)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not part or (hrp.Position - part.Position).Magnitude > MAX_DIST then
		return false, "too_far"
	end

	local uid = player.UserId
	local now = os.clock()
	if lastInteractAt[uid] and (now - lastInteractAt[uid]) < COOLDOWN then
		return false, "cooldown"
	end
	lastInteractAt[uid] = now

	local gateIdForMsg = stationInstance:GetAttribute(ATTR.GATE_ID) or "gate_l10_victory"

	if not LevelService.isLevelUnlocked(player, 10) then
		gateEvent:FireClient(player, gateIdForMsg, "notice", {
			reason = "level_10_locked",
			message = "Level 10 masih terkunci. Selesaikan Level 9 terlebih dahulu.",
		})
		return false, "level_10_locked"
	end

	if QuizService.getSession(player) then
		gateEvent:FireClient(player, gateIdForMsg, "notice", {
			reason = "session_busy",
			message = "Selesaikan kuis yang sedang berjalan terlebih dahulu.",
		})
		return false, "session_busy"
	end

	local examId = stationInstance:GetAttribute(ATTR.EXAM_ID) or "final_exam_l10"
	local qCount = stationInstance:GetAttribute(ATTR.QUESTION_COUNT) or 10
	local passPercent = stationInstance:GetAttribute("PassPercent") or 70
	local gateId = stationInstance:GetAttribute(ATTR.GATE_ID) or ""

	local session, status = QuizService.startSession(player, {
		levelId = 10,
		topic = "semua",
		questionCount = qCount,
		contextId = "exam_" .. examId, -- reward hanya cair 1x lewat RewardService.claimedRewards
		title = "Ultimate Knowledge — Final Exam",
		unlockOnPass = false, -- tidak mengubah/membuka Level 10 otomatis sebelum fase desain level
		onComplete = function(p, summary)
			if (summary.accuracy or 0) >= passPercent then
				passedExams[p.UserId] = passedExams[p.UserId] or {}
				passedExams[p.UserId][examId] = true
				if gateId ~= "" then
					QuizGateHandler.unlockGate(p, gateId, "final_exam_passed")
				end
			end
		end,
	})

	if not session then
		return false, status
	end
	return true, "started"
end

local function setupStation(inst)
	if connected[inst] then return end
	local part = getPart(inst)
	if not part then return end
	connected[inst] = true

	local prompt = part:FindFirstChild("FinalExamPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "FinalExamPrompt"
		prompt.ActionText = "Mulai Final Exam"
		prompt.ObjectText = "Ultimate Knowledge"
		prompt.MaxActivationDistance = math.min(14, MAX_DIST)
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
	end
	prompt.Triggered:Connect(function(player)
		FinalExamHandler.tryStartExam(player, inst)
	end)
end

function FinalExamHandler.init()
	if initialized then return end
	initialized = true

	CollectionService:GetInstanceAddedSignal(TAG):Connect(setupStation)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		connected[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(TAG)) do
		setupStation(inst)
	end

	Players.PlayerRemoving:Connect(function(player)
		lastInteractAt[player.UserId] = nil
		passedExams[player.UserId] = nil
	end)
end

return FinalExamHandler
