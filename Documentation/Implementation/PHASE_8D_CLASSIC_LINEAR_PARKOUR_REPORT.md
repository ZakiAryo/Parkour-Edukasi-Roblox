# Phase 8D — Classic Linear Parkour World Report

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Emergency Redesign — Classic Linear Roblox Obby / Parkour  
**Tanggal:** 2026-12-26  

---

## 1. Pembatalan Konsep Floating Islands

- **`Workspace.FloatingIslands` (`12` model: `Island_Level1..10`, `CentralHub`, `AmbientFloatingRocks`):** diaudit memiliki **`0` script** dan **`0` tag gameplay** — dihapus bersih.
- **`Workspace.Terrain.Clouds`:** dihapus.
- **Tidak ada objek gameplay, script, checkpoint, atau `Workspace.Finish` yang dihapus.**

---

## 2. Tata Letak Linear Baru (`X = -173.2`, Arah `−Z`)

| Level | Parts | Delta (`X, Y, Z`) | AABB Baru (`minZ .. maxZ`) | Transisi |
|---|---:|---|---|---|
| **Level 1–4** | — | *(Tidak diubah)* | `Level 4.End Z = -1.2` | `Bridge_L4_L5` |
| **Level 5** | 56 | `(326.8, 0.0, 113.8)` | `-208.2 .. -16.2` | `Bridge_L5_L6` |
| **Level 6** | 32 | `(216.8, 0.0, -86.2)` | `-304.9 .. -216.2` | `Bridge_L6_L7` |
| **Level 7** | 28 | `(106.8, 0.0, -182.9)` | `-401.6 .. -312.9` | `Bridge_L7_Fin` |
| **`Workspace.Finish`** | 1 | *(Tidak diubah)* | `-421.2 .. -405.2` | `Bridge_Fin_L8` |
| **Level 8** | 30 | `(326.8, 0.0, -49.2)` | `-517.9 .. -429.2` | `Bridge_L8_L9` |
| **Level 9** | 27 | `(216.8, 0.0, -145.9)` | `-614.6 .. -525.9` | `Bridge_L9_L10` |
| **Level 10** | 35 | `(106.8, 0.0, -242.6)` | `-769.6 .. -622.6` | *(Victory / End)* |

- **Overlap antar-level & `Workspace.Finish`:** **`0` (`overlaps = []`)**.
- **`Workspace.TransitionBridges`:** **`7` jembatan penghubung** (`Anchored = true`, `CanCollide = true`) menyambungkan seluruh jalur tanpa ruang kosong ekstrem.
- **Perubahan script:** **0** (seluruh `LevelService`, `CheckpointSystem`, `FallDetection`, `Platformer`, `QuizService`, `RewardService`, `CoinsScript`, `QuizGachaSystem`, `QuizGachaClient`, `EduHUD`, `QuestionBank` 200 soal, `DataStore` schema, dan `QuizRemotes` tetap utuh).

---

## 3. Hasil Pengujian (Live Playtest — 1 Client)

| Item Uji | Status | Bukti |
|---|---|---|
| `FloatingIslands` & `Clouds` terhapus | **PASS** | `floatingIslandsRemoved = true`, `cloudsRemoved = true` |
| 7 jembatan transisi terpasang | **PASS** | `transitionBridges = 7` |
| Progression `L1 → L10 → Victory` & blokir L11 | **PASS** | `fullProgressionOk = true`, `tp11Blocked = true` |
| Mekanisme kuis (`NPCQuiz`, `QuizGate`, `AnswerPlatform`, `DirectionQuiz`, `FinalExam`) | **PASS** | `npcOk`, `gateOk`, `apOk`, `dirOk`, `examOk` seluruhnya `true` |
| Seluruh checkpoint L5–L10 terhubung | **PASS** | `allCheckpointsConnected = true` |
| `QuestionBank` (`200` soal) & `Workspace.Finish` | **PASS** | `questionBankCount = 200`, `finishUntouched = true` |
| Screenshot Global Overview & Level 5–10 Linear | **PASS** | Jalur obby linear panjang menyambung jelas dalam 1 garis |
| Multiplayer 2+ client live & DataStore cloud live | **NOT TESTED / BLOCKED** | Sesuai kondisi Studio sebelumnya (`StudioAccessToApisNotAllowed`). |
