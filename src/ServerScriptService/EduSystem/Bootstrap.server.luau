-- ServerScriptService.EduSystem.Bootstrap
-- Entry point inisialisasi EduSystem (Fase 1 + Fase 2 + Fase 3 + Fase 4).

local ServerScriptService = game:GetService("ServerScriptService")

local EduSystem = ServerScriptService:WaitForChild("EduSystem")
local DataFolder = EduSystem:WaitForChild("Data")
local ServicesFolder = EduSystem:WaitForChild("Services")
local HandlersFolder = EduSystem:WaitForChild("Handlers")

local LevelConfig = require(DataFolder:WaitForChild("LevelConfig"))
local QuestionBank = require(DataFolder:WaitForChild("QuestionBank"))
local PlayerDataService = require(ServicesFolder:WaitForChild("PlayerDataService"))
local QuizService = require(ServicesFolder:WaitForChild("QuizService"))
local LevelService = require(ServicesFolder:WaitForChild("LevelService"))

local QuizGateHandler = require(HandlersFolder:WaitForChild("QuizGateHandler"))
local NPCQuizHandler = require(HandlersFolder:WaitForChild("NPCQuizHandler"))
local AnswerPlatformHandler = require(HandlersFolder:WaitForChild("AnswerPlatformHandler"))
local DirectionQuizHandler = require(HandlersFolder:WaitForChild("DirectionQuizHandler"))
local InteractivePuzzleHandler = require(HandlersFolder:WaitForChild("InteractivePuzzleHandler"))
local FinalExamHandler = require(HandlersFolder:WaitForChild("FinalExamHandler"))
local ObstacleController = require(HandlersFolder:WaitForChild("ObstacleController"))

-- 1. Validasi schema LevelConfig
local levelOk, levelErrors = LevelConfig.validateSchema()
if not levelOk then
	warn("[EduSystem.Bootstrap] LevelConfig schema error:")
	for _, err in ipairs(levelErrors) do
		warn("  - " .. err)
	end
end

-- 2. Validasi schema QuestionBank
local qbOk, qbErrors = QuestionBank.validateSchema()
if not qbOk then
	warn("[EduSystem.Bootstrap] QuestionBank schema error:")
	for _, err in ipairs(qbErrors) do
		warn("  - " .. err)
	end
end

-- 3. Inisialisasi services inti
PlayerDataService.init()
QuizService.init()
LevelService.init()

-- 4. Hubungkan hasil selesai sesi QuizService ke LevelService + RewardService
QuizService.onSessionComplete(function(player, summary)
	LevelService.handleQuizSessionComplete(player, summary)
end)

-- 5. Inisialisasi 6 mekanisme handler (CollectionService tag-based)
QuizGateHandler.init()
NPCQuizHandler.init()
AnswerPlatformHandler.init()
DirectionQuizHandler.init()
InteractivePuzzleHandler.init()
FinalExamHandler.init()
ObstacleController.init()

print(string.format(
	"[EduSystem.Bootstrap] Aktif | Levels=%d | Questions=%d | Handlers=6 | FallbackMode=%s",
	LevelConfig.getLevelCount(),
	QuestionBank.getCount(),
	tostring(PlayerDataService.isUsingFallback())
))
