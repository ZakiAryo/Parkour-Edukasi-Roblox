# Phase 6A Audit Report — Level 5–10 Design & Content Audit

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 6A — Audit Desain & Konten Level 5–10 *(Read-Only — Tanpa Perubahan Studio)*  
**Tanggal:** 2026-12-25  

---

## 1. Kondisi Aktual Workspace Level 5–10 & `Workspace.Finish`

Seluruh level tersusun lurus sepanjang sumbu **−Z** (`X = -173.2`, `Y ≈ 341–346`), masing-masing sepanjang ~80 studs. **Tidak ada** script, NPC, tag `CollectionService`, ataupun Attribute `EduSystem` di dalam Level 5–9.

| Level | Status Folder | `Start` | `Jump` | `End` | Papan Nama Aktual | Temuan / Masalah |
|---|---|---|---|---|---|---|
| **Level 5** | Ada (14 desc.) | Ada (`Z = 96.8`) | `Jump 1–9` (`Z = -9.2` s/d `-73.2`) | Ada (`Z = -81.2`) | `Sign Level 5 - Ice` | Tema papan salah (*Ice*). **Jarak `Start` (`Z=96.8`) ke `Jump 1` (`Z=-9.2`) = 106 studs!** |
| **Level 6** | Ada (13 desc.) | **Tidak ada** | `Jump 1–9` (`Z = -89.2` s/d `-153.2`) | Ada (`Z = -161.2`) | `Sign Level 6 - Neon City` | Tema papan salah (*Neon City*). Belum ada `Start` (`Level 5.End` berada tepat di `Z=-81.2`). |
| **Level 7** | Ada (13 desc.) | **Tidak ada** | `Jump 1–9` (`Z = -169.2` s/d `-233.2`) | Ada (`Z = -241.2`) | `Sign Level 7 - Desert` | Tema papan salah (*Desert*). Belum ada `Start`. |
| **Level 8** | Ada (12 desc.) | **Tidak ada** | `Jump 2–9` (`Z = -257.2` s/d `-313.2`) | Ada (`Z = -321.2`) | `Sign Level 8 - Sky Clouds` | Tema papan salah (*Sky Clouds*). **`Start` & `Jump 1` hilang** (celah 16 studs dari `Z=-241.2` ke `-257.2`). |
| **Level 9** | Ada (12 desc.) | **Tidak ada** | `Jump 1–8` (`Z = -329.2` s/d `-385.2`) | Ada (`Z = -401.2`) | `Sign Level 9 - Jungle` | Tema papan salah (*Jungle*). **`Start` & `Jump 9` hilang** (celah 16 studs dari `Z=-385.2` ke `-401.2`). |
| **Level 10** | **Tidak ada** | — | — | — | — | Folder `Workspace.Level 10` belum dibuat. |
| **`Workspace.Finish`** | Part (`16×1×16`) | — | — | `Z = -413.2` | — | Berdiri sendiri (12 studs di belakang `Level 9.End`), tanpa script/tag/attribute. **Tidak diubah.** |

---

## 2. Kesiapan Integrasi `EduSystem`

Seluruh fondasi Fase 1–5 **siap pakai tanpa membuat sistem baru**:
- **Handlers aktif di `Bootstrap`:** `QuizGateHandler` (`QuizGate`), `NPCQuizHandler` (`NPCQuiz`), `AnswerPlatformHandler` (`AnswerPlatform`), `DirectionQuizHandler` (`DirectionQuiz`), `InteractivePuzzleHandler` (`InteractivePuzzle`), `FinalExamHandler` (`FinalExamStation`).
- **Services siap:** `PlayerDataService`, `QuizService`, `RewardService`, `LevelService`.
- **Client UI siap:** `EduQuizGui` (`StarterGui.QuizUI`), `EduHudGui` (`StarterGui.EduHUD`), `GateVisualController`.
- **Remotes siap:** `QuizSessionEvent`, `QuizActionEvent`, `GateStateChanged`, `ProgressUpdated`, `RequestTeleport`, `PuzzleAction`.
- **Catatan integrasi:** `LevelService` membaca `Workspace["Level X"].Start` untuk teleportasi dan belum memiliki listener `CollectionService` otomatis untuk tag `LevelFinish` (perlu ditambahkan tipis saat Fase 6B).

---

## 3. Konsep Desain Variatif Level 5–10

| Level | Tema Resmi & Atmosfer | Warna Dominan | Urutan Gameplay & Obstacle | Checkpoint | Mekanisme Kuis | Kesulitan Parkour |
|---|---|---|---|---|---|---|
| **5** | **History Adventure** (Situs bersejarah Nusantara & dunia, obor hangat, gerbang batu) | Emas pasir, terakota, krem batu | `Start` (NPC Pemandu) → jembatan batu → `QuizGate` era sejarah → platform pilar → `End` | Tengah (sebelum `QuizGate`) | `NPCQuiz` + `QuizGate` | Mudah–Menengah |
| **6** | **Mystery Maze** (Lorong labirin bercahaya lembut, kabut tipis, simbol pola) | Biru tua, teal, ungu lembut | `Start` → koridor bercabang (`DirectionQuiz`) → ruang tombol urutan (`InteractivePuzzle`) → `End` | Sebelum ruang puzzle | `DirectionQuiz` + `InteractivePuzzle` | Mudah (fokus eksplorasi) |
| **7** | **Physics Lab** (Ruang eksperimen modern, platform bergerak, rel energi) | Putih bersih, biru elektrik, kuning peringatan | `Start` → platform bergerak (`MovingPlatforms`) → uji `AnswerPlatform` gaya/gravitasi → saklar `toggle` (`InteractivePuzzle`) → `End` | Tengah (setelah `AnswerPlatform`) | `AnswerPlatform` + `InteractivePuzzle` | Menengah |
| **8** | **Clown's Challenge** (Arena sirkus ceria, tenda warna-warni, panggung teka-teki) | Merah koral, kuning cerah, biru langit | `Start` → `NPCQuiz` (Riddle Master) → lompatan panggung + `AnswerPlatform` → gerbang `DirectionQuiz` → `End` | Setelah panggung NPC | `NPCQuiz` + `AnswerPlatform` + `DirectionQuiz` | Mudah–Menengah |
| **9** | **Logic Dimension** (Ruang geometris bersih, ubin bercahaya, pintu bersegmen) | Indigo, cyan, perak | `Start` → platform pola angka → `InteractivePuzzle` urutan → 2 `QuizGate` beruntun → `End` | Di antara 2 `QuizGate` | `InteractivePuzzle` + `QuizGate` | Menengah |
| **10** | **Ultimate Knowledge** (Arena ujian megah berjenjang dengan 5 zona mini) | Emas, biru royal, putih marble | `Start` → Zona Gate → Zona Answer Platform → Zona Direction → Zona Puzzle → NPC Boss / `FinalExamStation` → `Finish` | Di awal zona Final | `FinalExamHandler` (gabungan seluruh mekanisme) | Menengah (klimaks) |

**Aset baru ringan yang diperlukan (tanpa merusak struktur dasar):** papan nama baru, dinding labirin modular (L6), NPC placeholder (L5/L8/L10), gerbang `QuizGate`, part tombol puzzle, dan platform `AnswerPlatform`/`DirectionQuiz` bertag.

---

## 4. Perencanaan `QuestionBank` (70% Easy / 25% Medium / 5% Challenge)

**Kondisi saat ini:** 13 soal awal (`sejarah`: 3E, `labirin_logika`: 2E, `fisika`: 2E+1M, `umum_tekateki`: 3E, `logika_lanjut`: 2E, `challenge`: **0**). Topik L1–L4 (`hewan`, `tumbuhan`, `matematika`, `tata_surya`) **belum ada** di `QuestionBank` (penting untuk `FinalExamHandler` `topic="semua"`).

| Topik | Level | Target Jumlah | Easy (70%) | Medium (25%) | Challenge (5%) | Catatan |
|---|---|---:|---:|---:|---:|---|
| `hewan`, `tumbuhan`, `matematika`, `tata_surya` | 1–4 (untuk Final Exam) | 5 soal × 4 = **20** | 14 | 5 | 1 | Bahasa sederhana, hanya sebagai pool `FinalExam`. |
| `sejarah` | 5 | **20** | 14 | 5 | 1 | Sejarah Indonesia & dunia dasar. |
| `labirin_logika` | 6 | **20** | 14 | 5 | 1 | Pola sederhana, deduksi pendek. |
| `fisika` | 7 | **20** | 14 | 5 | 1 | Gaya, gravitasi, gerak, energi dasar. |
| `umum_tekateki` | 8 | **20** | 14 | 5 | 1 | Riddles ramah pemain & pengetahuan umum. |
| `logika_lanjut` | 9 | **20** | 14 | 5 | 1 | Logika harian, hitungan singkat, strategi. |
| **Total** | **1–10** | **120 soal** *(atau bertahap 10/topik = 60 soal dulu)* | **70%** | **25%** | **5%** | Semua wajib 4 opsi masuk akal (MC), `hint`, dan `explanation`. |

---

## 5. Risiko & Prioritas Pekerjaan Fase 6B

### Risiko Utama
1. **Celah fisik `Level 5` (`Start` → `Jump 1` = 106 studs)** — tidak bisa dilompati normal jika tidak diperbaiki/dijembatani.
2. **Bagian hilang pada `Level 8` (`Jump 1`) dan `Level 9` (`Jump 9`)** — jarak 16 studs terlalu jauh bagi pemain tanpa power-up.
3. **Belum ada folder `Level 10`** — harus dibuat baru di belakang `Level 9.End` tanpa menghapus/mengubah `Workspace.Finish`.
4. **Ketidaksinkronan `LevelService` dengan tag `LevelFinish`** — perlu listener `CollectionService` tipis pada Fase 6B.

### Urutan Prioritas Fase 6B
1. Perbaiki celah & lengkapi struktur dasar (`Start`, `Jump 1` L8, `Jump 9` L9, jembatan `Level 5`, perbarui teks papan nama L5–L9).
2. Buat folder `Workspace.Level 10` sesuai standar (`Start`, `Checkpoints`, `Parkour`, `Quizzes`, `End`, `Decor`) di dekat `Workspace.Finish`.
3. Tambahkan listener tag `LevelFinish` tipis di `LevelService` (hubungkan `End` L5–L10).
4. Pasang objek mekanisme bertag + Attributes (`QuizGate`, `NPCQuiz`, `AnswerPlatform`, `DirectionQuiz`, `InteractivePuzzle`, `FinalExamStation`) & Checkpoint per level.
5. Perkaya `QuestionBank` secara bertahap (70/25/5, bahasa sederhana, wajib `hint` + `explanation`).
6. Playtest fisik berurutan Level 5 → Level 10 dengan karakter standar.

---

**Konfirmasi Audit:** Tidak ada objek, script, tag, atau atribut di Roblox Studio yang dibuat, diubah, atau dihapus selama Fase 6A.
