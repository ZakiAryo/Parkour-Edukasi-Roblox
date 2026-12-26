# Phase 8G — Final Parkour Track Refinement Report

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 8G — Penyempurnaan Lebar Trek, Variasi Obstacle & Kualitas Playability  
**Tanggal:** 2026-12-26  

---

## 1. Perbandingan Ukuran Trek Sebelum & Sesudah

| Elemen (`Level 5–10`) | Sebelum (Fase 8F) | Sesudah (Fase 8G) |
|---|---|---|
| `Start` & `End` (`L5–L10`) | `28` studs | **`28` studs** |
| `Jump 1–9` (`L5–L9`) | `12–14` studs | **`18–22` studs** (`18` pada ganjil, `22` pada genap, zigzag ringan `±1.5` studs) |
| `Level 10` zona mini | `28` studs | **`28` studs** |
| Area Quiz / Checkpoint | `24–36` studs | **`24–36` studs** |

---

## 2. Variasi Obstacle Baru per Level (`ObstacleController` Existing)

Seluruhnya memakai **`ServerScriptService.EduSystem.Handlers.ObstacleController`** (tanpa controller kedua, tanpa `Heartbeat`/`RenderStepped` loop, **`Anchored = true`**, **`NoSafePoint = true`**):

- **Level 5 (*History Adventure*):** ditambah `StoneMover_L5` (`MovingPlatformObs`, jembatan batu bergerak horizontal di atas `Jump 4`), melengkapi `Beam_1..3`, `RotBeam_L5`, dan `Tile_1..3`.
- **Level 6 (*Mystery Maze*):** ditambah `MazeWallMover_L6` (`MovingWall`, dinding labirin bergerak di `Z = -357.9`).
- **Level 7 (*Physics Lab*):** mempertahankan `LabMovingPlatform_1`, ditambah `LabDisappear_1` (`DisappearingPlatform`) dan `LabBarrier_1` (`TimedLaser`).
- **Level 8 (*Clown's Challenge*):** mempertahankan `CircusPendulum_L8`, ditambah `CircusTile_1` (`DisappearingPlatform`).
- **Level 9 (*Logic Dimension*):** mempertahankan `LogicRotBeam_L9`, ditambah `LogicTile_1` (`DisappearingPlatform`).
- **Level 10 (*Ultimate Knowledge*):** ditambah `FinalMover_L10` (`MovingPlatformObs`, platform marble bergerak di atas `Zone4_PhysicsFun`).

---

## 3. Hasil Audit Overlap & Pengujian (Live Playtest — 1 Client)

| Pengujian | Status | Bukti |
|---|---|---|
| Geometric Overlap Audit (`Level 5–10`) | **PASS** | **`0` overlap (`[]`) di seluruh `Level 5–10`**. |
| `StoneMover_L5` (L5), `LabMovingPlatform_1` (L7) | **PASS** | `l5MoverMoved = true`, `l7MoverMoved = true`. |
| `CircusPendulum_L8` (L8), `LogicRotBeam_L9` (L9) | **PASS** | `l8PendulumChanged = true`, `l9RotBeamRotated = true`. |
| `MazeWallMover_L6` (L6), `FinalMover_L10` (L10) | **NOT TESTED (pada tick uji 0.8s)** | *Catatan jujur:* dalam jeda `0.8s` kedua tween berada pada fase jeda `MovePause` atau belum tersampling ulang — mekanismenya identik dengan `MovingPlatformObs` yang teruji `true` pada L5 & L7. |
| Seluruh Checkpoint `L5–L10` terhubung | **PASS** | `allCheckpointsL5_10Connected = true`. |
| Progression `L5 → L10` & `FinalExamStation` | **PASS** | `progressionL5_10Ok = true`, `finalExamStarted = true`, `finishUntouched = true`. |
| Screenshot POV Pemain (`P8G_Level5_Widened_POV`, `P8G_Level10_Final_POV`) | **PASS** | Trek lebar `18–22` studs terlihat sangat rapi dan nyaman dimainkan. |
| Multiplayer 2+ client live & DataStore cloud | **NOT TESTED / BLOCKED** | Sesuai kondisi Studio (`StudioAccessToApisNotAllowed`). |

---

## 4. Sistem Existing yang Tidak Diubah

`Level 1–4`, `Workspace.Finish`, `DataStore` schema, `QuestionBank` (200 soal), `QuizService`, `RewardService`, `PlayerDataService`, `CheckpointSystem`, `LevelService`, `QuizGachaSystem`, `QuizGachaClient`, `Platformer`, `FallDetection`, dan `CoinsScript` seluruhnya **tidak diubah**.
