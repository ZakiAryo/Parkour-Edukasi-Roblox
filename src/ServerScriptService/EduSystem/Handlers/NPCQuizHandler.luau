-- ServerScriptService.EduSystem.Handlers.NPCQuizHandler
-- Menangani NPC kuis interaktif (tag: NPCQuiz) melalui ProximityPrompt.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local QuizService = require(ServerScriptService.EduSystem.Services.QuizService)

local NPCQuizHandler = {}

local TAG = Constants.TAGS.NPC_QUIZ
local ATTR = Constants.ATTRIBUTES
local MAX_DIST = Constants.MAX_INTERACTION_DISTANCE or 30
local COOLDOWN = 1.0

local initialized = false
local connected = {}        -- [inst] = true
local completedNpcs = {}    -- [userId] = { [npcId] = true }
local lastInteractAt = {}   -- [userId] = os.clock()

local function getPart(inst)
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("Head") or inst:FindFirstChildWhichIsA("BasePart")
	end
	return nil
end

local function isWithinDistance(player, part)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not part then return false end
	return (hrp.Position - part.Position).Magnitude <= MAX_DIST
end

function NPCQuizHandler.tryInteract(player, npcInstance)
	if not player or not player.Parent or not npcInstance then
		return false, "invalid_args"
	end
	local npcId = npcInstance:GetAttribute(ATTR.NPC_ID) or npcInstance.Name
	local part = getPart(npcInstance)
	if not isWithinDistance(player, part) then
		return false, "too_far"
	end

	local uid = player.UserId
	local now = os.clock()
	if lastInteractAt[uid] and (now - lastInteractAt[uid]) < COOLDOWN then
		return false, "cooldown"
	end
	lastInteractAt[uid] = now

	local repeatable = npcInstance:GetAttribute("Repeatable")
	if repeatable == nil then repeatable = true end

	if not repeatable and completedNpcs[uid] and completedNpcs[uid][npcId] then
		return false, "already_completed"
	end

	if QuizService.getSession(player) then
		return false, "session_busy"
	end

	local topic = npcInstance:GetAttribute(ATTR.TOPIC) or "sejarah"
	local levelId = npcInstance:GetAttribute(ATTR.LEVEL_ID)
	local qCount = npcInstance:GetAttribute(ATTR.QUESTION_COUNT) or 3
	local title = npcInstance:GetAttribute("DisplayName") or ("NPC Quiz — " .. tostring(npcId))

	local session, status = QuizService.startSession(player, {
		levelId = levelId,
		topic = topic,
		questionCount = qCount,
		contextId = "npc_" .. tostring(npcId),
		title = title,
		unlockOnPass = false,
		onComplete = function(p, _summary)
			completedNpcs[p.UserId] = completedNpcs[p.UserId] or {}
			completedNpcs[p.UserId][npcId] = true
		end,
	})

	if not session then
		return false, status
	end
	return true, "started"
end

function NPCQuizHandler.resetNpcForPlayer(player, npcId)
	if player and completedNpcs[player.UserId] then
		completedNpcs[player.UserId][npcId] = nil
	end
end

local function setupNpc(inst)
	if connected[inst] then return end
	local part = getPart(inst)
	if not part then return end
	connected[inst] = true

	local prompt = part:FindFirstChild("NPCQuizPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "NPCQuizPrompt"
		prompt.ActionText = "Bicara & Kuis"
		prompt.ObjectText = inst:GetAttribute("DisplayName") or inst.Name
		prompt.MaxActivationDistance = math.min(12, MAX_DIST)
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
	end

	prompt.Triggered:Connect(function(player)
		NPCQuizHandler.tryInteract(player, inst)
	end)
end

function NPCQuizHandler.init()
	if initialized then return end
	initialized = true

	CollectionService:GetInstanceAddedSignal(TAG):Connect(setupNpc)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		connected[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(TAG)) do
		setupNpc(inst)
	end

	Players.PlayerRemoving:Connect(function(player)
		completedNpcs[player.UserId] = nil
		lastInteractAt[player.UserId] = nil
	end)
end

return NPCQuizHandler
