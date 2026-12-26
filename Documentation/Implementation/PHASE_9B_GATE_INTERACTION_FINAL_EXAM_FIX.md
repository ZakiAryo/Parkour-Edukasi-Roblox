# PHASE 9B — Gate Interaction Repair, Button Guidance & Final Exam Access Fix

**Tanggal:** 2026-12-26  
**Place:** `Parkour Game` (`placeId: 112273493647714`, `universeId: 10787527428`)  
**Status Fase 9B:** **`PASS`** (single-client Playtest verified; live multiplayer & physical mobile device `NOT TESTED`)

---

## 1. Daftar Gerbang & Objek Interaksi yang Diaudit (Level 5–10)

Total objek diaudit di `Workspace.Level 5–10.Quizzes`:
- **7 `QuizGate`:** `QuizGate_L5_Era`, `QuizGate_L6_Maze`, `QuizGate_L7_Lab`, `QuizGate_L8_Stage`, `QuizGate_L9_1`, `QuizGate_L9_2`, `QuizGate_L10_Victory`
- **2 `NPCQuiz`:** `NPC_Sejarah_Guide` (L5), `NPC_Clown_Riddle` (L8)
- **3 `DirectionQuiz`:** `DirZone_L6_L`, `DirZone_L6_R`, `DirZone_L8_L`
- **8 `InteractivePuzzle`:** `PuzzleBtn_L6_A/B/C`, `Toggle_L7_S1/S2`, `PuzzleBtn_L9_1/2/3`
- **8 `AnswerPlatform`:** `AnswerPlat_L7_1..4`, `AnswerPlat_L8_1..4`
- **1 `FinalExamStation`:** `FinalExamStation_L10`

Audit prompt & UI:
- **`ProximityPrompt`:** `18` prompt aktif, **`0` duplikat**, semua `RequiresLineOfSight = false`, jarak `12–14` studs (bekerja untuk keyboard `E` dan ketuk mobile).
- **`BillboardGui`:** `29` kartu petunjuk, **`0` duplikat**.

---

## 2. Penyebab Masalah yang Ditemukan

1. **Penolakan Senyap pada Final Exam (`FinalExamHandler`):**
   - Ketika `Level 10` masih terkunci (`not LevelService.isLevelUnlocked(player, 10)`) atau ada sesi kuis aktif (`session_busy`), `FinalExamHandler.tryStartExam` hanya me-return `false, "level_10_locked"` **tanpa mengirim pesan ke client**. Pemain menekan tombol `Mulai Final Exam` tetapi tidak mendapat umpan balik apa pun sehingga terlihat seperti rusak.
2. **Potensi Bypass `QuizGate_L10_Victory`:**
   - `QuizGate_L10_Victory` memiliki tag `QuizGate` (`QuestionCount = 1, Topic = semua`) tanpa syarat `RequiredExamId`, sehingga pemain bisa melewati Ujian Akhir 10 soal hanya dengan menjawab 1 soal langsung di gerbang.
3. **Pesan Alasan Terkunci Belum Tampil di `QuizGateHandler` & `GateVisualController`:**
   - `QuizGate_L9_2` (yang membutuhkan `gate_l9_1`) hanya mengedipkan warna merah tanpa teks penjelasan di layar.
4. **Petunjuk Tombol & Gerbang Belum Informatif:**
   - `BillboardGui` sebelumnya hanya memuat kode singkat (`A`, `B`, `C`, `L`, `R`, `S1`, `S2`, `1`–`4`, ukuran `52×26` px), dan `NPC_Sejarah_Guide` / `NPC_Clown_Riddle` belum memiliki `BillboardGui`.

---

## 3. Perubahan yang Diterapkan

Tidak ada RemoteEvent baru, tidak ada perubahan pada `Level 1–4`, `QuestionBank` (200 soal), `DataStore` schema, `CheckpointSystem`, `LevelService`, atau parkour.

1. **`Workspace.Level 10.Quizzes.QuizGate_L10_Victory`:**
   - Menambahkan attribute `RequiredExamId = "final_exam_l10"` agar gerbang kemenangan **hanya** terbuka setelah lulus Final Exam (≥70%).
2. **`ServerScriptService.EduSystem.Handlers.QuizGateHandler`:**
   - Menambahkan validasi `RequiredExamId` (mencegah bypass Final Exam).
   - Mengirim pesan alasan terkunci dalam bahasa Indonesia melalui RemoteEvent existing `GateStateChanged`:
     - Prasyarat gerbang terkunci: `"Gerbang ini masih terkunci. Selesaikan Gerbang Logika 1 terlebih dahulu."`
     - Final Exam belum selesai: `"Selesaikan Ujian Akhir (Final Exam) di depan gerbang ini terlebih dahulu."`
     - Sesi kuis sedang aktif: `"Selesaikan kuis yang sedang berjalan terlebih dahulu."`
   - Mengubah `ObjectText` prompt menggunakan `DisplayName` agar lebih ramah pemain.
3. **`ServerScriptService.EduSystem.Handlers.FinalExamHandler`:**
   - Mengirim notifikasi via `GateStateChanged` (`state = "notice"`) saat `Level 10` masih terkunci:
     - **`"Level 10 masih terkunci. Selesaikan Level 9 terlebih dahulu."`**
   - Mengirim notifikasi saat sesi kuis lain masih aktif.
   - Validasi progression `LevelService.isLevelUnlocked(player, 10)` **tetap ketat** di server (tidak dibuka paksa).
4. **`StarterPlayer.StarterPlayerScripts.GateVisualController`:**
   - Menambahkan toast notifikasi ringan non-blocking (`GateNoticeGui`, `DisplayOrder = 15`, `ResetOnSpawn = false`, auto-hide `3.5s`, `Active = false`) untuk menampilkan `payload.message` dari `GateStateChanged` di desktop & mobile.
5. **Petunjuk `BillboardGui` Bahasa Indonesia (29 kartu, 0 duplikat):**
   - Memakai ulang `BillboardGui` yang sudah ada (`MaxDistance = 26–44`, `AlwaysOnTop = false`, warna sesuai tema masing-masing Level 5–10) serta menambahkan kartu untuk `NPC_Sejarah_Guide` dan `NPC_Clown_Riddle`.
   - Seluruh `QuizGate` diberi atribut `DisplayName` yang jelas (`Gerbang Kuis: Sejarah`, `Gerbang Kuis: Labirin`, `Gerbang Kuis: Fisika`, `Gerbang Kuis: Sirkus`, `Gerbang Logika 1`, `Gerbang Logika 2`, `Gerbang Kemenangan`).

---

## 4. Hasil Pengujian

| Test Case | Status | Bukti Aktual |
|---|---|---|
| Audit `ProximityPrompt` (no duplicates) | **PASS** | `total=18 dup=0` |
| Audit `BillboardGui` (no duplicates) | **PASS** | `total=29 dup=0` |
| T1 `QuizGate_L9_2` terkunci sebelum Gate 1 | **PASS** | `ok=false status=prerequisite_locked` |
| T2 `QuizGate_L10_Victory` bypass diblokir | **PASS** | `ok=false status=exam_required` |
| T3 `FinalExamStation_L10` terkunci (L10 locked) | **PASS** | `ok=false status=level_10_locked` |
| T4 Progression L1–L9 selesai → L10 terbuka | **PASS** | `isUnlocked(10)=true` |
| T5–T6 Final Exam GAGAL (60% < 70%) | **PASS** | `start=started passed=false gateOpen=false` |
| T7–T8 Final Exam LULUS (100% ≥ 70%, 10 soal `semua`) | **PASS** | `passed=true gateOpen=true` |
| Screenshot `P9B_L5_Gate_Guidance` | **PASS** | Kartu petunjuk Sejarah jelas & rapi di atas gerbang |
| Screenshot `P9B_L10_FinalExam_Guidance` | **PASS** | Kartu `UJIAN AKHIR (L1–9)` & `GERBANG KEMENANGAN` bersih tanpa tumpuk |
| Console error baru | **PASS** | `0` error baru |
| Physical Mobile Device Test | **NOT TESTED** | Belum diuji di perangkat mobile fisik |
| Live Multiplayer (2–4 clients) | **NOT TESTED** | Tidak dijalankan pada sesi ini |
| Cloud DataStore Live | **BLOCKED** | `StudioAccessToApisNotAllowed` (fallback in-memory aman) |

---

## 5. Known Limitations & Tahap Berikutnya

- Pengujian live multiplayer (2–4 client) dan perangkat mobile fisik masih `NOT TESTED`.
- `StudioAccessToApisNotAllowed` masih aktif di Game Settings sehingga penyimpanan cloud di Studio memakai fallback in-memory (aman, tidak menimpa data cloud).
- `Sign Level 5–9` dari Fase 8H tercatat menghadap arah sebaliknya dari kamera Start (non-blocking).
- **Siap menunggu instruksi tahap berikutnya.**
