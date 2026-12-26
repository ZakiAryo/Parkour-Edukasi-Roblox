-- ServerScriptService.EduSystem.Handlers.DirectionQuizHandler
-- Menangani pemilihan arah/jalur (tag: DirectionQuiz) tanpa menyebabkan softlock.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local QuizGateHandler = require(ServerScriptService.EduSystem.Handlers.QuizGateHandler)

local gateEvent = ReplicatedStorage.EduSystem.Remotes:WaitForChild("GateStateChanged")

local DirectionQuizHandler = {}

local TAG = Constants.TAGS.DIRECTION_QUIZ
local ATTR = Constants.ATTRIBUTES
local COOLDOWN = 1.0

local initialized = false
local connected = {}        -- [part] = true
local lastChooseAt = {}     -- [userId] = os.clock()
local solvedJunctions = {}  -- [userId] = { [junctionId] = true }

function DirectionQuizHandler.evaluateDirection(player, zonePart)
	if not player or not player.Parent or not zonePart then
		return false, "invalid_args"
	end

	local uid = player.UserId
	local now = os.clock()
	if lastChooseAt[uid] and (now - lastChooseAt[uid]) < COOLDOWN then
		return false, "cooldown"
	end
	lastChooseAt[uid] = now

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - zonePart.Position).Magnitude > (Constants.MAX_INTERACTION_DISTANCE or 30) then
		return false, "too_far"
	end

	local junctionId = zonePart:GetAttribute(ATTR.JUNCTION_ID) or zonePart.Name
	local directionKey = zonePart:GetAttribute(ATTR.DIRECTION_KEY)
	local correctDirection = zonePart:GetAttribute("CorrectDirection")
	local gateId = zonePart:GetAttribute(ATTR.GATE_ID)

	if typeof(directionKey) ~= "string" or typeof(correctDirection) ~= "string" then
		return false, "missing_direction_config"
	end

	local isCorrect = (string.upper(directionKey) == string.upper(correctDirection))
	if isCorrect then
		solvedJunctions[uid] = solvedJunctions[uid] or {}
		solvedJunctions[uid][junctionId] = true
		if typeof(gateId) == "string" and gateId ~= "" then
			QuizGateHandler.unlockGate(player, gateId, "direction_correct")
			gateEvent:FireClient(player, gateId, "notice", { message = "Jalur benar! Gerbang terbuka." })
		end
		return true, "correct"
	else
		if typeof(gateId) == "string" and gateId ~= "" then
			gateEvent:FireClient(player, gateId, "feedback_wrong", { junctionId = junctionId, message = "Jalur salah! Kamu dikembalikan ke titik aman. Coba arah lain." })
		end
		-- Cegah softlock: kembalikan ke ReturnPart jika dikonfigurasi
		local returnName = zonePart:GetAttribute("ReturnPartName")
		local returnPart = returnName and zonePart.Parent and zonePart.Parent:FindFirstChild(returnName)
		if returnPart and returnPart:IsA("BasePart") and hrp then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = returnPart.CFrame + Vector3.new(0, 4, 0)
		end
		return true, "wrong"
	end
end

function DirectionQuizHandler.resetJunction(player, junctionId)
	if player and solvedJunctions[player.UserId] then
		solvedJunctions[player.UserId][junctionId] = nil
	end
end

local function setupZone(part)
	if not part:IsA("BasePart") or connected[part] then return end
	connected[part] = true

	part.Touched:Connect(function(hit)
		local char = hit and hit.Parent
		local player = char and Players:GetPlayerFromCharacter(char)
		if not player then return end
		DirectionQuizHandler.evaluateDirection(player, part)
	end)
end

function DirectionQuizHandler.init()
	if initialized then return end
	initialized = true

	CollectionService:GetInstanceAddedSignal(TAG):Connect(setupZone)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		connected[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(TAG)) do
		setupZone(inst)
	end

	Players.PlayerRemoving:Connect(function(player)
		lastChooseAt[player.UserId] = nil
		solvedJunctions[player.UserId] = nil
	end)
end

return DirectionQuizHandler
