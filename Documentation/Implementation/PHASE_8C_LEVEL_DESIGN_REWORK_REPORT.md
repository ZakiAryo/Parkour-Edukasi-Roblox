# Final Level Design Rework Report — Parkour Width, Layout & Visual Cleanup

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Final Level Design Rework (`Level 5–10`)  
**Tanggal:** 2026-12-26  

---

## 1. Pelebaran Jalur & Area Quiz (`Level 5–10`)

- **`Start` & `End` Level 5–10:** diperlebar menjadi **`28 × 1.2 × 16` studs**.
- **`Jump 1–9` Level 5–9:** diperlebar menjadi **`12–14 × 1.2 × 8–10` studs** agar pendaratan nyaman dan proporsional.
- **`Checkpoints` Level 5–10:** diperlebar menjadi **`12 × 0.5 × 12` studs**.
- **Area Quiz & Puzzle:**
  - `Level 5.Parkour.MidDeck`: **`36 × 1.2 × 22` studs**, `RotSafe_Before`: **`24 × 1.2 × 12` studs**, `Tile_1..3`: **`8 × 1 × 8` studs**.
  - Seluruh `QuizGate` (`L5–L10`): diperlebar menjadi **`24 × 10 × 1.4` studs**.
  - `AnswerPlatform` (`L7` & `L8`): **`6 × 0.8 × 6` studs**, disebar dengan jarak `9 studs` (`X = -13.5, -4.5, +4.5, +13.5`).
  - `InteractivePuzzle` tombol (`L6` & `L9`): **`3 × 2.5 × 1.5` studs**, disebar dengan jarak `10 studs` (`X = -10, 0, +10`).
  - `DirectionQuiz` zona (`L6` & `L8`): **`8 × 0.6 × 8` studs**, dipisah ke `X = ±11`.

---

## 2. Pembersihan `BillboardGui` (`27` Label di `Level 5–10.Quizzes`)

- Seluruh **`27` `BillboardGui`** distandarkan dengan **`MaxDistance = 36`**, **`StudsOffset = (0, 3.2, 0)`**, dan ukuran kompak:
  - `AnswerPlatform` → label singkat **`"1"`, `"2"`, `"3"`, `"4"`** (`52 × 26` px).
  - `InteractivePuzzle` → **`"A"`, `"B"`, `"C"`** / **`"1"`, `"2"`, `"3"`** / **`"S1"`, `"S2"`** (`52 × 26` px).
  - `DirectionQuiz` → **`"L"`, `"R"`** (`52 × 26` px).
  - `QuizGate` & `FinalExamStation` → **`110 × 28` px**.
- **Hasil visual:** tidak ada lagi tulisan bertumpuk dari perspektif pemain maupun kamera jauh.

---

## 3. Sistem Existing yang Dipertahankan (0 Perubahan Script)

`QuestionBank` (200 soal), `QuizService`, `RewardService`, `PlayerDataService`, `LevelService`, `CheckpointSystem`, `Bootstrap`, `ObstacleController`, `Level 1–4`, dan `Workspace.Finish` seluruhnya **tidak diubah**.

---

## 4. Hasil Pengujian (Live Playtest — 1 Client)

- `apOk = true`, `dirOk = true`, `examOk = true`.
- `l5StartWidth = 28`, `l7ApWidth = 6`, `l9GateWidth = 24`.
- **Screenshot POV pemain (`FinalRework_Level5_POV`, `FinalRework_Level7_8_POV`):** jalur lebar, bersih, tanpa label bertumpuk, dan jarak lompatan terbaca jelas.
- **Belum diuji / Blocked:** multiplayer 2+ client live (`NOT TESTED`) & DataStore cloud (`BLOCKED` — `StudioAccessToApisNotAllowed`).
