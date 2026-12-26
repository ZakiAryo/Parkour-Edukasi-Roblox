-- ServerScriptService.EduSystem.Handlers.AnswerPlatformHandler
-- Menangani platform jawaban A/B/C/D (tag: AnswerPlatform). Validasi jawaban di server via QuizService.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local QuestionBank = require(ServerScriptService.EduSystem.Data.QuestionBank)
local QuizService = require(ServerScriptService.EduSystem.Services.QuizService)
local QuizGateHandler = require(ServerScriptService.EduSystem.Handlers.QuizGateHandler)

local gateEvent = ReplicatedStorage.EduSystem.Remotes:WaitForChild("GateStateChanged")

local AnswerPlatformHandler = {}

local TAG = Constants.TAGS.ANSWER_PLATFORM
local ATTR = Constants.ATTRIBUTES
local COOLDOWN = 1.2

local initialized = false
local connected = {}        -- [part] = true
local lastStepAt = {}       -- [userId] = os.clock()
local solvedGroups = {}     -- [userId] = { [groupId] = true }

local function flashPlatform(part, color, duration)
	if not part or not part:IsA("BasePart") then return end
	local orig = part.Color
	part.Color = color
	task.delay(duration or 0.6, function()
		if part.Parent then part.Color = orig end
	end)
end

function AnswerPlatformHandler.evaluateChoice(player, platformPart)
	if not player or not player.Parent or not platformPart then
		return false, "invalid_args"
	end

	local uid = player.UserId
	local now = os.clock()
	if lastStepAt[uid] and (now - lastStepAt[uid]) < COOLDOWN then
		return false, "cooldown"
	end
	lastStepAt[uid] = now

	local groupId = platformPart:GetAttribute(ATTR.GROUP_ID) or platformPart.Name
	local optionIndex = platformPart:GetAttribute(ATTR.OPTION_INDEX)
	if typeof(optionIndex) ~= "number" then
		return false, "missing_option_index"
	end

	-- Cek jarak dasar agar tidak bisa dipicu jarak jauh
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - platformPart.Position).Magnitude > (Constants.MAX_INTERACTION_DISTANCE or 30) then
		return false, "too_far"
	end

	local questionId = platformPart:GetAttribute("QuestionId")
	local q = (typeof(questionId) == "string") and QuestionBank.getById(questionId) or nil
	if not q then
		local topic = platformPart:GetAttribute(ATTR.TOPIC)
		local list = topic and QuestionBank.getByTopic(topic) or {}
		q = list[1]
	end
	if not q then
		return false, "question_not_found"
	end

	local isCorrect, status = QuizService.validateAnswer(q, optionIndex)
	if status ~= "ok" then
		return false, status
	end

	local gateId = platformPart:GetAttribute(ATTR.GATE_ID)
	if isCorrect then
		solvedGroups[uid] = solvedGroups[uid] or {}
		solvedGroups[uid][groupId] = true
		flashPlatform(platformPart, Color3.fromRGB(34, 197, 94), 0.9)
		if typeof(gateId) == "string" and gateId ~= "" then
			QuizGateHandler.unlockGate(player, gateId, "platform_correct")
			gateEvent:FireClient(player, gateId, "notice", { message = "Jawaban benar! Gerbang terbuka." })
		end
		return true, "correct"
	else
		flashPlatform(platformPart, Color3.fromRGB(239, 68, 68), 0.9)
		if typeof(gateId) == "string" and gateId ~= "" then
			gateEvent:FireClient(player, gateId, "feedback_wrong", { groupId = groupId, message = "Jawaban belum tepat. Coba pilih platform lain!" })
		end
		-- Konsekuensi opsional yang tidak menyebabkan softlock: teleport ke part ReturnPart
		local wrongAction = platformPart:GetAttribute("WrongAction") or "feedback"
		if wrongAction == "teleport" then
			local returnName = platformPart:GetAttribute("ReturnPartName")
			local returnPart = returnName and platformPart.Parent and platformPart.Parent:FindFirstChild(returnName)
			if returnPart and returnPart:IsA("BasePart") and hrp then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.CFrame = returnPart.CFrame + Vector3.new(0, 4, 0)
			end
		end
		return true, "wrong"
	end
end

function AnswerPlatformHandler.isGroupSolved(player, groupId)
	return player ~= nil and solvedGroups[player.UserId] ~= nil and solvedGroups[player.UserId][groupId] == true
end

function AnswerPlatformHandler.resetGroup(player, groupId)
	if player and solvedGroups[player.UserId] then
		solvedGroups[player.UserId][groupId] = nil
	end
end

local function setupPlatform(part)
	if not part:IsA("BasePart") or connected[part] then return end
	connected[part] = true
	-- Tandai NoSafePoint secara default pada platform jawaban agar tidak jadi titik jebakan FallDetection
	if part:GetAttribute(Constants.ATTRIBUTES.NO_SAFE_POINT) == nil then
		part:SetAttribute(Constants.ATTRIBUTES.NO_SAFE_POINT, true)
	end

	part.Touched:Connect(function(hit)
		local char = hit and hit.Parent
		local player = char and Players:GetPlayerFromCharacter(char)
		if not player then return end
		AnswerPlatformHandler.evaluateChoice(player, part)
	end)
end

function AnswerPlatformHandler.init()
	if initialized then return end
	initialized = true

	CollectionService:GetInstanceAddedSignal(TAG):Connect(setupPlatform)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		connected[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(TAG)) do
		setupPlatform(inst)
	end

	Players.PlayerRemoving:Connect(function(player)
		lastStepAt[player.UserId] = nil
		solvedGroups[player.UserId] = nil
	end)
end

return AnswerPlatformHandler
