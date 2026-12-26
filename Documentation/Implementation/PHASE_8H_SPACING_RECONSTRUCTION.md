# PHASE 8H — Obstacle Spacing, Visual Separation & Track Reconstruction

**Tanggal:** 2026-12-26  
**Place:** `Parkour Game` (`placeId: 112273493647714`, `universeId: 10787527428`)  
**Status Fase 8H:** **`PASS`** (single-client verified; live multiplayer & cloud DataStore tetap `NOT TESTED` / `BLOCKED`)

---

## 1. Tujuan & Ruang Lingkup

Merekonstruksi jarak (spacing), pemisahan visual, dan ritme lintasan parkour **Level 5–10** agar terasa lega, mudah dibaca, dan nyaman dimainkan dari POV pemain — bukan hanya mengejar `0` geometric overlap.

- **Ritme per level:** `START → SAFE LANDING → OBSTACLE → LANDING SPACE → OBSTACLE BERIKUTNYA → PUZZLE / QUIZ → CHECKPOINT → FINAL OBSTACLE → END`
- **Batasan ketat dipatuhi:**
  - `Level 1–4`, `Start Point`, dan `Workspace.Finish` (`(-173.2, 346.4, -413.2)`, `16×1×16`) **tidak diubah**.
  - Tidak ada perubahan pada `DataStore`, `QuestionBank` (200 soal), `QuizService`, `RewardService`, `PlayerDataService`, `CheckpointSystem`, `LevelService`, `CoinsScript`, `FallDetection`, `QuizGachaSystem`, `QuizGachaClient`, atau `Platformer`.
  - Menggunakan kembali `ObstacleController` existing; tidak ada script baru yang dibuat.
  - Tidak mengembalikan Floating Islands / Central Hub; tetap classic linear obby dengan `VictoryIsland` khusus di akhir Level 10.

---

## 2. Perubahan Tata Letak & Jarak Aktual

### Bounding Box Akhir (CFrame-aware World AABB)

| Objek / Level | Jumlah BasePart | Rentang Z (studs) | Panjang (studs) |
|---|---:|---:|---:|
| `Level 4.End` *(untouched)* | 1 | `[-8.2 .. 5.8]` | 14.0 |
| `Level 5` (History Adventure) | 25 | `[-270.0 .. -20.0]` | 250.0 |
| `Workspace.Finish` *(untouched)* | 1 | `[-421.2 .. -405.2]` | 16.0 |
| `Level 6` (Mystery Maze) | 35 | `[-675.0 .. -442.0]` | 233.0 |
| `Level 7` (Physics Lab) | 33 | `[-961.0 .. -706.0]` | 255.0 |
| `Level 8` (Clown's Challenge) | 24 | `[-1232.0 .. -992.0]` | 240.0 |
| `Level 9` (Logic Dimension) | 23 | `[-1517.0 .. -1262.0]` | 255.0 |
| `Level 10` (Ultimate Knowledge) | 17 | `[-1770.0 .. -1548.0]` | 222.0 |
| `VictoryIsland` | 13 | `[-1855.0 .. -1772.0]` | 83.0 |

### Perbaikan Utama per Level

- **Level 5 — History Adventure (`Jump 1–8` saja, tanpa `Jump 9`):**
  - `StoneMover_L5` dipindahkan dari atas `Jump 4` (`Z = -188`) ke celah terbuka di antara `Jump 4` dan `Jump 5` (`Z = -198`, `Y = 344.6`).
  - `QuizGate_L5_Era` dinaikkan ke `Y = 349.6` agar bersih `0.0` overlap di atas `MidDeck`.
  - `Beam_1/2/3` dirapikan di sambungan sudut (`Beam_2` dipendekkan agar flush tanpa overlap `0.20` studs).
  - `End` dirapikan ke `Z = -262.0` (`28×1.2×16`).
- **Transisi `Level 5 → Level 6` (`ObstacleTransitions.Trans_L5_L6`):**
  - Sebelumnya `Level 6` melintasi posisi `Workspace.Finish` (`Z = -413.2`).
  - Kini `Level 6` dimulai bersih setelah `Workspace.Finish` (`Z = -442.0`), dan jembatan `Trans_L5_L6` mengitari sisi kanan `Workspace.Finish` (`X = -149.2`, jarak aman dari tepi `-165.2`) tanpa menyentuh `Finish`.
- **Level 6 — Mystery Maze:**
  - `MazeSafeDeck` (`24×1.2×12`) ditambahkan di bawah `MazeWallMover_L6` (`Z = -478`).
  - `MazeArena_L6` (`36×1.2×46`) menampung `DirZone_L6_L/R`, `DirReturn_L6`, `Checkpoint_L6_Mid`, `PuzzleBtn_L6_A/B/C`, dan `QuizGate_L6_Maze`.
  - `MazeWall_L/R`, `MazeTrim_L/R`, `MazeAlcoveL/R`, serta `MazeArch_Entry/Mid` digeser keluar arena (`X = ±20.5` / `±18.0`) sehingga tidak ada clipping.
  - `Jump 1–9` menggunakan lebar `18–22` studs dengan celah lompatan `9–10` studs.
- **Level 7 — Physics Lab:**
  - `LabMovingPlatform_1` (`Z = -759`) dan `LabDisappear_1` (`Z = -790`) ditempatkan di celah terbuka antar lompatan.
  - `LabArena_L7` (`36×1.2×42`) menampung `Checkpoint_L7_Mid`, `AnswerPlat_L7_1..4`, `Toggle_L7_S1/S2`, dan `QuizGate_L7_Lab`.
  - `LabLaserSafe` (`20×1.2×8`) ditambahkan di bawah `LabBarrier_1` (`Z = -894`).
  - `LabFrame_L/R` dinaikkan ke `Y = 350.5` agar duduk bersih di atas `EnergyRail_L/R`.
- **Level 8 — Clown's Challenge:**
  - `CircusPendulum_L8` (`Z = -1042`) berayun di celah terbuka antara `Jump 2` dan `Jump 3`.
  - `CircusArena_L8` (`36×1.2×42`) menampung `Checkpoint_L8_Mid`, `AnswerPlat_L8_1..4`, `DirZone_L8_L`, dan `QuizGate_L8_Stage`.
  - `CircusTile_1` (`Z = -1147`) di celah terbuka antara `Jump 5` dan `Jump 6`.
- **Level 9 — Logic Dimension:**
  - `LogicRotSafe_L9` (`24×1.2×12`) ditambahkan di bawah `LogicRotBeam_L9` (`Z = -1315`).
  - `LogicArena_L9` (`36×1.2×36`) menampung `Checkpoint_L9_Mid`, `PuzzleBtn_L9_1..3`, dan `QuizGate_L9_1`.
  - `LogicTile_1` (`Z = -1418`) di celah terbuka antara `Jump 5` dan `Jump 6`.
  - `LogicGate2Deck` (`28×1.2×12`) ditambahkan di bawah `QuizGate_L9_2` (`Z = -1447`).
- **Level 10 — Ultimate Knowledge & `VictoryIsland`:**
  - Lima zona mini diperlebar (`DeckA` `22–34` studs, `StepB` `16` studs), `FinalMover_L10` (`Z = -1693`) di celah terbuka `Zone4`.
  - `Checkpoint_L10_PreExam`, `FinalExamStation_L10`, dan `QuizGate_L10_Victory` berada di `Zone5_FinalExam.DeckA` (`34×1.2×28`).
  - `VictoryIsland` digeser rigid ke `Z = [-1855.0 .. -1772.0]` sehingga `VictoryBridge` mulai bersih `2.0` studs setelah `Level 10.End` (`-1770.0`); pad duplikat `Trans_L10_Victory` dihapus.

### Jarak Tepi-ke-Tepi Antar Level (sebelum jembatan transisi)

| Pasangan | Jarak Bersih |
|---|---:|
| `Level 4.End → Level 5` | 11.8 studs |
| `Level 5 → Workspace.Finish` | 135.2 studs |
| `Workspace.Finish → Level 6` | 20.8 studs |
| `Level 6 → Level 7` | 31.0 studs |
| `Level 7 → Level 8` | 31.0 studs |
| `Level 8 → Level 9` | 30.0 studs |
| `Level 9 → Level 10` | 31.0 studs |
| `Level 10 → VictoryIsland` | 2.0 studs (tersambung `VictoryBridge`) |

---

## 3. Hasil Audit Overlap

- Pemeriksaan CFrame-aware world AABB (toleransi `0.05` studs) di seluruh `Level 5–10`, `ObstacleTransitions`, `Level 4.End`, `Workspace.Finish`, dan batas luar `VictoryIsland`:
- **Hasil Akhir: `0 overlaps`** *(PASS)*.

---

## 4. Verifikasi Visual (Player-POV Screenshots)

Enam tangkapan layar POV pemain diambil pada mode `Edit` untuk memverifikasi setiap level:
- `P8H_Level5_POV`: Start, NPC Sejarah, Balance Beam, MidDeck, Checkpoint, QuizGate terlihat jelas dan berurutan.
- `P8H_Level6_POV`: Jalur Maze biru tua–teal, `MazeWallMover_L6`, gerbang, dan dinding luar bebas clipping.
- `P8H_Level7_POV`: `LabMovingPlatform_1`, `LabDisappear_1`, `LabArena_L7`, dan rangka laboratorium rapi.
- `P8H_Level8_POV`: `NPC_Clown_Riddle`, `CircusPendulum_L8`, `CircusArena_L8`, dan `QuizGate_L8_Stage` kontras dan mudah dibaca.
- `P8H_Level9_POV`: `LogicRotBeam_L9`, `LogicArena_L9`, `PuzzleBtn_L9_1..3`, dan kedua `QuizGate` jelas terpisah.
- `P8H_Level10_POV`: Papan `Level 10 - Ultimate Knowledge` terbaca jelas, 5 zona mini terstruktur menuju `VictoryIsland`.

*Catatan minor non-blocking:* Papan nama `Sign Level 5–9` menghadap arah sebaliknya dari kamera Start (menampilkan sisi belakang polos); dapat diputar `180°` pada tahap polish berikutnya jika diinginkan.

---

## 5. Hasil Live Playtest Verification

Pengujian dijalankan di Roblox Studio Playtest (`Server` datamodel):

| Komponen | Hasil | Bukti Aktual |
|---|---|---|
| `EduSystem.Bootstrap` | **PASS** | `Aktif \| Levels=10 \| Questions=200 \| Handlers=6 \| FallbackMode=false` |
| `StoneMover_L5` | **PASS** | `dPos = 7.38` studs (1.6s) |
| `RotBeam_L5` | **PASS** | `dRot = 135.6°` (1.6s) |
| `MazeWallMover_L6` | **PASS** | `dPos = 8.28` studs (1.6s) |
| `LabMovingPlatform_1` | **PASS** | `dPos = 8.86` studs (1.6s) |
| `LabBarrier_1` (TimedLaser) | **PASS** | `Transparency: 0.10 → 0.85` (2.2s) |
| `CircusPendulum_L8` | **PASS** | `UpVector delta: 0.8s=45.5°, 2.2s=16.0°` |
| `LogicRotBeam_L9` | **PASS** | `dRot = 135.6°` (1.6s) |
| `FinalMover_L10` | **PASS** | `dPos = 8.34` studs (1.6s) |
| Tag `CollectionService` (L5–L10) | **PASS** | `Checkpoint=7, QuizGate=7, NPCQuiz=2, AnswerPlatform=8 (semua NoSafePoint=true), DirectionQuiz=3, InteractivePuzzle=8, FinalExamStation=1, LevelFinish=6` |
| `Workspace.Finish` | **PASS** | Tetap utuh di `(-173.2, 346.4, -413.2)`, `16×1×16` |
| Console error baru (`EduSystem`) | **PASS** | `0` error baru |
| DataStore Cloud Live | **BLOCKED** | `StudioAccessToApisNotAllowed` (fallback in-memory aman) |
| Multiplayer Live (2–4 clients) | **NOT TESTED** | Tidak dijalankan pada sesi ini |

---

## 6. Kesimpulan

Fase 8H selesai dan terverifikasi penuh pada pengujian single-client: **0 overlap**, seluruh 8 obstacle dinamis aktif di Playtest, `Workspace.Finish` & `Level 1–4` utuh, dan seluruh dokumentasi telah diperbarui.
