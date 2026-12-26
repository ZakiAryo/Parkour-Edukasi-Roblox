# Phase 6B.2 Implementation Report — Quiz Mechanisms, Checkpoint & Level Progression

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 6B.2 — Integrasi Mekanisme Kuis, Checkpoint & Progression (Level 5–10)  
**Tanggal:** 2026-12-25  

---

## 1. Objek & Tag `CollectionService` yang Dipasang (Level 5–10)

| Level | Tag & Objek Dibuat/Ditag | Referensi Valid |
|---|---|---|
| **Level 5** (*History Adventure*) | `NPCQuiz`: `NPC_Sejarah_Guide` (`npc_l5_guide`, `Topic="sejarah"`, `QuestionCount=2`)<br>`QuizGate`: `QuizGate_L5_Era` (`gate_l5_era`, `Topic="sejarah"`, `QuestionCount=1`)<br>`Checkpoint`: `Checkpoint_L5_Mid` • `LevelFinish`: `End` (`LevelId=5`) | `sejarah` (`hist_001..003`) |
| **Level 6** (*Mystery Maze*) | `DirectionQuiz`: `DirZone_L6_L`, `DirZone_L6_R` (`CorrectDirection="R"`, `ReturnPartName="DirReturn_L6"`)<br>`InteractivePuzzle`: `PuzzleBtn_L6_A/B/C` (`sequence`, `Solution="A,B,C"`, `ResetOnWrong=true`)<br>`QuizGate`: `QuizGate_L6_Maze` (`gate_l6_maze`)<br>`Checkpoint`: `Checkpoint_L6_Mid` • `LevelFinish`: `End` (`LevelId=6`) | `labirin_logika` (`maze_001..002`) |
| **Level 7** (*Physics Lab*) | `AnswerPlatform`: `AnswerPlat_L7_1..4` (`QuestionId="phys_001"`, `NoSafePoint=true`)<br>`InteractivePuzzle`: `Toggle_L7_S1/S2` (`toggle`, `Solution="S1,S2"`)<br>`QuizGate`: `QuizGate_L7_Lab` (`gate_l7_lab`)<br>`Checkpoint`: `Checkpoint_L7_Mid` • `LevelFinish`: `End` (`LevelId=7`) | `phys_001` (opsi 2: Gravitasi) |
| **Level 8** (*Clown's Challenge*) | `NPCQuiz`: `NPC_Clown_Riddle` (`npc_l8_clown`, `Topic="umum_tekateki"`, `QuestionCount=2`)<br>`AnswerPlatform`: `AnswerPlat_L8_1..4` (`QuestionId="clown_001"`, `NoSafePoint=true`)<br>`DirectionQuiz`: `DirZone_L8_L` (`CorrectDirection="L"`)<br>`QuizGate`: `QuizGate_L8_Stage` (`gate_l8_stage`)<br>`Checkpoint`: `Checkpoint_L8_Mid` • `LevelFinish`: `End` (`LevelId=8`) | `clown_001` (opsi 2: Jam dinding) |
| **Level 9** (*Logic Dimension*) | `InteractivePuzzle`: `PuzzleBtn_L9_1/2/3` (`sequence`, `Solution="1,2,3"`, `ResetOnWrong=true`)<br>`QuizGate` beruntun: `QuizGate_L9_1` (`gate_l9_1`) & `QuizGate_L9_2` (`gate_l9_2`)<br>`Checkpoint`: `Checkpoint_L9_Mid` • `LevelFinish`: `End` (`LevelId=9`) | `logika_lanjut` (`logic_001..002`) |
| **Level 10** (*Ultimate Knowledge*) | `FinalExamStation`: `FinalExamStation_L10` (`ExamId="final_exam_l10"`, `QuestionCount=10`, `PassPercent=70`)<br>`QuizGate`: `QuizGate_L10_Victory` (`gate_l10_victory`)<br>`Checkpoint`: `Checkpoint_L10_Mid`, `Checkpoint_L10_PreExam` • `LevelFinish`: `End` (`LevelId=10`) | `topic="semua"` (saat ini 13 soal L5–L9) |

**Total Tag Terdeteksi Saat Live Playtest:** `Checkpoint=7`, `LevelFinish=6`, `QuizGate=7`, `NPCQuiz=2`, `AnswerPlatform=8`, `DirectionQuiz=3`, `InteractivePuzzle=8`, `FinalExamStation=1`.

---

## 2. Perubahan Script Minimal & Terarah

| File | Perubahan | Alasan Teknis |
|---|---|---|
| `ServerScriptService.EduSystem.Services.LevelService` | Menambahkan helper `teleportToLevel(player, targetLevelId)` + listener `CollectionService` untuk tag **`LevelFinish`** (cooldown 2s, memanggil `completeLevel`, lalu auto-teleport ke `Start` level berikutnya). | Level 5–10 terpisah gap 40 studs, sehingga perpindahan antar-level wajib tervalidasi server via `LevelService`. |
| `ServerScriptService.EduSystem.Handlers.FinalExamHandler` | Menambahkan guard `if not LevelService.isLevelUnlocked(player, 10) then return false, "level_10_locked" end`. | Mencegah pemain mengaktifkan Final Exam sebelum Level 10 terbuka secara sah. |

**Tidak diubah:** `Level 1–4`, `Workspace.Finish`, `CheckpointSystem`, `QuizService`, `RewardService`, `CoinsScript`, `QuizGachaSystem`, `QuizGachaClient`, `Platformer`, `FallDetection`, `Runtime`, `ScreenBuilder`.

---

## 3. Audit & Rencana `QuestionBank` (Belum Diisi Massal)

- **Saat ini:** 13 soal awal (L5–L9), seluruh referensi `QuestionId` pada `AnswerPlatform` (`phys_001`, `clown_001`) terverifikasi valid.
- **Belum tersedia (target tahap konten):** topik Level 1–4 (`hewan`, `tumbuhan`, `matematika`, `tata_surya`) agar `FinalExam` (`topic="semua"`) mencakup penuh materi Level 1–9.
- **Target distribusi:** **70% Easy / 25% Medium / 5% Challenge**, Bahasa Indonesia sederhana, 4 opsi masuk akal (MC), wajib `hint` + `explanation`.

---

## 4. Hasil Pengujian (Live Playtest — 1 Client)

| # | Skenario | Status | Bukti |
|---|---|---|---|
| 1 | `Bootstrap` + 6 handler aktif | **Lulus** | `[EduSystem.Bootstrap] Aktif \| Levels=10 \| Questions=13 \| Handlers=6 \| FallbackMode=false` |
| 2 | Seluruh Checkpoint L5–L10 terhubung ke `CheckpointSystem` pusat | **Lulus** | `cpConnected` L5–L10 seluruhnya `true` |
| 3 | `FinalExam` ditolak saat Level 10 terkunci | **Lulus** | `level_10_locked` |
| 4 | `Teleport` ke level terkunci ditolak | **Lulus** | `level_locked` |
| 5 | `NPCQuiz` Level 5 | **Lulus** | `npc5Started = true` |
| 6 | `QuizGate` Level 5 (start → jawab benar → buka) | **Lulus** | `started = true`, `opened = true` |
| 7 | `AnswerPlatform` Level 7 (salah & benar) | **Lulus** | `wrong = "wrong"`, `right = "correct"` |
| 8 | `DirectionQuiz` Level 6 (salah & benar) | **Lulus** | `wrong = "wrong"`, `right = "correct"` |
| 9 | `InteractivePuzzle` Level 6 (urutan A→B→C) | **Lulus** | `A="step_ok"`, `B="step_ok"`, `C="solved"` |
| 10 | `Level 5` selesai → unlock `Level 6`, anti-reward ganda, teleport ke L6 | **Lulus** | `unlockedLevel=6`, `already_claimed`, `tp6Ok=true` |
| 11 | `FinalExam` diizinkan saat Level 10 terbuka | **Lulus** | `finalExamAllowedWhenUnlocked = true` |
| 12 | **Multiplayer 2+ client live & DataStore cloud live** | *Belum diuji* | Masuk **Fase 7 — QA**. |

---

## 5. Masalah Terbuka & Rencana Tahap Selanjutnya

1. **Pengisian `QuestionBank` lengkap (Fase Konten):** tambahkan topik `hewan`, `tumbuhan`, `matematika`, `tata_surya`, serta perluas L5–L9 dengan rasio 70/25/5 termasuk soal `challenge`.
2. **Fase 7 (QA Final):** uji multiplayer 2–4 client live, DataStore cloud live (`Enable Studio Access to API Services`), dan uji visual perangkat mobile.
3. **Keputusan pembersihan `Runtime`/`ScreenBuilder`:** masih menunggu instruksi eksplisit user.
