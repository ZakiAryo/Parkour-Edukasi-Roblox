-- ServerScriptService.EduSystem.Handlers.QuizGateHandler
-- Menangani gerbang kuis (tag: QuizGate). Membuka gerbang PER PEMAIN via GateStateChanged
-- setelah persyaratan jawaban benar dari QuizService terpenuhi.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local QuizService = require(ServerScriptService.EduSystem.Services.QuizService)

local gateEvent = ReplicatedStorage.EduSystem.Remotes:WaitForChild("GateStateChanged")

local QuizGateHandler = {}

local TAG = Constants.TAGS.QUIZ_GATE
local ATTR = Constants.ATTRIBUTES
local MAX_DIST = Constants.MAX_INTERACTION_DISTANCE or 30
local COOLDOWN = 1.0

local initialized = false
local connected = {}        -- [inst] = true
local unlockedGates = {}    -- [userId] = { [gateId] = true }
local lastInteractAt = {}   -- [userId] = os.clock()

local function getPart(inst)
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
	end
	return nil
end

local function isWithinDistance(player, part)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not part then return false end
	return (hrp.Position - part.Position).Magnitude <= MAX_DIST
end

function QuizGateHandler.isGateUnlocked(player, gateId)
	if not player or typeof(gateId) ~= "string" then return false end
	local map = unlockedGates[player.UserId]
	return map ~= nil and map[gateId] == true
end

function QuizGateHandler.unlockGate(player, gateId, reason)
	if not player or typeof(gateId) ~= "string" or gateId == "" then return false end
	local uid = player.UserId
	unlockedGates[uid] = unlockedGates[uid] or {}
	unlockedGates[uid][gateId] = true
	if player.Parent then
		gateEvent:FireClient(player, gateId, "open", { reason = reason or "passed" })
	end
	return true
end

function QuizGateHandler.resetGate(player, gateId)
	if not player or typeof(gateId) ~= "string" then return false end
	local map = unlockedGates[player.UserId]
	if map then
		map[gateId] = nil
	end
	if player.Parent then
		gateEvent:FireClient(player, gateId, "locked", { reason = "reset" })
	end
	return true
end

function QuizGateHandler.tryInteract(player, gateInstance)
	if not player or not player.Parent or not gateInstance then
		return false, "invalid_args"
	end
	local gateId = gateInstance:GetAttribute(ATTR.GATE_ID)
	if typeof(gateId) ~= "string" or gateId == "" then
		return false, "missing_gate_id"
	end

	local part = getPart(gateInstance)
	if not isWithinDistance(player, part) then
		return false, "too_far"
	end

	local uid = player.UserId
	local now = os.clock()
	if lastInteractAt[uid] and (now - lastInteractAt[uid]) < COOLDOWN then
		return false, "cooldown"
	end
	lastInteractAt[uid] = now

	if QuizGateHandler.isGateUnlocked(player, gateId) then
		gateEvent:FireClient(player, gateId, "open", { reason = "already_unlocked" })
		return true, "already_unlocked"
	end

	local requiredGateId = gateInstance:GetAttribute("RequiredGateId")
	if typeof(requiredGateId) == "string" and requiredGateId ~= "" then
		if not QuizGateHandler.isGateUnlocked(player, requiredGateId) then
			local reqLabel = (requiredGateId == "gate_l9_1") and "Gerbang Logika 1" or requiredGateId
			gateEvent:FireClient(player, gateId, "feedback_wrong", {
				reason = "prerequisite_locked",
				requiredGateId = requiredGateId,
				message = "Gerbang ini masih terkunci. Selesaikan " .. reqLabel .. " terlebih dahulu.",
			})
			return false, "prerequisite_locked"
		end
	end

	-- Jika gerbang ini membutuhkan Ujian Akhir (Final Exam), cegah bypass lewat kuis 1 soal
	local requiredExamId = gateInstance:GetAttribute("RequiredExamId")
	if typeof(requiredExamId) == "string" and requiredExamId ~= "" then
		if not QuizGateHandler.isGateUnlocked(player, gateId) then
			gateEvent:FireClient(player, gateId, "feedback_wrong", {
				reason = "exam_required",
				requiredExamId = requiredExamId,
				message = "Selesaikan Ujian Akhir (Final Exam) di depan gerbang ini terlebih dahulu.",
			})
			return false, "exam_required"
		end
	end

	-- Jangan ganggu sesi kuis aktif pemain
	if QuizService.getSession(player) then
		gateEvent:FireClient(player, gateId, "feedback_wrong", {
			reason = "session_busy",
			message = "Selesaikan kuis yang sedang berjalan terlebih dahulu.",
		})
		return false, "session_busy"
	end

	local topic = gateInstance:GetAttribute(ATTR.TOPIC) or "sejarah"
	local levelId = gateInstance:GetAttribute(ATTR.LEVEL_ID)
	local qCount = gateInstance:GetAttribute(ATTR.QUESTION_COUNT) or 1
	local requiredCorrect = gateInstance:GetAttribute(ATTR.REQUIRED_CORRECT) or qCount

	local session, status = QuizService.startSession(player, {
		levelId = levelId,
		topic = topic,
		questionCount = qCount,
		contextId = "gate_" .. gateId,
		title = "Quiz Gate — " .. tostring(gateId),
		unlockOnPass = false,
		onComplete = function(p, summary)
			if summary.correctCount >= requiredCorrect then
				QuizGateHandler.unlockGate(p, gateId, "quiz_passed")
			elseif p.Parent then
				gateEvent:FireClient(p, gateId, "feedback_wrong", {
					correct = summary.correctCount,
					required = requiredCorrect,
				})
			end
		end,
	})

	if not session then
		return false, status
	end
	return true, "started"
end

local function setupGate(inst)
	if connected[inst] then return end
	local part = getPart(inst)
	if not part then return end
	connected[inst] = true

	local prompt = part:FindFirstChild("QuizGatePrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "QuizGatePrompt"
		prompt.ActionText = "Jawab Kuis"
		prompt.ObjectText = inst:GetAttribute("DisplayName") or "Gerbang Kuis"
		prompt.MaxActivationDistance = math.min(14, MAX_DIST)
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
	end

	prompt.Triggered:Connect(function(player)
		QuizGateHandler.tryInteract(player, inst)
	end)
end

function QuizGateHandler.init()
	if initialized then return end
	initialized = true

	CollectionService:GetInstanceAddedSignal(TAG):Connect(setupGate)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		connected[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(TAG)) do
		setupGate(inst)
	end

	Players.PlayerRemoving:Connect(function(player)
		unlockedGates[player.UserId] = nil
		lastInteractAt[player.UserId] = nil
	end)
end

return QuizGateHandler
