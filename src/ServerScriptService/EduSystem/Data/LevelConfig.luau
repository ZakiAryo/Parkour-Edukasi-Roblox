-- ServerScriptService.EduSystem.Data.LevelConfig
-- Konfigurasi statis Level 1–10 (server-side)
-- Catatan: Tema placeholder lama (Volcano, Ice, Neon City, Desert, Sky Clouds, Jungle) TIDAK digunakan.

local LevelConfig = {}

local DEFAULT_DIFFICULTY_MIX = {
	easy = 0.70,
	medium = 0.25,
	challenge = 0.05,
}

local LEVELS = {
	[1] = {
		id = 1,
		name = "Animal Kingdom",
		subtitle = "Dunia Hewan",
		topic = "hewan",
		workspaceFolder = "Level 1",
		lockedDesign = true,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[2] = {
		id = 2,
		name = "Botanical World",
		subtitle = "Dunia Tumbuhan",
		topic = "tumbuhan",
		workspaceFolder = "Level 2",
		lockedDesign = true,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[3] = {
		id = 3,
		name = "Math Dimension",
		subtitle = "Matematika",
		topic = "matematika",
		workspaceFolder = "Level 3",
		lockedDesign = true,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[4] = {
		id = 4,
		name = "Solar System",
		subtitle = "Tata Surya",
		topic = "tata_surya",
		workspaceFolder = "Level 4",
		lockedDesign = true,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[5] = {
		id = 5,
		name = "History Adventure",
		subtitle = "Sejarah Indonesia dan Dunia",
		topic = "sejarah",
		workspaceFolder = "Level 5",
		lockedDesign = false,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[6] = {
		id = 6,
		name = "Mystery Maze",
		subtitle = "Maze, Logika, Pola, dan Problem Solving",
		topic = "labirin_logika",
		workspaceFolder = "Level 6",
		lockedDesign = false,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[7] = {
		id = 7,
		name = "Physics Lab",
		subtitle = "Gaya, Gravitasi, Energi, Gerak, dan Konsep Fisika",
		topic = "fisika",
		workspaceFolder = "Level 7",
		lockedDesign = false,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[8] = {
		id = 8,
		name = "Clown's Challenge",
		subtitle = "Riddles, Teka-teki, dan Pengetahuan Umum",
		topic = "umum_tekateki",
		workspaceFolder = "Level 8",
		lockedDesign = false,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[9] = {
		id = 9,
		name = "Logic Dimension",
		subtitle = "Logika Tingkat Lanjut, Matematika, dan Strategi",
		topic = "logika_lanjut",
		workspaceFolder = "Level 9",
		lockedDesign = false,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = false,
	},
	[10] = {
		id = 10,
		name = "Ultimate Knowledge",
		subtitle = "Final Exam Gabungan Level 1–9",
		topic = "semua",
		workspaceFolder = "Level 10",
		lockedDesign = false,
		difficultyMix = DEFAULT_DIFFICULTY_MIX,
		isFinalExam = true,
	},
}

function LevelConfig.getLevel(levelId)
	if typeof(levelId) ~= "number" then
		return nil
	end
	return LEVELS[math.floor(levelId)]
end

function LevelConfig.getAllLevels()
	return LEVELS
end

function LevelConfig.getLevelCount()
	return #LEVELS
end

function LevelConfig.getByTopic(topic)
	if typeof(topic) ~= "string" then
		return nil
	end
	for _, info in ipairs(LEVELS) do
		if info.topic == topic then
			return info
		end
	end
	return nil
end

function LevelConfig.validateSchema()
	local errors = {}
	local seenTopics = {}
	for i = 1, #LEVELS do
		local lvl = LEVELS[i]
		if not lvl then
			table.insert(errors, "Level " .. tostring(i) .. " tidak ditemukan")
		else
			if lvl.id ~= i then
				table.insert(errors, "Level id tidak berurutan di indeks " .. tostring(i))
			end
			if typeof(lvl.name) ~= "string" or lvl.name == "" then
				table.insert(errors, "Level " .. tostring(i) .. " nama kosong")
			end
			if typeof(lvl.topic) ~= "string" or lvl.topic == "" then
				table.insert(errors, "Level " .. tostring(i) .. " topic kosong")
			elseif seenTopics[lvl.topic] then
				table.insert(errors, "Topic duplikat: " .. lvl.topic)
			else
				seenTopics[lvl.topic] = true
			end
		end
	end
	return #errors == 0, errors
end

return LevelConfig
