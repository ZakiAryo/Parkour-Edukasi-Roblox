# Phase 8F Implementation Report — Gameplay Visual Polish & Obstacle Enhancement

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 8F — Polish Visual & Penambahan Obstacle Dinamis (`Level 7–9`)  
**Tanggal:** 2026-12-26  

---

## 1. Audit Lebar Trek Aktual (`Level 5–10`)

- `Start` & `End` (`L5–L10`): **`28` studs**
- `Jump 1–9` (`L5–L9`): **`12–14` studs**
- `Level 10` zona mini: **`28` studs**

---

## 2. Variasi Obstacle Dinamis yang Ditambahkan (`ObstacleController` Existing)

Seluruhnya server-authoritative via `TweenService`, **`Anchored = true`**, **`NoSafePoint = true`**, **0 loop `Heartbeat`/`RenderStepped`**, dan **0 overlap** dengan quiz maupun platform lain:

- **`Level 7.Parkour.LabMovingPlatform_1`** (`MovingPlatformObs`): platform biru metalik bergerak horizontal (`MoveOffset = (12, 0, 0)`, `MoveDuration = 2.4s`) di atas area `Jump 2` (`Y = 345.2`).
- **`Level 8.Parkour.CircusPendulum_L8`** (`SwingingObstacle`): pendulum kuning (`SwingAngle = 32°`, `SwingDuration = 1.4s`) di `(-173.2, 353.0, -684.5)`.
- **`Level 9.Parkour.LogicRotBeam_L9`** (`RotatingObstacle`): balok berputar merah (`StepDuration = 0.85s`, `Damage = 25`) di atas `Jump 3` (`-173.2, 347.2, -850.5`).

---

## 3. Hasil Pengujian (Live Playtest — 1 Client)

- **`l7MovingPlatformMoved = true`**
- **`l9RotBeamRotated = true`**
- **`allNoSafePoint = true`**
- **Overlap geometris (`Level 5–10`):** **`0` (`[]`)**
- **Screenshot `P8F_Level7_POV`:** lintasan `Level 7`–`Level 10` bersih, lebar, jelas terbaca dari sudut pandang pemain.
- **Belum diuji:** multiplayer 2+ client live (`NOT TESTED`) & `DataStore` cloud (`BLOCKED` — `StudioAccessToApisNotAllowed`).
