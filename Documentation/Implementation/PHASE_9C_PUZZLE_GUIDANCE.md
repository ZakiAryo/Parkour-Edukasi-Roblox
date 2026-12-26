# PHASE 9C — Puzzle Clarity & Player Guidance Overhaul

**Tanggal:** 2026-12-26  
**Place:** `Parkour Game` (`placeId: 112273493647714`, `universeId: 10787527428`, Saved **version `211`**, belum dipublish)  
**Status Fase 9C:** **`PASS`** (single-client Playtest verified; live multiplayer & physical mobile device `NOT TESTED`)

---

## 1. Audit Lengkap Seluruh Puzzle & Mekanisme Level 5–10

| Puzzle / Mekanisme | Lokasi | Tujuan | Cara Memulai | Objek / Tombol | Urutan / Aturan | Berhasil | Gagal | Efek Setelah Berhasil |
|---|---|---|---|---|---|---|---|---|
| `npc_l5_guide` (`NPCQuiz`) | L5 | Uji pengetahuan sejarah | Dekati NPC & tekan `E` / ketuk | `NPC_Sejarah_Guide` | 2 soal `sejarah` | Jawab benar | Jawab salah (feedback + hint) | XP, Score, Coin & Gacha |
| `gate_l5_era` (`QuizGate`) | L5 | Buka Gerbang Kuis Sejarah | Tekan `E` / ketuk di depan gerbang | `QuizGate_L5_Era` | 1 soal `sejarah` | ≥1 benar | Gerbang tetap merah/terkunci | Gerbang terbuka per pemain |
| `junc_l6_1` (`DirectionQuiz`) | L6 | Pilih jalur labirin | Berjalan & injak petak arah | `DirZone_L6_L`, `DirZone_L6_R` | Pilih jalur benar (`R`) | Injak `R` | Injak `L` → kembali ke `DirReturn_L6` | `gate_l6_maze` terbuka |
| `pz_l6_seq` (`InteractivePuzzle`) | L6 | Buka Gerbang Labirin | Tekan `E` / ketuk tombol | `PuzzleBtn_L6_A/B/C` | **Berurutan:** `A → B → C` | 3/3 benar | Salah → reset ke awal | `gate_l6_maze` terbuka |
| `gate_l6_maze` (`QuizGate`) | L6 | Buka Gerbang Labirin | Tekan `E` / ketuk atau lewat puzzle | `QuizGate_L6_Maze` | 1 soal `labirin_logika` | ≥1 benar | Tetap terkunci | Gerbang terbuka per pemain |
| `grp_l7_phys1` (`AnswerPlatform`) | L7 | Jawab pertanyaan fisika (`phys_001`) | Injak platform pilihan | `AnswerPlat_L7_1..4` | Pilih jawaban dari 4 opsi | `2: Gaya gravitasi` | Flash merah + pesan coba lagi | `gate_l7_lab` terbuka |
| `pz_l7_toggle` (`InteractivePuzzle`) | L7 | Nyalakan kedua saklar | Tekan `E` / ketuk saklar | `Toggle_L7_S1`, `Toggle_L7_S2` | **Bebas urutan** hingga `2/2` aktif | `S1` & `S2` aktif | Tekan lagi = nonaktif | `gate_l7_lab` terbuka |
| `gate_l7_lab` (`QuizGate`) | L7 | Buka Gerbang Fisika | Tekan `E` / ketuk atau lewat puzzle | `QuizGate_L7_Lab` | 1 soal `fisika` | ≥1 benar | Tetap terkunci | Gerbang terbuka per pemain |
| `npc_l8_clown` (`NPCQuiz`) | L8 | Teka-teki badut | Dekati NPC & tekan `E` / ketuk | `NPC_Clown_Riddle` | 2 soal `umum_tekateki` | Jawab benar | Feedback + hint | XP, Score, Coin & Gacha |
| `grp_l8_riddle` (`AnswerPlatform`) | L8 | Jawab teka-teki (`clown_001`) | Injak platform pilihan | `AnswerPlat_L8_1..4` | Pilih jawaban dari 4 opsi | `2: Jam dinding` | Flash merah + pesan coba lagi | `gate_l8_stage` terbuka |
| `junc_l8_1` (`DirectionQuiz`) | L8 | Pilih jalur panggung | Berjalan & injak petak arah | `DirZone_L8_L` | Pilih jalur benar (`L`) | Injak `L` | — | `gate_l8_stage` terbuka |
| `gate_l8_stage` (`QuizGate`) | L8 | Buka Gerbang Sirkus | Tekan `E` / ketuk | `QuizGate_L8_Stage` | 1 soal `umum_tekateki` | ≥1 benar | Tetap terkunci | Gerbang terbuka per pemain |
| `pz_l9_seq` (`InteractivePuzzle`) | L9 | Buka Gerbang Logika 1 | Tekan `E` / ketuk tombol | `PuzzleBtn_L9_1/2/3` | **Berurutan:** `1 → 2 → 3` | 3/3 benar | Salah → reset ke awal | `gate_l9_1` terbuka |
| `gate_l9_1` (`QuizGate`) | L9 | Buka Gerbang Logika 1 | Tekan `E` / ketuk atau lewat puzzle | `QuizGate_L9_1` | 1 soal `logika_lanjut` | ≥1 benar | Tetap terkunci | Membuka prasyarat Gate 2 |
| `gate_l9_2` (`QuizGate`) | L9 | Akses akhir menuju Level 10 | Buka Gate 1 dulu, lalu tekan `E` | `QuizGate_L9_2` | Prasyarat `gate_l9_1` + 1 soal | ≥1 benar | Pesan terkunci | Akses akhir Level 9 |
| `final_exam_l10` (`FinalExamStation`) | L10 | Ujian Akhir gabungan L1–9 | Tekan `E` / ketuk station | `FinalExamStation_L10` | 10 soal `semua` | Skor ≥70% (7/10) | Skor <70% → boleh ulang | `gate_l10_victory` terbuka |

---

## 2. Perubahan UI & Kode yang Diterapkan

Tidak ada RemoteEvent baru dan tidak ada perubahan pada `Level 1–4`, `DataStore`, `QuestionBank` (200 soal), reward, gacha, checkpoint, atau sistem progression.

1. **`StarterPlayer.StarterPlayerScripts.PuzzleTutorialController` (BARU, reusable):**
   - Satu sistem tutorial UI (`PuzzleTutorialGui`, `DisplayOrder = 12`, `ResetOnSpawn = false`) untuk seluruh mekanisme Level 5–10.
   - Menggunakan pengecekan jarak ringan tiap `0.35s` (tanpa `RenderStepped`/`Heartbeat`).
   - Menampilkan **Judul**, **Instruksi**, **Tujuan**, dan **Kontrol PC (`Tekan tombol E`) / Mobile (`Ketuk tombol interaksi di layar`)** dalam bahasa Indonesia sederhana tanpa istilah teknis.
   - Dilengkapi tombol tutup (`×`, tidak muncul berulang otomatis setelah ditutup) dan tombol bantuan **`?`** di kanan atas untuk membuka kembali kapan saja. Otomatis sembunyi saat `EduQuizGui` aktif agar tidak bertumpuk.
   - Menampilkan teks soal & pilihan asli untuk `AnswerPlatform` Level 7 (`phys_001`) dan Level 8 (`clown_001`) tanpa mengirim kunci jawaban ke client.
2. **Label `BillboardGui` `AnswerPlatform` (L7 & L8):**
   - Diperbarui menampilkan teks jawaban asli dari `QuestionBank` (`1: Gaya magnet`, `2: Gaya gravitasi`, `3: Gaya gesek`, `4: Energi cahaya`, serta `1: Gunting`, `2: Jam dinding`, `3: Penggaris`, `4: Kancing`).
3. **Feedback Progres Puzzle (`InteractivePuzzleHandler`, `DirectionQuizHandler`, `AnswerPlatformHandler`):**
   - `ObjectText` prompt diubah menjadi nama ramah pemain (`Tombol Urutan A/B/C`, `Saklar Fisika S1/S2`, `Tombol Urutan 1/2/3`) — tidak lagi menampilkan ID teknis seperti `pz_l6_seq`.
   - Urutan `A→B→C` & `1→2→3` mengirim pesan progres real-time: **`Benar! 1/3 tombol benar.`**, **`Benar! 2/3 tombol benar.`**, **`3/3 selesai! Gerbang terbuka.`**, atau **`Urutan salah! Coba ulangi dari awal (A → B → C).`**.
   - Toggle `S1/S2` mengirim status **`Saklar S1 aktif (1/2 aktif).`** / **`2/2 selesai! Gerbang terbuka.`**.
   - `DirectionQuiz` & `AnswerPlatform` mengirim feedback benar/salah jelas dalam bahasa Indonesia.
4. **Layar Pengantar & Hasil Final Test (`StarterGui.QuizUI`):**
   - Menampilkan **Pengantar Ujian Akhir** sebelum soal ke-1: tujuan, jumlah soal (`10`), materi (`gabungan Level 1–9`), cara menjawab, syarat lulus (`≥70%` / minimal `7/10` benar), dan tombol **`Mulai Ujian`**.
   - Menampilkan status **`LULUS`** / **`BELUM LULUS`** beserta penjelasannya di `SummaryFrame`.

---

## 3. Hasil Pengujian Live Playtest

| Pengujian | Status | Bukti Aktual |
|---|---|---|
| L6 `pz_l6_seq` (`A → B → C`) | **PASS** | `wrong=wrong_step step1=step_ok step2=step_ok step3=solved gateOpen=true` |
| L6 `junc_l6_1` (`DirectionQuiz`) | **PASS** | `wrongL=wrong rightR=correct` |
| L7 `pz_l7_toggle` (`S1` + `S2`) | **PASS** | `s1=toggled s2=solved gateOpen=true` |
| L7 `AnswerPlat_L7` (`phys_001`) | **PASS** | `opt1=wrong opt2=correct` |
| L8 `AnswerPlat_L8` (`clown_001`) | **PASS** | `opt1=wrong opt2=correct` |
| L8 `junc_l8_1` (`DirectionQuiz L`) | **PASS** | `status=correct gateOpen=true` |
| L9 `pz_l9_seq` (`1 → 2 → 3`) | **PASS** | `wrong=wrong_step step1=step_ok step2=step_ok step3=solved gate1Open=true` |
| Prompt `ObjectText` ramah pemain | **PASS** | `Tombol Urutan B` (tanpa ID teknis) |
| Tutorial Card UI (`P9C_Tutorial_ABC`) | **PASS** | Kartu `URUTAN TOMBOL` + `?` button bersih, tanpa overlap |
| Final Exam Intro (`P9C_FinalExam_Intro`) | **PASS** | Header `Ultimate Knowledge — Final Exam`, `10 Soal`, tombol `Mulai Ujian`, `?` disembunyikan |
| Console error baru (`EduSystem`) | **PASS** | `0` error baru |
| `save_place` (tanpa Publish) | **PASS** | Tersimpan ke Roblox **version `211`** |
| Physical Mobile Device Test | **NOT TESTED** | Belum diuji pada perangkat mobile fisik |
| Live Multiplayer (2–4 clients) | **NOT TESTED** | Tidak dijalankan pada sesi ini |
| Cloud DataStore Live | **BLOCKED** | `StudioAccessToApisNotAllowed` |

---

## 4. Temuan Tambahan (Penting untuk Diperiksa User)

- Saat screenshot Playtest Client (`P9C_Tutorial_ABC` & `P9C_FinalExam_Intro`), muncul modal **palsu/in-game** bertuliskan `"Roblox Studio Disconnected — Error 0x89AF2 — workspace verification is missing"` dengan tombol `"Recover"` di tengah viewport Client. Karena Studio tetap terhubung normal dan `save_place` berhasil ke version `211`, modal ini **diduga berasal dari script free-model lama** (seperti `Runtime` / `ScreenBuilder`). Sesuai batasan tugas, **tidak ada script existing yang dihapus** pada fase ini; disarankan mengaudit & menonaktifkan script free-model tersebut pada sesi terpisah.
