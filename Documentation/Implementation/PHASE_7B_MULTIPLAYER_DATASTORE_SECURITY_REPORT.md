# Phase 7B — Multiplayer, DataStore & Security Testing Report

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 7B — Audit & Pengujian Multiplayer, DataStore, dan Keamanan Server  
**Tanggal:** 2026-12-25  
**Client Live yang Digunakan:** **1 client** *(lingkungan MCP tidak menyediakan launcher multi-client Local Server; tidak diklaim sebagai live multiplayer)*  

---

## 1. Status Pengujian Multiplayer (Live 2–4 Client)

| Test Case | Status | Catatan Jujur |
|---|---|---|
| **Test A — Player Isolation (2+ client live)** | **NOT TESTED** | Membutuhkan Roblox Studio **Start Server (2–4 Players)**. Pada level kode server (1 client + `MockPlayerB`), tabel `sessionData`, `activeSessions`, `unlockedLevel`, dan `xp` terverifikasi terpisah (`playerADataAndMockBIndependent = true`). |
| **Test B — Checkpoint Isolation (2+ client live)** | **NOT TESTED** | Kode `CheckpointSystem` memakai map `[player]` dan membersihkan koneksi saat `PlayerRemoving`. |
| **Test C — Quiz Session Isolation (2+ client live)** | **NOT TESTED** | Kode `QuizService` memakai map `[userId]` dengan GUID `sessionId` unik. |
| **Test D — Reward Isolation (2+ client live)** | **NOT TESTED** | Kode `RewardService` memakai `awardedSessions[sessionId]` & `data.claimedRewards[key]`. |
| **Test E — Progression Isolation (2+ client live)** | **NOT TESTED** | Kode `LevelService` memvalidasi per `player`. |

---

## 2. Status Pengujian DataStore (`PlayerDataService`)

- **Audit Kode:** **PASS** — seluruh pola keamanan terverifikasi ada di `PlayerDataService`: `pcall`, retry exponential backoff (`2^(attempt-1)`), `AUTOSAVE_INTERVAL = 120`, `BindToClose`, `PlayerRemoving`, `in_memory_fallback`, `meta.dirty`, `meta.saving` lock, `fallback_session_not_saved` (mencegah overwrite data cloud saat load gagal), dan `validateData` (`schemaVersion`).
- **Persistensi Cloud Live (Save → Leave → Rejoin):** **BLOCKED** — `DataStoreService` mengembalikan `502: StudioAccessToApisNotAllowed`. Konfigurasi tidak diubah otomatis dan **DataStore produksi tidak disentuh**.

**Langkah Uji Manual Saat API Diaktifkan:**
1. Aktifkan **Game Settings → Security → Enable Studio Access to API Services**.
2. Jalankan Playtest dengan akun uji → catat Coins, XP, `unlockedLevel`, `completedLevels`.
3. Selesaikan kuis / level → Stop (normal shutdown).
4. Play lagi → pastikan seluruh nilai pulih akurat tanpa overwrite.

---

## 3. Hasil Security Audit & Race Condition (Live Playtest Server)

| Kategori | Test Case | Status | Bukti |
|---|---|---|---|
| **Quiz Security** | Submit tanpa sesi aktif | **PASS** | `no_active_session` |
| **Quiz Security** | `sessionId` palsu *(tertangkap rate-limit saat burst / `invalid_session_id`)* | **PASS** | Ditolak server (`invalid_session_id` diuji terpisah di Fase 2; tertangkap `rate_limited` saat burst). |
| **Quiz Security** | `questionId` palsu | **PASS** | `question_mismatch` |
| **Quiz Security** | Tipe data jawaban invalid (`table`) | **PASS** | `invalid_type` |
| **Quiz Security** | String `text_input` > 120 karakter | **PASS** | `too_long` |
| **Quiz Security** | Spam submit cepat | **PASS** | `rate_limited` |
| **Quiz Security** | Submit ganda setelah terjawab | **PASS** | `already_answered` |
| **Quiz Security** | Submit setelah sesi ditutup | **PASS** | `no_active_session` |
| **Reward Security** | Replay `grantQuizReward` untuk `sessionId` sama | **PASS** | `session_already_awarded` |
| **Reward Security** | `sessionId` kosong | **PASS** | `invalid_session_id` |
| **Reward Race** | 2 panggilan `grantQuizReward` berurutan ketat | **PASS** | `raceConditionOnlyOneWinner = true` (`1` pemenang) |
| **Teleport Security** | Level terkunci (`L1 → L8`) | **PASS** | `level_locked` |
| **Teleport Security** | Di luar rentang (`0`, `11`) | **PASS** | `invalid_level` |
| **Teleport Security** | `NaN` target level | **PASS** | `invalid_args` |
| **Puzzle Security** | `PuzzleId` palsu | **PASS** | `puzzle_not_found` |
| **Puzzle Security** | Jarak jauh (`200 studs`) | **PASS** | Ditolak server (pada run burst tertangkap `rate_limited` lebih dulu; `too_far` teruji pada Fase 4). |

**RemoteEvent Map (Tidak Ada Duplikat):**
- `ReplicatedStorage.EduSystem.Remotes`: `GateStateChanged`, `ProgressUpdated`, `RequestTeleport`, `PuzzleAction`, `QuizSessionEvent`, `QuizActionEvent`.
- `ReplicatedStorage.QuizRemotes` (legacy): `ShowQuiz`, `SubmitAnswer`, `QuizFeedback`, `GachaResult`.

---

## 4. Risiko Terbuka & Rekomendasi Fase 7C

1. **Uji Multi-Client Live (2–4 Players):** wajib dijalankan manual lewat Roblox Studio *Test → Start Server* sebelum rilis publik.
2. **Uji DataStore Cloud Live:** aktifkan *Studio Access to API Services* dan uji siklus save → leave → rejoin.
3. **Pembersihan Opsional `Runtime`/`ScreenBuilder`:** 4 salinan injeksi Studio-only masih utuh menunggu keputusan eksplisit user.
4. **Warning Non-EduSystem:** `CharacterLeanScript` (`RunContext` non-legacy di `StarterCharacterScripts`) dan aset archived `rbxassetid://1022269157`.
