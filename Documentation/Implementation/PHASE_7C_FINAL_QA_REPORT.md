# Phase 7C — Performance, Optimization & Final QA Report

**Project:** Parkour Game (`placeId: 112273493647714`, `universeId: 10787527428`)  
**Phase:** Fase 7C — Audit Performa, Warning/Asset Audit & Final Quality Assurance  
**Tanggal:** 2026-12-25  
**Optimasi Kode yang Dilakukan:** *Tidak ada (0 perubahan kode berisiko — tidak ditemukan bottleneck pada `EduSystem`).*  

---

## 1. Status Akhir Proyek

> **`READY FOR RELEASE WITH KNOWN LIMITATIONS`**

Seluruh fondasi arsitektur (`EduSystem` Fase 1–6B.3), 200 soal tervalidasi (`140 easy / 50 medium / 10 challenge`), 6 mekanisme kuis reusable, `CheckpointSystem` terpusat, `CoinsScript`, `FallDetection`, keamanan server, dan pemisahan spasial Level 5–10 (gap 40 studs, 0 overlap) **berjalan stabil dengan 0 error runtime dari `EduSystem`**. Status *"With Known Limitations"* diberikan secara jujur karena **multiplayer live 2–4 client** dan **`DataStore` cloud live** belum dapat dijalankan di lingkungan Studio saat ini.

---

## 2. Performance & Loop Audit (Bukti Aktual)

- **Server memory usage (Studio Edit mode):** **`479 MB`** (turun tipis dari `481 MB` saat audit awal).
- **Loop audit pada seluruh `EduSystem`, `StarterGui`, & `StarterPlayerScripts`:**
  - `ServerScriptService.EduSystem.Services.PlayerDataService`: **1 loop `while true`** (`task.wait(120)` untuk autosave — sangat ringan).
  - `StarterPlayer.StarterPlayerScripts.AdminFlyClient`: `RenderStepped` (hanya aktif saat admin mengetik `/fly`).
  - **0 `Heartbeat`, 0 `RenderStepped`, 0 polling loop** pada `QuizService`, `RewardService`, `LevelService`, keenam handler, `QuizUI`, `EduHUD`, dan `GateVisualController`.
- **FPS / MicroProfiler client live:** **NOT TESTED** *(alat MicroProfiler / FPS sampler tidak tersedia otomatis melalui MCP; tidak ada angka FPS yang dikarang)*.

---

## 3. Workspace & Asset Audit

| Metrik | Jumlah Aktual | Status |
|---|---:|---|
| `BasePart` | `4.979` | Normal |
| `Model` | `381` | Normal |
| `Script` (Workspace) | `34` | Normal |
| `LocalScript` (Workspace) | `4` | Berasal dari 4 salinan `ScreenBuilder` |
| `ParticleEmitter` / `Beam` / `Trail` | `3` / `0` / `0` | Sangat ringan |
| `unanchored` di Level 5–10 | **`0`** | **PASS** |
| Transparan (`>=0.9`) dengan `CanCollide=true` di Level 5–10 | **`0`** | **PASS** |
| Overlap spasial (`L4`, `Finish`, `L5–L10`) | **`0` (`overlaps = []`)** | **PASS** |

---

## 4. Audit `Runtime` & `ScreenBuilder` (Tidak Dihapus)

| Path | `RunContext` | `Disabled` | Studio-Only |
|---|---|---|---|
| `Workspace.Level 1.Checkpoint.Script.Runtime` | `Legacy` | `true` *(parent disabled)* | `true` |
| `Workspace.Level 3.Checkpoint.Script.Runtime` | `Legacy` | `true` *(parent disabled)* | `true` |
| `Workspace.Level 2.realistic cow obby.2nd cow.Runtime` | `Legacy` | `false` | `true` |
| `Workspace.Level 2.Folder.Model.Union.Runtime` | `Legacy` | `false` | `true` |

Keempatnya tidak terhubung ke gameplay published (`if not RunService:IsStudio() then return end`). **Tidak dihapus** sesuai batasan — disarankan untuk dibersihkan bila kamu menyetujui.

---

## 5. Warning & Archived Asset Audit

- **`CharacterLeanScript` (`StarterCharacterScripts`):** `ClassName = Script`, `RunContext = Enum.RunContext.Client`. Ini menyebabkan warning Roblox *non-legacy RunContext in StarterCharacterScripts*. Merupakan bawaan template, **tidak diubah**.
- **Archived Asset `rbxassetid://1022269157`:** ditemukan pada **8 `MeshPart` (`triangle`)** dekoratif di dalam `Workspace["Level 2"]["4 animals by TebTuber no welds, not anchored )"]` (`Cat` & `Brown dog`). Hanya memengaruhi tampilan mesh hewan dekoratif Level 2; **tidak diubah** karena Level 1–4 dikunci.

---

## 6. Mobile & UI QA

| UI | Audit Struktural | Status Perangkat Fisik |
|---|---|---|
| `EduQuizGui` (`StarterGui.QuizUI`) | `Scale` + `UISizeConstraint` (`280×340` s/d `560×560`), `Enabled=false` saat idle | **NOT TESTED** (perangkat fisik) |
| `EduHudGui` (`StarterGui.EduHUD`) | Panel kompak kiri atas (`UISizeConstraint`), `Active=false` | **NOT TESTED** (perangkat fisik) |
| `QuizGachaGui` (`StarterGui.QuizGachaClient`) | Legacy existing, bebas konflik dari `EduQuizGui` | **NOT TESTED** (perangkat fisik) |

---

## 7. Ringkasan Regression Final (Tidak Ada Perubahan Kode Sejak 7A/7B)

Seluruh komponen berikut tetap **PASS** pada pengujian sebelumnya (tidak ada modifikasi kode setelahnya):
- `Bootstrap`, `QuestionBank` (`200` soal, `140/50/10`), `QuizService`, `RewardService`, `LevelService`, `CheckpointSystem`, `FallDetection` (`NoSafePoint`), `CoinsScript`, `QuizGachaSystem`, `QuizGachaClient`, Level 1–10, `FinalExam`, Victory, dan RemoteEvent Security.
- **`NOT TESTED`:** Multiplayer live 2–4 client, FPS/MicroProfiler client, perangkat mobile fisik.
- **`BLOCKED`:** `DataStore` cloud live (`StudioAccessToApisNotAllowed`).

---

## 8. Checklist Persiapan Publikasi Roblox

- [ ] **Game Settings → Security:** aktifkan *Enable Studio Access to API Services* lalu uji save → leave → rejoin.
- [ ] **Final Live Test (Multi-Client):** jalankan *Test → Start Server (2–4 Players)* di Studio untuk memverifikasi isolasi `QuizGate`, `NPCQuiz`, dan `InteractivePuzzle`.
- [ ] **Mobile Compatibility:** cek tampilan & tombol di Studio Device Simulator (phone/tablet portrait & landscape).
- [ ] **Cleanup Opsional:** putuskan apakah 4 salinan `Runtime`/`ScreenBuilder` akan dihapus sebelum rilis.
- [ ] **Game Settings → Basic Info:** lengkapi Judul, Deskripsi, Genre (Obby / Educational), Icon, dan Thumbnail.
- [ ] **Player Capacity:** atur batas pemain yang sesuai (mis. 8–16 pemain/server).
- [ ] **Permissions & Privacy:** pastikan visibility diatur sesuai kebutuhan (Private untuk QA → Public saat rilis).
