# Spatial Connectivity Fix Report — Level 4 → Level 5

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Scope:** Transisi `Level 4.End → Level 5.Start`, `BillboardGui.MaxDistance`, dan audit `Workspace.Model` di `(0, -1024, 0)`  
**Tanggal:** 2026-12-26  

---

## 1. Audit Awal (`Level 4.End`, `Workspace.Finish`, & Model Terisolasi)

- **`Workspace["Level 4"].End`:** `Part` (`14×1×14`) di `(-173.2, 344.4, -1.2)`, **0 script, 0 child, 0 tag, 0 attribute** → tidak ada konflik.
- **`Workspace.Finish`:** `Part` (`16×1×16`) di `(-173.2, 346.4, -413.2)`, **0 script, 0 child, 0 tag, 0 attribute** → tidak diubah.
- **`Workspace.Model` di `(0, -1024, 0)` (tidak dihapus / tidak dipindah):**
  - Pivot: `(0.0, -1021.9, 0.0)`
  - Isi: **1 descendant saja** (`Baseplate`, `Part`).
  - Script: **0**.
  - **Rekomendasi terpisah:** merupakan sisa baseplate template lama yang tidak dipakai oleh `EduSystem` maupun level mana pun; aman dihapus kapan pun jika kamu menyetujui pembersihan.

---

## 2. Perubahan yang Dilakukan

| Instance / Area | Perubahan | Dampak |
|---|---|---|
| `Workspace["Level 4"].End` | Ditambahkan tag `CollectionService` **`LevelFinish`** dan attribute **`LevelId = 4`**. | Menggunakan ulang listener `LevelService` existing (validasi `unlockedLevel >= 4`, cooldown `2.0s`, reward anti-duplikat, lalu teleport aman ke `Level 5.Start` + 4 studs ke atas). **0 script baru, 0 RemoteEvent duplikat.** |
| **`27` `BillboardGui`** di `Workspace.Level 5..10.Quizzes` | Disetel **`MaxDistance = 45`**. | Ukuran, posisi, font, warna, dan desain GUI tidak diubah. Tampilan overview kamera kini bersih tanpa label raksasa saling menumpuk. |

**Tidak diubah:** posisi/ukuran `Level 1–4`, koordinat `Level 5–10`, `Workspace.Finish`, `DataStore`, `QuizService`, `RewardService`, script existing, maupun `Workspace.Model` di `(0, -1024, 0)`.

---

## 3. Hasil Pengujian (Live Playtest — 1 Client)

| # | Skenario Uji | Status | Bukti |
|---|---|---|---|
| 1 | Pemain belum memenuhi progression (`unlockedLevel = 1`) di `Level 4.End` | **PASS** | `lockedPlayerRejected = true` (`level_locked`) & `lockedTpRejected = true` (`level_locked`) |
| 2 | Pemain memenuhi syarat (`unlockedLevel = 4`) menyelesaikan Level 4 → unlock Level 5 | **PASS** | `level4CompletedUnlocked5 = true` |
| 3 | Pemain berpindah aman ke `Level 5.Start` (tidak di dalam obstacle) | **PASS** | `teleportedToL5Start = true`, `distToL5Start = 4.0 studs` |
| 4 | Checkpoint Level 5 terhubung & tetap bekerja | **PASS** | `cpL5Connected = true` |
| 5 | Koordinat `Level 5–10` tidak berubah (`Level 5.Start Z = -468.2`) | **PASS** | Identik |
| 6 | `Workspace.Finish` utuh di `Z = -413.2` | **PASS** | `finishUntouched = true` |
| 7 | Seluruh 27 `BillboardGui` memiliki `MaxDistance = 45` | **PASS** | `billboardWrongMaxDistanceCount = 0` + screenshot overview bersih |
| 8 | `Workspace.Model` `(0, -1024, 0)` tetap utuh | **PASS** | `strayModelStillPresent = true` |
| 9 | Error baru di Console | **PASS** | `0` error dari `EduSystem` |
| 10 | Multiplayer 2+ client live | **NOT TESTED** | Membutuhkan Roblox Local Server Multi-Client manual. |
