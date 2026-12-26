# Spatial Connectivity Audit Report (Read-Only)

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Jenis:** Audit Konektivitas Spasial *(READ-ONLY — Tidak ada posisi, ukuran, rotasi, parent, atau script yang diubah)*  
**Tanggal:** 2026-12-25  

---

## 1. Ringkasan Koordinat Utama (`X, Y, Z`)

| Area / Level | Parts | AABB Min | AABB Max | `Start` | `End` | Checkpoint |
|---|---:|---|---|---|---|---|
| `Start Point` | 2.943 | `(-113.1, -36.5, -39.3)` | `(17.0, 30.5, 100.7)` | — | — | — |
| `Checkpoint_StopPoint` | 1 | — | — | — | — | `(-514.0, 58.7, -78.0)` |
| **Level 1** | 80 | `(-520.0, 0.0, -106.8)` | `(-122.0, 66.0, 45.0)` | *(existing)* | *(existing)* | `(-514.0, 58.5, -78.0)` |
| **Level 2** | 489 | `(-682.7, 58.0, -87.8)` | `(-421.1, 156.7, 22.8)` | *(existing)* | *(existing)* | — |
| **Level 3** | 1.117 | `(-415.3, 113.0, -43.4)` | `(203.8, 257.3, 12.9)` | *(existing)* | *(existing)* | `(197.8, 256.8, -17.8)` |
| **Level 4** | 12 | `(-180.2, 342.9, -8.2)` | `(-166.2, 351.4, 85.8)` | `(-173.2, 343.4, 78.8)` | `(-173.2, 344.4, -1.2)` | — |
| **`Workspace.Finish`** | 1 | — | — | — | `(-173.2, 346.4, -413.2)` | — |
| **Level 5** | 56 | `(-183.2, 340.9, -653.2)` | `(-163.2, 357.5, -461.2)` | `(-173.2, 344.4, -468.2)` | `(-173.2, 342.4, -646.2)` | `(-173.2, 344.6, -521.0)` |
| **Level 6** | 32 | `(-186.2, 341.9, -781.9)` | `(-160.2, 356.0, -693.2)` | `(-173.2, 343.0, -696.2)` | `(-173.2, 342.4, -774.9)` | `(-173.2, 343.6, -734.9)` |
| **Level 7** | 28 | `(-184.4, 337.8, -910.6)` | `(-161.9, 356.0, -821.9)` | `(-173.2, 343.0, -824.9)` | `(-173.2, 344.4, -903.6)` | `(-173.2, 341.9, -863.6)` |
| **Level 8** | 30 | `(-183.2, 343.9, -1039.3)` | `(-163.2, 359.0, -950.6)` | `(-173.2, 345.0, -953.6)` | `(-173.2, 346.4, -1032.3)` | `(-173.2, 346.9, -992.3)` |
| **Level 9** | 27 | `(-183.2, 343.9, -1168.0)` | `(-163.2, 360.0, -1079.3)` | `(-173.2, 346.0, -1082.3)` | `(-173.2, 346.4, -1161.0)` | `(-173.2, 345.9, -1121.0)` |
| **Level 10** | 35 | `(-183.2, 345.9, -1355.0)` | `(-163.2, 360.4, -1208.0)` | `(-173.2, 346.4, -1213.0)` | `(-173.2, 346.5, -1347.0)` | `(-173.2, 347.0, -1275.0)` & `(-173.2, 347.0, -1323.0)` |

---

## 2. Jarak Antar-Level (`End` → `Start`)

| Transisi | Jarak Pusat-ke-Pusat (studs) | Evaluasi |
|---|---:|---|
| **`Level 4.End` → `Workspace.Finish`** | **`412.0`** | **Terlalu jauh secara visual**, karena `Level 5–10` digeser ke belakang `Workspace.Finish` saat Fase 6B.1 untuk mencegah overlap 112.1 studs dengan `Level 4`. |
| **`Level 4.End` → `Level 5.Start`** | **`467.0`** | **Jauh secara visual**; jika tidak memakai teleport dari `L4.End`, pemain tidak dapat melompatinya. |
| `Workspace.Finish` → `Level 5.Start` | **`55.0`** | Gap aman (40 studs antar-AABB) sesuai desain teleport. |
| `Level 5.End` → `Level 6.Start` | **`50.0`** | Sesuai desain teleport progression (40 studs antar-AABB). |
| `Level 6.End` → `Level 7.Start` | **`50.0`** | Sesuai desain teleport progression (40 studs antar-AABB). |
| `Level 7.End` → `Level 8.Start` | **`50.0`** | Sesuai desain teleport progression (40 studs antar-AABB). |
| `Level 8.End` → `Level 9.Start` | **`50.0`** | Sesuai desain teleport progression (40 studs antar-AABB). |
| `Level 9.End` → `Level 10.Start` | **`52.0`** | Sesuai desain teleport progression (40 studs antar-AABB). |

---

## 3. Objek di Luar Folder Level (30 Item Root Workspace)

- **Tidak ada objek `Level 5–10` yang tertinggal** setelah translasi Fase 6B.1 — seluruh part di dalam folder `Level 5`–`Level 10` berpindah utuh sebagai satu kesatuan.
- 30 objek di root `Workspace` seluruhnya merupakan aset existing pra-audit:
  - **16 model `animal-*`** di sekitar `X = -713 .. -442, Y = 6 .. 13` (dekat area `Level 1–2`).
  - **9 part/model planet** (`Mercury`, `Venus`, `Earth` ×2, `Mars`, `Jupiter`, `Saturn`, `Uranus`, `Planet`) di sekitar `Y = 272 .. 336, Z = 87 .. 122` (dekat area `Level 4`).
  - **`Obby Part` & `Obby Stair`** di `(212.5, 265..269, -19..40)` (dekat `Level 3.Checkpoint`).
  - **1 `Model` jauh di bawah dunia:** `(0.0, -1024.0, 0.0)` (`distFromOrigin = 1024.0` studs) — kemungkinan objek sisa template/free-model.
  - **1 `Model`** di `(-61.6, 3.0, 26.5)` (dekat `Start Point`).

---

## 4. Temuan Visual dari Screenshot

1. **Gap besar `Level 4` ↔ `Finish` ↔ `Level 5` (`412` / `467` studs):** ini penyebab utama map terlihat sangat berjauhan di tampilan overview.
2. **Jarak antar `Level 5–10` (`50–52` studs `End → Start`):** rapi, sejajar di sumbu `X = -173.2`, dan memang dirancang untuk **teleport progression** via `LevelService`.
3. **Temuan Tambahan — `BillboardGui` tanpa `MaxDistance`:** label di `Quizzes` (`Quiz Gate: Sejarah`, `Arah: R`, `Pola 3`, `4: Cahaya`, dsb.) memakai ukuran pixel tetap (`140×36`) tanpa batas `MaxDistance`, sehingga saat kamera menjauh label terlihat raksasa dan saling menumpuk secara visual. *(Mudah dirapikan dengan menambahkan `MaxDistance = 45` jika disetujui.)*

---

## 5. Rekomendasi (Menunggu Persetujuan — Belum Dieksekusi)

1. **Jika ingin `L4 → L5` tetap terhubung lewat gameplay:** tambahkan portal/trigger teleport di `Level 4.End` menuju `Level 5.Start` *(tanpa memindahkan `Level 4` atau `Workspace.Finish`)*.
2. **Rapikan `BillboardGui` pada `Level 5–10.Quizzes`:** tambahkan `MaxDistance = 45` agar overview kamera bersih tanpa label raksasa yang bertumpuk.
3. **Periksa `Model` di `(0, -1024, 0)`:** pastikan apakah memang tidak terpakai sebelum dihapus.
