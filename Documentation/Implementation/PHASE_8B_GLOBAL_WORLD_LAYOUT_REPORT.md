# Phase 8B Implementation Report — Global World Layout (2×3 Floating Islands)

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 8B — Central Lobby + Clustered Floating Level Islands (`Level 5–10`)  
**Tanggal:** 2026-12-26  

---

## 1. Audit Pra-Translasi

- **Constraint / Joint / Weld di dalam `Level 5–10`:** **`0`** (seluruh part `Anchored = true`).
- **Referensi koordinat hardcoded di `EduSystem`:** **`0` hit**.
- **`Level 1–4`, `Start Point`, `Workspace.Finish`, `DataStore`, `QuestionBank`, `QuizService`, `RewardService`, `CheckpointSystem`:** **tidak diubah**.

---

## 2. Susunan 2×3 & Transformasi Rigid (`Level 5–10`)

- **Baris Depan (`maxZ = -130`):** `Level 5` (`X=-500`) | `Level 6` (`X=-390`) | `Level 7` (`X=-280`)
- **Baris Belakang (`maxZ = -380`):** `Level 8` (`X=-500`) | `Level 9` (`X=-390`) | `Level 10` (`X=-280`)
- **Total cluster footprint:** hanya **`~240 × 397` studs** (dipadatkan dari garis lurus `894` studs).

| Level | Parts | Delta (`X, Y, Z`) | AABB Sebelum (`min .. max`) | AABB Sesudah (`min .. max`) | Ukuran Base Island |
|---|---:|---|---|---|---|
| **Level 5** | 56 | `(-326.8, 0.0, 331.2)` | `(-183.2, 340.9, -653.2) .. (-163.2, 357.5, -461.2)` | **`(-510.0, 340.9, -322.0) .. (-490.0, 357.5, -130.0)`** | `38.0 × 4.0 × 208.0` |
| **Level 6** | 32 | `(-216.8, 0.0, 563.2)` | `(-186.2, 341.9, -781.9) .. (-160.2, 356.0, -693.2)` | **`(-403.0, 341.9, -218.7) .. (-377.0, 356.0, -130.0)`** | `44.0 × 4.0 × 104.7` |
| **Level 7** | 28 | `(-106.8, 0.0, 691.9)` | `(-184.4, 337.8, -910.6) .. (-161.9, 356.0, -821.9)` | **`(-291.2, 337.8, -218.7) .. (-268.8, 356.0, -130.0)`** | `40.5 × 4.0 × 104.7` |
| **Level 8** | 30 | `(-326.8, 0.0, 570.6)` | `(-183.2, 343.9, -1039.3) .. (-163.2, 359.0, -950.6)` | **`(-510.0, 343.9, -468.7) .. (-490.0, 359.0, -380.0)`** | `38.0 × 4.0 × 104.7` |
| **Level 9** | 27 | `(-216.8, 0.0, 699.3)` | `(-183.2, 343.9, -1168.0) .. (-163.2, 360.0, -1079.3)` | **`(-400.0, 343.9, -468.7) .. (-380.0, 360.0, -380.0)`** | `38.0 × 4.0 × 104.7` |
| **Level 10** | 35 | `(-106.8, 0.0, 828.0)` | `(-183.2, 345.9, -1355.0) .. (-163.2, 360.4, -1208.0)` | **`(-290.0, 345.9, -527.0) .. (-270.0, 360.4, -380.0)`** | `38.0 × 4.0 × 163.0` |

---

## 3. Floating Base Islands (`Workspace.FloatingIslands`)

Dibuat 6 model pulau dekoratif (`Island_Level5` .. `Island_Level10`), masing-masing berisi **3 part saja** (`IslandDeck`, `IslandTrim` neon di sekeliling tepi, dan `IslandUnderbelly` batu) — total hanya **18 part baru**.
- Seluruh part: **`Anchored = true`**, **`CanCollide = false`**, **`NoSafePoint = true`** (tidak menutupi obstacle, tidak menjadi checkpoint palsu, tidak mengganggu `FallDetection`).
- *Polish visual:* `IslandTrim` disejajarkan pada `Y` yang sama dengan `IslandDeck` sehingga warna material utama pulau tampil jelas dengan bingkai neon tipis di sekeliling tepi.

---

## 4. Hasil Pengujian (Live Playtest — 1 Client)

| Kategori | Status | Bukti |
|---|---|---|
| Spatial: 0 overlap (`L4`, `Finish`, `L5–L10`) | **PASS** | `overlaps = []`, `finishUntouched = true` |
| Floating islands safety | **PASS** | `floatingIslandsSafe = true` (semua `Anchored`, `CanCollide=false`, `NoSafePoint=true`) |
| Progression teleport `L4→L5→L6→L7→L8→L9→L10→Victory` | **PASS** | Seluruhnya `true`, `L10_Victory_NoL11 = true` |
| Mekanisme di koordinat baru (`NPCQuiz`, `QuizGate`, `AnswerPlatform`, `DirectionQuiz`, `FinalExam`) | **PASS** | `npcOk`, `gateOk`, `apOk`, `dirOk`, `examOk` seluruhnya `true` |
| Checkpoint `Level 5–10` terhubung | **PASS** | `allCheckpointsL5_10Connected = true` |
| Screenshot (Global Overview, Top-Down Cluster, Transition L4→Cluster, Level 10 Close-up, Polished Rim) | **PASS** | Seluruh 6 pulau tampak utuh dalam 1 frame dengan rim neon bertema rapi |
| Multiplayer 2+ client live & DataStore cloud live | **NOT TESTED / BLOCKED** | Sesuai kondisi Studio sebelumnya (`StudioAccessToApisNotAllowed`). |
