# Phase 8E.1 — Parkour Visual & Gameplay Quality Rework Report

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 8E.1 — Rework Visual & Variasi Obstacle (Hapus Pola Repetitif)  
**Tanggal:** 2026-12-26  

---

## 1. Objek Repetitif yang Dihapus / Diganti

- **`Level 5.Decor` (`HistoryArch_*`, `PillarL/R_*`, `TorchL/R_*`)** & **`Level 5.Parkour` (`CausewayStep_1..9`)** — diganti karena berulang-ulang menampilkan tiang putih + balok kuning neon.
- **`Level 8.Decor` (`CircusArch_*`)**, **`Level 9.Decor` (`LogicFrame_*`)**, dan **`Level 10.Decor` (`Arch_Zone*`, `Arch_Victory`)** — dihapus agar tidak ada gerbang persegi panjang berulang.
- **Yang dipertahankan 100%:** `Start`, `End`, `Jump 1–9`, `Checkpoints`, `Quizzes` (seluruh tag & attribute), `ObstacleTransitions`, dan `VictoryIsland`.

---

## 2. Desain Parkour Baru (`Workspace["Level 5"].Parkour`)

Menggunakan material non-neon yang konsisten (`Sandstone`, `Slate`, `SmoothPlastic`) dan palet terkontrol:
1. **Winding Balance Beam (`Beam_1..3`):** jalur sempit berbelok dari `Start` menuju `MidDeck` (`Checkpoint_L5_Mid`).
2. **Rotating Beam (`RotSafe_Before` + `RotBeam_L5`):** balok berputar merah di atas dek slate (`RotatingObstacle`, `NoSafePoint = true`).
3. **Disappearing Tiles (`Tile_1..3`):** 3 ubin bertingkat dengan elevasi bergantian (`DisappearingPlatform`, `NoSafePoint = true`) menuju `Jump 1`.

---

## 3. Hasil Pengujian & Screenshot

- **Playtest Live (1 Client):**
  - `level5RotBeamRotated = true`, `rotBeamNoSafePoint = true`, `tile2NoSafePoint = true`
  - `cpL5Connected = true`, `quizzesL5Intact = true`
- **Screenshot (`P8E1_Level5_Reworked` & `P8E1_GlobalAfterRework`):** tiang putih dan gerbang kuning berulang hilang total; siluet jalur obby kini bervariasi dan bersih.
- **Known Issues:** Multiplayer live 2+ client (`NOT TESTED`) & DataStore cloud (`BLOCKED` — `StudioAccessToApisNotAllowed`).
