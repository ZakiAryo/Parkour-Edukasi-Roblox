-- ReplicatedStorage.EduSystem.Constants
-- Konstanta bersama client & server untuk EduSystem (tanpa data sensitif/kunci jawaban)

local Constants = {
	-- Nama folder & remote
	SYSTEM_NAME = "EduSystem",
	DATASTORE_NAME = "EduParkour_PlayerData_v1",
	SCHEMA_VERSION = 1,

	-- Tags CollectionService untuk mekanisme (Fase selanjutnya)
	TAGS = {
		CHECKPOINT = "Checkpoint",
		LEVEL_FINISH = "LevelFinish",
		QUIZ_GATE = "QuizGate",
		NPC_QUIZ = "NPCQuiz",
		ANSWER_PLATFORM = "AnswerPlatform",
		DIRECTION_QUIZ = "DirectionQuiz",
		INTERACTIVE_PUZZLE = "InteractivePuzzle",
		FINAL_EXAM_STATION = "FinalExamStation",
		NO_SAFE_POINT = "NoSafePoint",
	},

	-- Atribut standar pada objek Workspace
	ATTRIBUTES = {
		LEVEL_ID = "LevelId",
		CHECKPOINT_ID = "CheckpointId",
		GATE_ID = "GateId",
		NPC_ID = "NpcId",
		GROUP_ID = "GroupId",
		JUNCTION_ID = "JunctionId",
		PUZZLE_ID = "PuzzleId",
		PUZZLE_TYPE = "PuzzleType",
		GOAL_ID = "GoalId",
		EXAM_ID = "ExamId",
		TOPIC = "Topic",
		DIFFICULTY = "Difficulty",
		REQUIRED_CORRECT = "RequiredCorrect",
		QUESTION_COUNT = "QuestionCount",
		OPTION_INDEX = "OptionIndex",
		DIRECTION_KEY = "DirectionKey",
		REWARD_MODE = "RewardMode",
		NO_SAFE_POINT = "NoSafePoint",
	},

	-- Tipe soal yang didukung QuestionBank & QuizService
	QUESTION_TYPES = {
		MULTIPLE_CHOICE = "multiple_choice",
		TRUE_FALSE = "true_false",
		TEXT_INPUT = "text_input",
		LOGIC_PUZZLE = "logic_puzzle",
	},

	-- Pembagian tingkat kesulitan (70% easy, 25% medium, 5% challenge)
	DIFFICULTIES = {
		EASY = "easy",
		MEDIUM = "medium",
		CHALLENGE = "challenge",
	},

	DEFAULT_DIFFICULTY_MIX = {
		easy = 0.70,
		medium = 0.25,
		challenge = 0.05,
	},

	-- Konfigurasi DataStore & keamanan
	DATASTORE_MAX_RETRIES = 3,
	DATASTORE_RETRY_BASE_DELAY = 1.0, -- detik (exponential backoff)
	AUTOSAVE_INTERVAL = 120,          -- detik

	-- Batas keamanan umum (digunakan oleh handler di fase berikutnya)
	SUBMIT_COOLDOWN = 0.5,
	MAX_TEXT_ANSWER_LENGTH = 120,
	MAX_INTERACTION_DISTANCE = 30,

	-- Batas level
	MIN_LEVEL = 1,
	MAX_LEVEL = 10,
}

return Constants
