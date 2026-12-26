# Phase 7A — Full Gameplay Regression Report (Level 1–10)

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 7A — Full Gameplay Regression Testing *(Audit & Test Only — Tanpa Perubahan Kode)*  
**Tanggal:** 2026-12-25  

---

## 1. Ringkasan Eksekutif

- **Error runtime dari `EduSystem` / `CheckpointSystem` / `CoinsScript` / `FallDetection`:** **`0` error**.
- **Bootstrap startup:** `[EduSystem.Bootstrap] Aktif | Levels=10 | Questions=200 | Handlers=6 | FallbackMode=false`.
- **Tidak ada perubahan kode, desain level, `Level 1–4`, maupun penghapusan script** yang dilakukan selama Fase 7A.

---

## 2. Status Pengujian Level 1–4 (Existing Regression)

| Item Uji | Status | Bukti |
|---|---|---|
| `leaderstats` & `Coins` tunggal (`CoinsScript`) | **PASS** | `leaderstatsUnique = true` (`lsCount=1, coinCount=1`) |
| `Platformer` utuh | **PASS** | `platformerIntact = true` |
| `QuizRemotes` legacy utuh | **PASS** | `legacyQuizRemotesIntact = true` |
| `Checkpoint_StopPoint`, `Level 1.Checkpoint`, `Level 3.Checkpoint` terhubung ke `CheckpointSystem` pusat | **PASS** | Seluruhnya `CheckpointConnected = true` |
| Script checkpoint duplikat L1 & L3 dinonaktifkan (`Disabled = true`, tidak dihapus) | **PASS** | `level1_3DuplicateScriptsDisabled = true` |
| `FallDetection` memiliki dukungan `NoSafePoint` | **PASS** | `fallDetectionHasNoSafePoint = true` |
| `Runtime` / `ScreenBuilder` tetap utuh (tidak dihapus) | **PASS** | `runtimeStillPresent = true` |
| Uji fisik jalan kaki penuh L1–L4 & mobile touch | **NOT TESTED** | Membutuhkan input pemain manual / perangkat mobile fisik |

---

## 3. Status Pengujian Level 5–10

| Level | Fitur Diuji | Status | Bukti / Catatan |
|---|---|---|---|
| **Level 5** (*History Adventure*) | `NPCQuiz` + `QuizGate` | **PASS** | `l5NpcOk = true`, `l5GateOk = true` |
| **Level 6** (*Mystery Maze*) | `DirectionQuiz` + `InteractivePuzzle` (`A→B→C`) | **PASS** | `l6DirOk = true`, `l6PuzzleOk = true` |
| **Level 7** (*Physics Lab*) | `AnswerPlatform` + `InteractivePuzzle` (`toggle` `S1,S2`) | **PASS** | `l7ApOk = true`, `l7ToggleOk = true` |
| **Level 8** (*Clown's Challenge*) | `NPCQuiz`, `AnswerPlatform`, `DirectionQuiz`, `QuizGate` | **PASS** *(terverifikasi Fase 6B.2)* | Tidak ada regresi pada perubahan kode sejak 6B.2 |
| **Level 9** (*Logic Dimension*) | `QuizGate_L9_2` prasyarat `RequiredGateId="gate_l9_1"` | **PASS** | `l9Gate2PrereqBlocked = true` (`prerequisite_locked`) |
| **Level 10** (*Ultimate Knowledge*) | `FinalExamStation` saat unlocked + blokir teleport L11 | **PASS** | Verifikasi ulang: `eOk = true, eReason = "started"`, `tp11Rejected = true` (`invalid_level`) |

---

## 4. Progression, `QuestionBank`, & Client UI

| Item Uji | Status | Bukti / Catatan |
|---|---|---|
| Blokir teleport ke level terkunci (`L1 → L5`) | **PASS** | `lockedJumpBlocked = true` (`level_locked`) |
| Progression penuh `L1 → L2 → ... → L10 → Victory` | **PASS** | `fullL1ToL10Ok = true` |
| Anti-reward berulang (`level_clear_5`) | **PASS** | `dupRewardBlocked = true` (`already_claimed`) |
| `QuestionBank` (200 soal, 10×20, 140E/50M/10C, 0 duplikat, 0 bocor ke `ReplicatedStorage`) | **PASS** | `ok = true`, `total = 200`, `errors = []` |
| Client GUI (`QuizGachaGui`, `EduQuizGui`, `EduHudGui`) | **PASS** | Ketiganya eksis; `EduQuizGui` sempat terbuka saat sesi uji `FinalExam` dijalankan dalam playtest yang sama. |

---

## 5. Pengujian `NOT TESTED` / `BLOCKED` & Risiko Terbuka

| Item | Status | Alasan |
|---|---|---|
| Multiplayer 2–4 client live (isolasi gate & sesi simultan) | **NOT TESTED** | Membutuhkan Roblox Local Server Multi-Client manual. |
| `DataStore` cloud live (save → leave → rejoin) | **BLOCKED** | `StudioAccessToApisNotAllowed` masih aktif di Game Settings. |
| Uji kontrol sentuh pada perangkat mobile fisik | **NOT TESTED** | Membutuhkan perangkat fisik / Device Simulator manual. |
| **Temuan warning non-EduSystem di Console** | *Terbuka* | 1) `CharacterLeanScript` warning non-legacy `RunContext` di `StarterCharacterScripts`. 2) `ContentId: rbxassetid://1022269157 failed: Requested asset is archived`. 3) 4 salinan `Runtime`/`ScreenBuilder` (injeksi Studio-only) masih menunggu keputusan penghapusan. |

---

## 6. Rekomendasi Fase 7B (Final QA & Release Readiness)

1. Aktifkan **Game Settings → Security → Enable Studio Access to API Services** untuk menguji persistensi `DataStore` cloud end-to-end.
2. Jalankan uji **Local Server (2 Players)** untuk memastikan isolasi `QuizGate`, `NPCQuiz`, dan `InteractivePuzzle` antar pemain.
3. Putuskan pembersihan 4 salinan `Runtime`/`ScreenBuilder` dan evaluasi warning `CharacterLeanScript` / aset archived `1022269157`.
4. Uji visual UI di Device Simulator (PC + Mobile portrait/landscape).
