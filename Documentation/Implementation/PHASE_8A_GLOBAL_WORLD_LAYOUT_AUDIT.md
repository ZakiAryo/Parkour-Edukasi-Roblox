# Phase 8A — Global World Layout Audit & Redesign Plan (Read-Only)

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Jenis:** Audit Tata Letak Global *(READ-ONLY — Tidak ada posisi, ukuran, rotasi, parent, atau script yang diubah)*  
**Tanggal:** 2026-12-26  

---

## 1. Kondisi Global Saat Ini

- **Global Playable Span:** **`886.6 × 396.9 × 1,455.7` studs** (`X: -682.7 .. 203.8`, `Y: -36.5 .. 360.4`, `Z: -1355.0 .. 100.7`).
- **Tangkapan visual konsisten (2 sudut):**
  - *Top-Down Global (`P8A_TopDown_Global`):* `Level 1–4` membentuk jalur lebar berbentuk huruf **U/L** di sisi kanan, sementara `Finish` + `Level 5–10` memanjang lurus sebagai satu garis tipis ke arah **−Z** di luar lingkaran horizon putih.
  - *Side Elevation Global (`P8A_SideElevation_Global`):* terlihat jelas kenaikan bertahap `Start Point` (`Y≈0`) → `L1` (`Y=0..66`) → `L2` (`Y=58..157`) → `L3` (`Y=113..257`) → lonjakan **`+86` studs** ke `L4` (`Y=343..351`), lalu `Finish` & `L5–L10` rata di `Y≈346`.

| Kelompok | Parts | AABB Min | AABB Max | Ukuran (`X×Y×Z`) |
|---|---:|---|---|---|
| `Start Point` | 2.943 | `(-113.1, -36.5, -39.3)` | `(17.0, 30.5, 100.7)` | `130.0 × 67.0 × 140.0` |
| `Level 1` | 80 | `(-520.0, 0.0, -106.8)` | `(-122.0, 66.0, 45.0)` | `398.0 × 66.0 × 151.8` |
| `Level 2` | 489 | `(-682.7, 58.0, -87.8)` | `(-421.1, 156.7, 22.8)` | `261.6 × 98.7 × 110.7` |
| `Level 3` | 1.117 | `(-415.3, 113.0, -43.4)` | `(203.8, 257.3, 12.9)` | `619.2 × 144.4 × 56.3` |
| `Level 4` | 12 | `(-180.2, 342.9, -8.2)` | `(-166.2, 351.4, 85.8)` | `14.0 × 8.5 × 94.0` |
| `Finish` | 1 | `(-181.2, 345.9, -421.2)` | `(-165.2, 346.9, -405.2)` | `16.0 × 1.0 × 16.0` |
| `Level 5` | 56 | `(-183.2, 340.9, -653.2)` | `(-163.2, 357.5, -461.2)` | `20.0 × 16.6 × 192.0` |
| `Level 6` | 32 | `(-186.2, 341.9, -781.9)` | `(-160.2, 356.0, -693.2)` | `26.0 × 14.1 × 88.7` |
| `Level 7` | 28 | `(-184.4, 337.8, -910.6)` | `(-161.9, 356.0, -821.9)` | `22.5 × 18.2 × 88.7` |
| `Level 8` | 30 | `(-183.2, 343.9, -1039.3)` | `(-163.2, 359.0, -950.6)` | `20.0 × 15.1 × 88.7` |
| `Level 9` | 27 | `(-183.2, 343.9, -1168.0)` | `(-163.2, 360.0, -1079.3)` | `20.0 × 16.1 × 88.7` |
| `Level 10` | 35 | `(-183.2, 345.9, -1355.0)` | `(-163.2, 360.4, -1208.0)` | `20.0 × 14.5 × 147.0` |

---

## 2. Masalah Tata Letak yang Teridentifikasi

1. **Bukan sekadar perspektif kamera — jaraknya memang nyata:**
   - `Level 4.End` (`Z = -1.2`) ke `Workspace.Finish` (`Z = -413.2`) berjarak **`412` studs ruang kosong**.
   - `Level 5–10` memanjang lurus **`894` studs** ke arah `−Z` dengan lebar hanya `20–26` studs.
2. **Kontras bentuk & elevasi:** `Level 1–3` padat dan organik (melebar di sumbu X/Z), sedangkan `Level 4–10` sangat ramping dan mengambang tinggi (`Y = 346`) tanpa dasar pulau/lingkungan pemersatu.
3. **Aset dekoratif root `Workspace`:** 16 model `animal-*` (sekitar L1–L2), 9 planet (dekat L4), dan `Workspace.Model` (`Baseplate` yatim) di `(0, -1024, 0)`.

---

## 3. Evaluasi 4 Alternatif Global Layout

| Alternatif | Kelebihan | Kekurangan | Kesesuaian dengan Project |
|---|---|---|---|
| **A. Linear World** *(saat ini)* | Sederhana, mudah dipahami | Sangat memanjang (`1.455` studs), tampak kosong di overview | Rendah |
| **B. Hub World + Portal** | Sangat rapi, pemain bisa pilih level terbuka lewat portal | Mengubah nuansa petualangan linear L1–L4 | Sedang |
| **C. Floating Islands Terhubung** | Terlihat utuh seperti 1 game, setiap level punya pulau bertema & siluet kuat | Memerlukan penambahan dasar pulau/awan & penataan ulang L5–L10 | **Tinggi** |
| **D. Central Lobby + Level Islands** *(Rekomendasi)* | `Start Point` menjadi **Lobby Pusat**, `Level 1–4` **tetap di tempat (0 risiko regresi!)**, `Level 5–10` disusun menjadi **busur/grid 2×3 pulau mengambang** berdekatan (jarak 45–60 studs) dengan portal `RequestTeleport` & visual pulau unik per tema | Perlu translasi rigid L5–L10 sekali + base island sederhana (tanpa mengubah gameplay) | **Paling Optimal** |

---

## 4. Rekomendasi Final (Non-Destruktif)

Gunakan **Alternatif D — Central Lobby + Clustered Floating Level Islands**:
- **Pertahankan `Start Point` & `Level 1–4` 100% utuh** (tidak memindahkan, tidak mengubah).
- **Ubah `Level 5–10` dari garis lurus 894 studs menjadi cluster 2×3 pulau mengambang** di sisi timur/utara `Level 4` (mis. `Y ≈ 340`, rentang `Z` kompak `~320 studs`) dengan jarak bersih **50 studs antar-pulau** — tetap 0 overlap dan seluruh 6 level langsung terlihat utuh dalam **1 frame kamera**!
- **Tambahkan slab dasar pulau/trim tipis bertema** di bawah tiap level L5–L10 agar tidak terlihat seperti garis platform tipis yang melayang.
- **Pertahankan seluruh script & sistem (`LevelService`, `CheckpointSystem`, `QuizService`, `RewardService`, 200 soal)** — tidak ada perubahan kode yang diperlukan karena teleport sudah berbasis `Level X.Start`.

---

## 5. Risiko & Dampak Perubahan

- **Risiko rendah** bila hanya melakukan translasi rigid `Level 5–10` + base island dekoratif (`CanCollide` aman / `Anchored = true`).
- **Yang wajib diuji ulang setelah eksekusi (bila disetujui):** AABB 0 overlap, jarak teleport `L4 → L5 → ... → L10`, `Checkpoint` L5–L10, dan screenshot overview baru.
- **Status:** **Tidak ada perubahan dilakukan pada Fase 8A.** Menunggu persetujuan user untuk melanjutkan atau tidak.
