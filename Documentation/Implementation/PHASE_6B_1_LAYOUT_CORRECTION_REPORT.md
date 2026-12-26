# Phase 6B.1 Spatial Layout Correction Report (Level 5–10)

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Phase:** Fase 6B.1 — Koreksi Layout Spasial Level 5–10  
**Tanggal:** 2026-12-25  

---

## 1. Penyebab Overlap pada Audit Spasial Awal

Hasil perhitungan Axis-Aligned Bounding Box (AABB) seluruh `BasePart` menunjukkan:
- **Level 4 (`LOCKED`):** `Z = -8.3 .. 85.8`
- **Level 5:** `Z = -88.2 .. 103.8` → **overlap 112.1 studs dengan Level 4**
- **Level 6:** `Z = -168.2 .. -79.5` → **overlap 8.8 studs dengan Level 5**
- **Level 7:** `Z = -248.3 .. -159.5` → **overlap 8.7 studs dengan Level 6**
- **Level 8:** `Z = -328.3 .. -239.5` → **overlap 8.9 studs dengan Level 7**
- **Level 9:** `Z = -408.3 .. -319.5` → **overlap 8.9 studs dengan Level 8** & **overlap 3.0 studs dengan `Workspace.Finish`** (`Z = -421.3 .. -405.3`)
- **Level 10:** `Z = -572.0 .. -425.0` → jarak hanya **3.6 studs** dari `Workspace.Finish`

---

## 2. Solusi: Translasi Rigid Berurutan (Gap 40 Studs)

Area `Z < -420` (di luar Level 5–10) diverifikasi kosong. Seluruh isi masing-masing folder `Level 5`–`Level 10` ditranslasi sebagai **satu kesatuan rigid** sepanjang sumbu **−Z** mulai 40 studs setelah tepi `Workspace.Finish` (`minZ = -421.2`):

| Level | Part Dipindah | Delta Z | AABB Sebelum (`minZ .. maxZ`) | AABB Sesudah (`minZ .. maxZ`) | Panjang (Z) |
|---|---:|---:|---|---|---:|
| **Level 5** | 53 | `-565.1` | `-88.2 .. 103.8` | **`-653.3 .. -461.3`** | 192.0 |
| **Level 6** | 25 | `-613.8` | `-168.2 .. -79.5` | **`-782.0 .. -693.3`** | 88.7 |
| **Level 7** | 21 | `-662.5` | `-248.3 .. -159.5` | **`-910.7 .. -822.0`** | 88.7 |
| **Level 8** | 22 | `-711.2` | `-328.3 .. -239.5` | **`-1039.4 .. -950.7`** | 88.7 |
| **Level 9** | 22 | `-759.9` | `-408.3 .. -319.5` | **`-1168.0 .. -1079.4`** | 88.6 |
| **Level 10** | 33 | `-783.0` | `-572.0 .. -425.0` | **`-1355.0 .. -1208.0`** | 147.0 |

---

## 3. Hasil Validasi Akhir

- **Intersection antar-level (`Level 4`, `Finish`, `Level 5–10`):** **`0` overlap (`overlaps = []`)**.
- **Jarak antar-AABB (target minimal 30 studs):**
  - `Workspace.Finish` → `Level 5`: **`40.0` studs**
  - `Level 5` → `Level 6`: **`40.0` studs**
  - `Level 6` → `Level 7`: **`40.0` studs**
  - `Level 7` → `Level 8`: **`40.0` studs**
  - `Level 8` → `Level 9`: **`40.0` studs**
  - `Level 9` → `Level 10`: **`40.0` studs**
- **`Workspace.Finish`:** tidak berubah (`X = -173.2, Y = 346.3, Z = -413.3`).
- **Level 1–4 & seluruh script Fase 1–5:** tidak diubah.
- **Playtest orientasi `Start → End` (semua menuju `−Z`):**
  - Level 5: `Start Z = -468.3` → `End Z = -646.3` (`OK`)
  - Level 6: `Start Z = -696.3` → `End Z = -775.0` (`OK`)
  - Level 7: `Start Z = -825.0` → `End Z = -903.7` (`OK`)
  - Level 8: `Start Z = -953.7` → `End Z = -1032.4` (`OK`)
  - Level 9: `Start Z = -1082.4` → `End Z = -1161.0` (`OK`)
  - Level 10: `Start Z = -1213.0` → `End Z = -1347.0` (`OK`)
- **Screenshot verifikasi:** overview, side view, close-up Level 5, dan close-up Level 10 telah diambil dan diperiksa secara visual — keenam level tampak terpisah bersih dengan ruang aman yang konsisten.

> *Catatan untuk Fase 6B.2:* karena jarak antar-level kini 40 studs, perpindahan antar-level nantinya dapat memakai teleport/portal `RequestTeleport` dari `LevelService` (sesuai sistem yang sudah disiapkan pada Fase 3) atau jembatan penghubung khusus bila diinginkan.
