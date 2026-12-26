# Phase 8D — Full Parkour Visual & Spatial Audit Report (STRICT READ-ONLY)

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Jenis:** Audit Visual & Spasial *(STRICT READ-ONLY — 0 perubahan objek, script, tag, atau atribut)*  
**Tanggal:** 2026-12-26  

---

## 1. Ringkasan Status Kategori

| Kategori | Status | Ringkasan |
|---|---|---|
| Level 1–4 (Existing) | **PASS** | Tidak diubah; `Checkpoint_AnimalPen` memiliki 1 `BillboardGui` (`MaxDistance = inf`). |
| Level 5 | **ISSUES FOUND (1 MEDIUM)** | `MidDeck` beririsan dengan `RotSafe_Before` (`24×1.2×3.0` studs). |
| Level 6 | **ISSUES FOUND (HIGH)** | `MazeWall_L/R` & `MazeTrim_L/R` menembus `MazeArch_*` & `QuizGate_L6_Maze`; `MazeAlcoveL/R` menembus `Jump 6`. |
| Level 7 | **ISSUES FOUND (HIGH)** | `EnergyRail_L/R` & `LabFrame_L/R` menembus `Start`, `Toggle_L7_S1/S2`, dan `QuizGate_L7_Lab`. |
| Level 8 | **ISSUES FOUND (HIGH)** | `Checkpoint_L8_Mid` menembus `AnswerPlat_L8_2/3` & `QuizGate_L8_Stage`; `Start↔Jump 1`, `Jump 2↔3`, `Jump 9↔End` beririsan. |
| Level 9 | **ISSUES FOUND (HIGH)** | `Checkpoint_L9_Mid` menembus `QuizGate_L9_1`; `QuizGate_L9_1` menembus `Jump 6`; `QuizGate_L9_2` menembus `Jump 7`; `Start↔Jump 1`, `Jump 5↔6`, `Jump 8↔9`, `Jump 9↔End` beririsan. |
| Level 10 & `VictoryIsland` | **PASS** | **`0` overlap geometris**; `FinalExamStation` & `QuizGate_L10_Victory` bersih. |
| `BillboardGui` Level 5–10 | **PASS** | Seluruh `27` `BillboardGui` di `Quizzes` sudah kompak (`52×26` / `110×28`), `MaxDistance = 36`, jarak terdekat `7.1–13.2` studs (tidak bertumpuk). |
| Multiplayer / Perangkat Fisik | **NOT TESTED** | Tidak tersedia pada audit Edit-mode ini. |

---

## 2. Tabel Temuan Prioritas

| ID | Level | Objek | Jenis Masalah | Lokasi / Penetrasi | Severity | Dampak Gameplay | Rekomendasi Spesifik |
|---|---|---|---|---|---|---|---|
| **A1** | L8 | `Checkpoint_L8_Mid` ↔ `AnswerPlat_L8_2/3` & `QuizGate_L8_Stage` | Actual geometric overlap | `(-173.2, 346.9, -707.3)` (`4.5×0.5×1.0`) | **HIGH** | Pemain yang respawn di checkpoint bisa langsung memicu `AnswerPlatform` atau terjebak di depan gate. | Geser `Checkpoint_L8_Mid` ke `Z = -699` (sebelum area `AnswerPlatform`) atau geser `QuizGate_L8_Stage` ke `Z = -715`. |
| **A2** | L9 | `QuizGate_L9_1` ↔ `Jump 6` & `Checkpoint_L9_Mid`; `QuizGate_L9_2` ↔ `Jump 7` | Actual geometric overlap | `Z = -868 .. -886` (`14×0.6×1.4`) | **HIGH** | Gerbang menembus platform lompatan sehingga tampak z-fighting & membingungkan pijakan. | Tempatkan `QuizGate_L9_1` di atas dek khusus `Z = -865` dan `QuizGate_L9_2` di `Z = -890` di luar `Jump 6/7`. |
| **A3** | L8 & L9 | `Start↔Jump 1`, `Jump 2↔3`, `Jump 5↔6`, `Jump 8↔9`, `Jump 9↔End` | Geometric overlap akibat pelebaran `Jump` | `pen = 1.0–5.3 studs` | **MEDIUM** | Platform saling menembus dan mengurangi jarak lompatan antar-step. | Kurangi ukuran `Z` (`length`) `Jump 1–9` di L8 & L9 menjadi `6` studs (tetap lebar `X = 12` studs). |
| **A4** | L6 | `MazeWall_L/R` & `MazeTrim_L/R` ↔ `QuizGate_L6_Maze` & `MazeArch_*`; `MazeAlcove` ↔ `Jump 6` | Geometric overlap dekorasi | `X = ±183.2` (`0.8×9.5×2.0`) | **MEDIUM** | Dinding samping menembus sisi gerbang & pilar; z-fighting visual. | Lebarkan posisi `MazeWall_L/R` ke `X = -173.2 ± 14` (di luar gerbang `24` studs). |
| **A5** | L7 | `EnergyRail_L/R` & `LabFrame_L/R` ↔ `Start`, `Toggle_L7_S1/S2`, `QuizGate_L7_Lab` | Geometric overlap dekorasi | `X = -183.7 / -162.7` | **MEDIUM** | Rel dekorasi menembus tepi `Start` (`28` studs) dan saklar `S1/S2`. | Geser `EnergyRail_L/R` & `LabFrame_L/R` ke `X = -173.2 ± 15.5`. |
| **A6** | L5 | `MidDeck` ↔ `RotSafe_Before` | Geometric overlap ringan | `(-173.2, 344.0, -140.0)` (`24×1.2×3.0`) | **LOW** | Z-fighting tipis di sambungan `MidDeck` dan `RotSafe_Before`. | Geser `RotSafe_Before` `-3.5` studs ke `Z = -157.5`. |
| **A7** | L2 | `Checkpoint_AnimalPen.BillboardGui` | `MaxDistance = inf` (`Size = 0×0` scale) | `(-487.6, 122.7, -15.0)` | **LOW** | Label `"CHECKPOINT"` L2 tetap terlihat dari jarak sangat jauh. | Pertahankan (L1–4 locked) atau set `MaxDistance = 45` hanya jika disetujui. |

---

## 3. Audit `BillboardGui` (28 Total: 1 di L2 + 27 di L5–L10)

- **L5–L10 (`27` `BillboardGui`):** seluruhnya `MaxDistance = 36`, `StudsOffset = (0, 3.2, 0)`, ukuran `52×26` (untuk `1–4`, `A–C`, `S1–S2`, `L/R`) dan `110×28` (untuk gerbang/stasiun), dengan `nearestDist = 7.1 .. 235.2` studs. **Tidak ada tabrakan UI** di L5–L10.
- **L2 (`1` `BillboardGui`):** `Checkpoint_AnimalPen` (`MaxDistance = inf`, teks `"CHECKPOINT"`).

---

## 4. Validasi Read-Only

- **0 objek diubah**, **0 script diubah**, **0 objek dibuat/dihapus**, **0 tag/atribut diubah**.
- Screenshot `P8D_Audit_Level6_POV` dan `P8D_Audit_Level9_POV` mengonfirmasi temuan A2 & A4 secara visual.
