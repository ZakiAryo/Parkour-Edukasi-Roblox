# PHASE 9A — Quiz UI Reconstruction & Gacha Integration Fix

**Tanggal:** 2026-12-26  
**Place:** `Parkour Game` (`placeId: 112273493647714`, `universeId: 10787527428`)  
**Status Fase 9A:** **`PASS`** (single-client Playtest verified; live multiplayer & physical mobile device `NOT TESTED`)

---

## 1. Komponen yang Diaudit

- `StarterGui.QuizUI` (`LocalScript` → `EduQuizGui`)
- `StarterGui.EduHUD` (`LocalScript` → `EduHudGui`)
- `ServerScriptService.EduSystem.Services.QuizService`
- `ServerScriptService.EduSystem.Services.RewardService`
- `ServerScriptService.QuizGachaSystem`
- `StarterGui.QuizGachaClient` (`LocalScript` → `QuizGachaGui`)
- `ReplicatedStorage.QuizRemotes` (`ShowQuiz`, `SubmitAnswer`, `QuizFeedback`, `GachaResult`)
- `ReplicatedStorage.EduSystem.Remotes` (`GateStateChanged`, `ProgressUpdated`, `RequestTeleport`, `PuzzleAction`, `QuizSessionEvent`, `QuizActionEvent`)
- `ServerScriptService.EduSystem.Bootstrap`
- `ServerScriptService.EduSystem.Data.QuestionBank` (200 soal, `schemaOk = true`, `errs = 0`, `maxPrompt = 105` karakter, `maxOpt = 75` karakter, `0` dummy/placeholder)

---

## 2. Root Cause yang Ditemukan

1. **Overflow `Option D` & Footer di `StarterGui.QuizUI`:**
   - Total tinggi anak-anak `Card` dengan tinggi tetap mencapai **`580px`**, melebihi batas `UISizeConstraint.MaxSize.Y = 560`. Akibatnya pilihan `D` keluar batas bawah card dan tombol `Petunjuk (Hint)` terpotong di luar viewport (terbukti di screenshot *Before* `P9A_QuizUI_Before`).
   - Layout 1 kolom dengan tinggi tombol tetap `40px` membuat teks pilihan panjang (hingga `75` karakter) rawan terpotong.
2. **Belum ada Auto-Next & Auto-Complete:**
   - `QuizUI` berhenti di status `waitingNext = true` dan memaksa pemain menekan tombol manual `Lanjut`/`Selesai`.
3. **Gacha belum terhubung ke `QuizService` (`EduSystem`):**
   - `QuizService` tidak pernah memanggil `QuizGachaSystem` ketika jawaban benar, sehingga kuis Level 5–10 tidak memberikan kesempatan gacha.
4. **Bug & Layering di `QuizGachaClient` / `QuizGachaSystem`:**
   - `gachaOverlay.InputBegan:Connect(...)` didaftarkan ulang setiap kali `showGachaResult` dipanggil (memory leak & duplicate close handler).
   - `QuizGachaGui` tidak memiliki `DisplayOrder` lebih tinggi dari `EduQuizGui` (`10`), sehingga kartu gacha berisiko tertutup di belakang UI kuis.
   - Pembersihan `SlowFallForce` di `QuizGachaSystem` tidak memeriksa `effectTokens`.
   - `task.delay` retry pada `QuizGachaSystem` legacy tidak memeriksa nil pada `passedPads[player]`.

---

## 3. File yang Dimodifikasi

Tidak ada file/RemoteEvent baru yang dibuat, dan tidak ada perubahan pada `Level 1–10`, `Workspace.Finish`, `QuestionBank` (200 soal), `DataStore` schema, `CheckpointSystem`, atau `LevelService`.

1. **`StarterGui.QuizUI`** (rekonstruksi UI + auto-next):
   - Menghapus teks awal/placeholder pada label sampai data real diterima dari server.
   - Menggunakan `AutomaticSize = Y` pada `Card`, `QuestionBox`, `OptionsFrame`, `HintBox`, dan `FeedbackBox` (tidak ada lagi elemen keluar batas atau bertumpuk).
   - Layout responsif menggunakan `UIGridLayout`: **2 kolom (`A|B`, `C|D`) untuk desktop** dan **1 kolom vertikal untuk layar sempit (`ViewportSize.X < 620`)**, dengan tinggi tombol dinamis mengikuti panjang teks.
   - **Auto-Next & Auto-Complete (`1.25s`):** pilihan langsung terkunci saat diklik untuk mencegah double submission; setelah feedback tampil, `task.delay` dengan `autoAdvanceToken` otomatis mengirim `"next"` (dan otomatis masuk ke `SummaryFrame` setelah soal terakhir). Timer langsung dibatalkan jika sesi ditutup atau diganti.
   - Jika server mengembalikan `error`, input dibuka kembali dan pesan error ditampilkan (tidak dianggap sukses).
2. **`ServerScriptService.QuizGachaSystem`** (integrasi server-authoritative):
   - Mempertahankan seluruh daftar `POWERUPS`, rarity, bobot, warna, durasi, dan `QuizRemotes` existing.
   - Menambahkan `ServerStorage.EduGachaBridge` (`BindableFunction`, server-only, tanpa RemoteEvent baru) dengan anti-duplicate `grantedGachaKeys[userId][grantKey]`.
   - Memperbaiki pengecekan `effectTokens` pada pembersihan `SlowFallForce` dan guard nil `passedPads[player]` pada retry timer.
3. **`ServerScriptService.EduSystem.Services.QuizService`**:
   - Memanggil `ServerStorage.EduGachaBridge:Invoke(player, session.sessionId .. ":" .. currentQuestion.id)` **hanya** ketika validasi server menghasilkan `status == "ok"` dan `isCorrect == true`.
   - Menyertakan flag `gachaGranted` pada paket `feedback` agar `QuizUI` menampilkan `"+1 Gacha Power-Up diterima!"`.
4. **`StarterGui.QuizGachaClient`**:
   - Menetapkan `gui.DisplayOrder = 20` (di atas `EduQuizGui` `10`) dan `gachaOverlay.Active = true` saat tampil.
   - Memindahkan listener `gachaOverlay.InputBegan` ke luar `showGachaResult` agar hanya terdaftar **1 kali** (menghilangkan memory leak) dan menambahkan `gachaRunToken` untuk pembatalan aman saat reward baru masuk.

---

## 4. Alur Akhir

### Quiz Auto-Next
`Pemain klik opsi → tombol langsung terkunci → QuizActionEvent("submit") → QuizService validasi server → feedback tampil → jeda 1.25s (cancellable via autoAdvanceToken) → QuizActionEvent("next") → soal berikutnya otomatis / SummaryFrame pada soal terakhir`

### Gacha Integration
`QuizService validasi benar → ServerStorage.EduGachaBridge:Invoke(player, sessionId:questionId) → cek anti-duplicate → rollGacha() + applyPowerUp() + QuizRemotes.GachaResult:FireClient() → QuizGachaClient tampil di DisplayOrder 20`

---

## 5. Screenshot Sebelum & Sesudah

- **Before (`P9A_QuizUI_Before`):** Pilihan `D. Tan Malaka` keluar dari batas bawah `Card`, tombol `Petunjuk (Hint)` terpotong keluar.
- **After (`P9A_QuizUI_After`):** Layout 2 kolom (`A|B`, `C|D`), seluruh 4 pilihan dan `Petunjuk (Hint)` rapi di dalam batas `Card`, zero overlap, menggunakan soal real `logic_015`.

*(Kedua screenshot terekam di sesi Playtest Client `steps/912/media_0.jpg` dan `steps/930/media_0.jpg`.)*

---

## 6. Hasil Pengujian

| Test Case | Status | Bukti Aktual |
|---|---|---|
| QuestionBank (200 soal, tanpa dummy) | **PASS** | `getCount=200`, `schemaOk=true`, `errs=0` |
| Quiz UI 4 opsi & Option D di dalam container | **PASS** | Terverifikasi visual di `P9A_QuizUI_After` |
| Tanpa placeholder & tanpa UI overlap | **PASS** | Terverifikasi di `StarterGui.QuizUI` & `P9A_QuizUI_After` |
| T1 Jawaban benar | **PASS** | `ok=true status=correct` |
| T2 Double submission ditolak | **PASS** | `ok=false status=rate_limited` |
| T3 Duplicate gacha grant ditolak | **PASS** | `ok=false res=duplicate_grant` |
| T4 Advance Q1 → Q2 | **PASS** | `ok=true status=next_question` |
| T5 Jawaban salah (tanpa gacha) | **PASS** | `ok=true status=wrong` |
| T6 Auto-complete soal terakhir → Summary | **PASS** | `ok=true status=completed total=2 correct=1 wrong=1 acc=50%` |
| T7 Sesi dibersihkan setelah selesai | **PASS** | `QuizService.getSession(p) == nil` |
| T8 Tutup sesi saat masih aktif | **PASS** | `ok=true remaining=true` |
| T9 Gacha grant baru berfungsi (post-respawn ready) | **PASS** | `ok=true item=Slow Fall rarity=Langka` |
| `DisplayOrder` & `ResetOnSpawn` | **PASS** | `EduQuizGui: DisplayOrder=10 ResetOnSpawn=false`; `QuizGachaGui: DisplayOrder=20 ResetOnSpawn=false` |
| Console error baru | **PASS** | `0` error baru |
| Physical Mobile Layout Test | **NOT TESTED** | Belum diuji pada perangkat mobile fisik (hanya breakpoint kode `ViewportSize.X < 620`) |
| Live Multiplayer (2–4 clients) | **NOT TESTED** | Tidak dijalankan pada sesi ini |
| Cloud DataStore Live | **BLOCKED** | `StudioAccessToApisNotAllowed` (fallback in-memory aman) |
