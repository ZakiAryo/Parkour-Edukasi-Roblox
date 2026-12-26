-- ServerScriptService.EduSystem.Handlers.InteractivePuzzleHandler
-- Menangani puzzle urutan/toggle multi-objek (tag: InteractivePuzzle) dengan validasi server & reset.
-- Menggunakan RemoteEvent existing: ReplicatedStorage.EduSystem.Remotes.PuzzleAction.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Constants = require(ReplicatedStorage.EduSystem.Constants)
local QuizGateHandler = require(ServerScriptService.EduSystem.Handlers.QuizGateHandler)

local puzzleRemote = ReplicatedStorage.EduSystem.Remotes:WaitForChild("PuzzleAction")
local gateEvent = ReplicatedStorage.EduSystem.Remotes:WaitForChild("GateStateChanged")

local InteractivePuzzleHandler = {}

local TAG = Constants.TAGS.INTERACTIVE_PUZZLE
local ATTR = Constants.ATTRIBUTES
local COOLDOWN = 0.35

local initialized = false
local connected = {}        -- [inst] = true
local puzzleObjects = {}    -- [puzzleId] = { parts = { [stepKey] = BasePart }, config = {...} }
local playerStates = {}     -- [userId] = { [puzzleId] = { steps = {}, toggles = {}, solved = bool } }
local lastActionAt = {}     -- [userId] = os.clock()

local function parseSolution(csv)
	local list = {}
	if typeof(csv) ~= "string" then return list end
	for token in string.gmatch(csv, "[^,%s]+") do
		table.insert(list, string.upper(token))
	end
	return list
end

local function getOrCreateState(userId, puzzleId)
	playerStates[userId] = playerStates[userId] or {}
	local st = playerStates[userId][puzzleId]
	if not st then
		st = { steps = {}, toggles = {}, solved = false }
		playerStates[userId][puzzleId] = st
	end
	return st
end

function InteractivePuzzleHandler.resetPuzzle(player, puzzleId)
	if not player or typeof(puzzleId) ~= "string" then return false end
	local map = playerStates[player.UserId]
	if map and map[puzzleId] then
		map[puzzleId] = { steps = {}, toggles = {}, solved = false }
	end
	return true
end

function InteractivePuzzleHandler.getState(player, puzzleId)
	if not player or typeof(puzzleId) ~= "string" then return nil end
	local map = playerStates[player.UserId]
	return map and map[puzzleId] or nil
end

function InteractivePuzzleHandler.submitStep(player, puzzleId, stepKey)
	if not player or not player.Parent or typeof(puzzleId) ~= "string" or typeof(stepKey) ~= "string" then
		return false, "invalid_args"
	end

	local uid = player.UserId
	local now = os.clock()
	if lastActionAt[uid] and (now - lastActionAt[uid]) < COOLDOWN then
		return false, "rate_limited"
	end
	lastActionAt[uid] = now

	local pData = puzzleObjects[puzzleId]
	if not pData then
		return false, "puzzle_not_found"
	end

	local key = string.upper(stepKey)
	local part = pData.parts[key]
	if not part then
		return false, "invalid_step"
	end

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - part.Position).Magnitude > (Constants.MAX_INTERACTION_DISTANCE or 30) then
		return false, "too_far"
	end

	local state = getOrCreateState(uid, puzzleId)
	if state.solved then
		if pData.config.gateId ~= "" then
			gateEvent:FireClient(player, pData.config.gateId, "notice", { message = "Puzzle sudah selesai! Gerbang sudah terbuka." })
		end
		return true, "already_solved"
	end

	local cfg = pData.config
	local solution = cfg.solution
	if #solution == 0 then
		return false, "empty_solution"
	end

	if cfg.puzzleType == "toggle" then
		state.toggles[key] = not state.toggles[key]
		-- Cek apakah seluruh kunci solusi aktif dan tidak ada kunci lain aktif
		local required = {}
		for _, k in ipairs(solution) do required[k] = true end
		local matched = true
		for k in pairs(required) do
			if not state.toggles[k] then matched = false; break end
		end
		if matched then
			for k, active in pairs(state.toggles) do
				if active and not required[k] then matched = false; break end
			end
		end
		local activeCount = 0
		for _, k in ipairs(solution) do
			if state.toggles[k] then activeCount += 1 end
		end
		if matched then
			state.solved = true
			if cfg.gateId ~= "" then
				QuizGateHandler.unlockGate(player, cfg.gateId, "puzzle_solved")
				gateEvent:FireClient(player, cfg.gateId, "notice", {
					message = string.format("%d/%d selesai! Gerbang terbuka.", #solution, #solution),
				})
			end
			return true, "solved"
		end
		if cfg.gateId ~= "" then
			local statusTxt = state.toggles[key] and "aktif" or "nonaktif"
			gateEvent:FireClient(player, cfg.gateId, "notice", {
				message = string.format("Saklar %s %s (%d/%d aktif).", key, statusTxt, activeCount, #solution),
			})
		end
		return true, "toggled"
	else
		-- Mode "sequence" (default)
		local expected = solution[#state.steps + 1]
		if key == expected then
			table.insert(state.steps, key)
			if #state.steps >= #solution then
				state.solved = true
				if cfg.gateId ~= "" then
					QuizGateHandler.unlockGate(player, cfg.gateId, "puzzle_solved")
					gateEvent:FireClient(player, cfg.gateId, "notice", {
						message = string.format("%d/%d selesai! Gerbang terbuka.", #solution, #solution),
					})
				end
				return true, "solved"
			end
			if cfg.gateId ~= "" then
				gateEvent:FireClient(player, cfg.gateId, "notice", {
					message = string.format("Benar! %d/%d tombol benar.", #state.steps, #solution),
				})
			end
			return true, "step_ok"
		else
			if cfg.resetOnWrong then
				state.steps = {}
			end
			if cfg.gateId ~= "" then
				gateEvent:FireClient(player, cfg.gateId, "feedback_wrong", {
					puzzleId = puzzleId,
					message = "Urutan salah! Coba ulangi dari awal (" .. table.concat(solution, " → ") .. ").",
				})
			end
			return true, "wrong_step"
		end
	end
end

local function setupPuzzlePart(inst)
	if connected[inst] then return end
	local part = inst:IsA("BasePart") and inst or (inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")))
	if not part then return end

	local puzzleId = inst:GetAttribute(ATTR.PUZZLE_ID)
	local stepKey = inst:GetAttribute("StepKey")
	if typeof(puzzleId) ~= "string" or puzzleId == "" or typeof(stepKey) ~= "string" or stepKey == "" then
		return
	end
	connected[inst] = true

	if not puzzleObjects[puzzleId] then
		puzzleObjects[puzzleId] = {
			parts = {},
			config = {
				puzzleType = inst:GetAttribute(ATTR.PUZZLE_TYPE) or "sequence",
				solution = parseSolution(inst:GetAttribute("Solution") or ""),
				gateId = inst:GetAttribute(ATTR.GATE_ID) or "",
				resetOnWrong = (inst:GetAttribute("ResetOnWrong") ~= false),
			},
		}
	end
	puzzleObjects[puzzleId].parts[string.upper(stepKey)] = part

	local prompt = part:FindFirstChild("PuzzlePrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PuzzlePrompt"
		prompt.ActionText = "Aktifkan (" .. tostring(stepKey) .. ")"
		prompt.ObjectText = inst:GetAttribute("DisplayName") or "Puzzle Interaktif"
		prompt.MaxActivationDistance = math.min(12, Constants.MAX_INTERACTION_DISTANCE or 30)
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
	end
	prompt.Triggered:Connect(function(player)
		InteractivePuzzleHandler.submitStep(player, puzzleId, stepKey)
	end)
end

function InteractivePuzzleHandler.init()
	if initialized then return end
	initialized = true

	CollectionService:GetInstanceAddedSignal(TAG):Connect(setupPuzzlePart)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		connected[inst] = nil
	end)
	for _, inst in ipairs(CollectionService:GetTagged(TAG)) do
		setupPuzzlePart(inst)
	end

	-- Gunakan RemoteEvent existing PuzzleAction (tanpa membuat remote duplikat)
	puzzleRemote.OnServerEvent:Connect(function(player, action, puzzleId, stepKey)
		if typeof(action) ~= "string" or typeof(puzzleId) ~= "string" then
			return
		end
		if action == "step" and typeof(stepKey) == "string" then
			InteractivePuzzleHandler.submitStep(player, puzzleId, stepKey)
		elseif action == "reset" then
			InteractivePuzzleHandler.resetPuzzle(player, puzzleId)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		playerStates[player.UserId] = nil
		lastActionAt[player.UserId] = nil
	end)
end

return InteractivePuzzleHandler
