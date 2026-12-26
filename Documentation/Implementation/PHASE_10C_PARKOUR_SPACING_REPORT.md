# PHASE 10C — Parkour Spacing, Obstacle Enforcement & Difficulty Refinement

**Tanggal:** 2026-12-26  
**Place:** `Parkour Game` (`placeId: 112273493647714`, `universeId: 10787527428`, tidak di-Publish)  
**Basis:** Roblox version `215` (setelah Phase 10A)  
**Status Fase 10C:** **`PASS (Audit, Overlap Fix, Visual & Live ObstacleController Verified)`**

---

## 1. Spesifikasi Lompatan Aktual & Audit Sebelum Perbaikan

- **Movement specs:** `WalkSpeed = 22.0`, `JumpHeight = 8.0`, `Gravity = 160.0` → waktu udara datar ≈ `0.63s` → jangkauan lompatan datar maksimal ≈ **`13.9–15.5` studs** (tanpa Dash/Roll).
- **Temuan utama sebelum Phase 10C:**
  1. **Gap terlalu rapat:** `Level 5` (`Jump 1–4`, `Jump 5–8`) hanya **`4.0` studs** tepi-ke-tepi; `Level 6` (`Jump 4–9`) hanya **`7.0` studs**; `Tile_1–3` hanya **`2–4` studs**.
  2. **Obstacle bisa di-skip:**
     - `Level 5.StoneMover_L5`: celah `Jump 4 → Jump 5` hanya `12.0` studs (bisa dilompati langsung).
     - `Level 5.RotBeam_L5` & `Level 9.LogicRotBeam_L9`: lebar `12.0` studs di atas dek `24.0` studs (**bypass samping `6.0` studs** di kiri & kanan).
     - `Level 6.MazeWallMover_L6`: lebar `8.0` studs di atas dek `24.0` studs (mudah dilewati samping).
     - `Level 7.Piston_L7_1` & `Piston_L7_2`: berada di **samping jalur utama** (`X = -188.7` & `-157.7`), sejajar platform statis → 100% bisa di-skip.
     - `Level 7.LabBarrier_1` (`TimedLaser`): tinggi hanya `1.2` studs & lebar `18.0` di dek `20.0` (mudah dilompati).
     - `Level 8.CircusMover_L8` & `CircusTile_1` (serta `Level 9.LogicMover_L9` & `LogicTile_1`): **bersebelahan di Z yang sama** (bisa memilih jalur pintas).
  3. **Transisi `Level 5 → Level 6`:** Pad bypass di sekitar `Workspace.Finish` (`Z = -413.2`) belum lengkap.

---

## 2. Rekonstruksi Spacing & Obstacle Enforcement

| Level | Perubahan Spacing & Jalur Pintas yang Ditutup | Bukti Jarak / Lebar Akhir |
|---|---|---|
| **Level 5** (Medium) | `RotBeam_L5` diperlebar ke `23.0` studs; `Tile_1–3` dijarakkan; `Jump 1–8` dijeda `10–12` studs; **`StoneMover_L5`** diwajibkan | Side bypass beam `0.5` studs; celah `Jump 4 → Jump 5` **`26.0` studs** |
| **Level 6** (Medium–Hard) | `MazeWallMover_L6` diperlebar ke `14.0` studs; `Jump 4–9` dijeda lebih lapang | Deck `24.0` studs, wall `14.0` studs; `Jump 4–9` ritme naik-turun `344.0–352.0` |
| **Level 7** (Hard) | **`Piston_L7_1`** dipindah inline setelah `LabMovingPlatform_1`; **`Piston_L7_2`** dipindah inline antara `Jump 7–8`; **`LabBarrier_1`** dipertinggi `5.5` studs & lebar penuh `22.0` studs; `LabDisappear_1` di celah wajib | `Jump 2→3` **`40.0` studs**; `Jump 3→4` **`24.0` studs**; `Laser` **`22.0 × 5.5`**; `Jump 7→8` **`18.0` studs** |
| **Level 8** (Hard) | `CircusPendulum_L8` di tengah celah wajib; **`CircusMover_L8` & `CircusTile_1` disusun berurutan (bukan sejajar)** | `Jump 2→3` **`18.0` studs**; `Jump 5→6` **`38.0` studs** |
| **Level 9** (Very Hard) | `LogicRotBeam_L9` diperlebar ke `23.0` studs; **`LogicMover_L9` & `LogicTile_1` disusun berurutan (bukan sejajar)** | Side bypass beam `0.5` studs; `Jump 5→6` **`38.0` studs** |
| **Level 10** (Final) | Digeser rigid mengikuti L9 + **`GrandBridge` tetap flush `0.0` studs** dengan `Level 10.End` (VictoryIsland tidak diubah) | `FinalMover_L10` gap **`19.5` studs**; `L10.End → GrandBridge = 0.0` studs |
| **Transisi** | `ObstacleTransitions` dibangun ulang lengkap, termasuk jalur aman mengitari sisi kanan `Workspace.Finish` (`X = -147.2, Z = -413.2`) | `Workspace.Finish` tetap utuh |

**Perbaikan Overlap Geometris:**
- `Piston_L7_2` dipisahkan dari `Jump 7` (celah bersih `6.0` studs dari `Jump 7` dan `Jump 8`).
- `LabBarrier_1`, `MazeWallMover_L6`, NPC L5/L8, `Checkpoint_L10_Mid/PreExam`, `FinalExamStation_L10`, dan `QuizGate_L10_Victory` diangkat `0.1–0.2` studs agar duduk bersih tanpa penetrasi Y.

---

## 3. Hasil Pengujian

| Pemeriksaan | Status | Bukti Aktual |
|---|---|---|
| Live `ObstacleController` (12/12 obstacle dinamis) | **PASS** | `TOTAL ACTIVE: 12 / 12`, seluruhnya **`NoSafePoint = true`**: `StoneMover_L5`, `RotBeam_L5`, `MazeWallMover_L6`, `LabMovingPlatform_1`, `Piston_L7_1`, `Piston_L7_2`, `LabBarrier_1`, `CircusPendulum_L8`, `CircusMover_L8`, `LogicRotBeam_L9`, `LogicMover_L9`, `FinalMover_L10` |
| Exploitability check (static gap/width) | **PASS** | Tidak ada celah skip `< 18` studs pada obstacle wajib dan side bypass rotating beam `0.5` studs |
| Visual Screenshot (`P10C_L5_StoneMover`, `P10C_L7_PhysicsObstacles`, `P10C_L9_SequentialMover`) | **PASS** | Jalur lapang, obstacle jelas terlihat dari POV pemain, mengarah langsung ke Grand Victory Island |
| Console error baru | **PASS** | `0` error baru |
| Preservation (`Level 1–4`, `QuestionBank`, `EduSystem`, `VictoryIsland`, `Finish`) | **PASS** | Tidak ada yang diubah / dihapus |
| Full manual playtest walkthrough pasca-10C | **NOT TESTED** | Disarankan developer melakukan 1× run manual penuh untuk memvalidasi *feel* lompatan sebelum Publish |
| Cloud DataStore Live / Multiplayer | **BLOCKED / NOT TESTED** | `StudioAccessToApisNotAllowed` / belum diuji 2–4 client |
