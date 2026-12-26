# Phase 8E Implementation Report — Parkour Expansion, Obstacle Variety & Victory Island

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 8E — Classic Linear Spacing (72 Studs), 10 Variasi Obstacle (`ObstacleController`), & Special Victory Floating Island  
**Tanggal:** 2026-12-26  

---

## 1. Jarak & Tata Letak Linear (`GAP = 72` Studs Antar-AABB)

| Level | Parts | Delta Z | AABB Baru (`minZ .. maxZ`) | Zona Transisi Setelahnya |
|---|---:|---:|---|---|
| **Level 4** | 12 | — | `-8.2 .. 85.8` | `Trans_L4_L5` (`Z = -8 .. -80`) |
| **Level 5** | 56 | `-64.1` | `-272.2 .. -80.2` | `Trans_L5_L6` (`Z = -272 .. -344`) |
| **Level 6** | 32 | `-128.1` | `-432.9 .. -344.2` | `Trans_L6_L7` (`Z = -433 .. -505`) |
| **Level 7** | 28 | `-192.0` | `-593.6 .. -504.9` | `Trans_L7_L8` (`Z = -594 .. -666`) |
| **`Workspace.Finish`** | 1 | *(Tidak diubah)* | `-421.2 .. -405.2` | *(Utuh di `Z = -413.2`)* |
| **Level 8** | 30 | `-236.5` | `-754.3 .. -665.6` | `Trans_L8_L9` (`Z = -754 .. -826`) |
| **Level 9** | 27 | `-300.5` | `-915.0 .. -826.3` | `Trans_L9_L10` (`Z = -915 .. -987`) |
| **Level 10** | 35 | `-364.5` | `-1134.0 .. -987.0` | `VictoryIsland` (`Z = -1140 .. -1211`) |

---

## 2. `ObstacleController` & Variasi Obstacle (`Workspace.ObstacleTransitions`)

- **Script baru:** `ServerScriptService.EduSystem.Handlers.ObstacleController` (`ModuleScript`, didaftarkan di `Bootstrap`). Menggunakan `TweenService` & `CollectionService` tag (tanpa `Heartbeat`/`RenderStepped` polling). Seluruh part dinamis otomatis disetel **`NoSafePoint = true`**.
- **Distribusi 10 tipe obstacle (≥ 3 tipe per zona transisi):**
  - `Trans_L4_L5`: `PrecisionJump` + `DisappearingPlatform` + `MovingPlatformObs` (horizontal)
  - `Trans_L5_L6`: `BalanceBeam` + `RotatingObstacle` + `FallingPlatform`
  - `Trans_L6_L7`: `ConveyorBelt` + `TimedLaser` + `MovingPlatformObs` (vertikal)
  - `Trans_L7_L8`: `SwingingObstacle` (pendulum) + `DisappearingPlatform` + `MovingWall`
  - `Trans_L8_L9`: `PrecisionJump` + `MovingPlatformObs` (alternating Z) + `BalanceBeam`
  - `Trans_L9_L10`: `ConveyorBelt` + `RotatingObstacle` + `FallingPlatform`

---

## 3. Special Victory Floating Island (`Workspace.VictoryIsland`)

- Pulau bundar berlapis batu di akhir `Level 10` (`Z = -1180`) dengan palet **Royal Blue + Gold**, `VictoryBridge`, gapura `"YOU MADE IT!"`, patung piala emas + `ParticleEmitter` halus, dan `VictoryTrigger` (tag `LevelFinish`, `LevelId = 10`). **Tidak ada Level 11.**

---

## 4. Hasil Pengujian (Live Playtest — 1 Client)

| Item Uji | Status | Catatan |
|---|---|---|
| `RotatingObstacle`, `ConveyorBelt`, `NoSafePoint` | **PASS** | `rotatingBarRotated = true`, `conveyorVelocityOk = true`, `allDynamicObsNoSafePoint = true` |
| `VictoryIsland` trigger & `No Level 11` | **PASS** | `victoryIslandTagged = true`, `noLevel11 = true`, `finishUntouched = true` |
| Screenshot Global Overview, Obstacles, & Victory Island | **PASS** | Terlihat jelas satu jalur obby linear panjang dengan Victory Island di ujung |
| Multiplayer 2+ client live & DataStore cloud live | **NOT TESTED / BLOCKED** | Sesuai kondisi Studio sebelumnya (`StudioAccessToApisNotAllowed`). |
