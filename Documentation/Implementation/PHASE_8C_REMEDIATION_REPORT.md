# Phase 8C Remediation Report — Global World Visual Redesign

**Project:** Parkour Game (`placeId: 112273493647714`)  
**Scope:** Eliminasi visual platform putih raksasa, redesign siluet 10 pulau mengambang, `CentralHub` melingkar dengan 10 portal marker, atmosfer & awan langit  
**Tanggal:** 2026-12-26  

---

## 1. Penyebab Platform Putih Raksasa (Hasil Audit Tahap 1)

| Objek | Ukuran | Posisi | Dampak Visual | Tindakan Aman |
|---|---|---|---|---|
| **`Workspace.Model.Baseplate`** | **`2048 × 2048 × 2048`** | **`(0.0, -1024.0, 0.0)`** *(permukaan atas tepat di `Y = 0`)* | Membentuk cakram/lantai putih brick raksasa yang mendominasi seluruh horizon di bawah `Level 1–10`. | **Tidak dihapus** & `CanCollide = true` tetap dipertahankan demi keamanan `Start Point`; disetel **`Transparency = 1` & `CastShadow = false`**. |

*(Spawn aktif: `Workspace.Model.Model.Model.SpawnLocation` di `(-61.6, 3.0, 26.5)`.)*

---

## 2. Perubahan Visual yang Dilakukan

1. **10 Sculpted Multi-Tier Floating Islands (`Workspace.FloatingIslands.Island_Level1..10`):**
   - Mengganti papan persegi polos dengan **siluet berlapis meruncing**: `TopDeck`, 4 sisi `RimN/S/W/E` neon tipis, `CliffTier1`, `CliffTier2` (rotasi 12°), `CliffTip` (rotasi 35°), dan 2 tonjolan batu samping (`Outcrop_L/R` miring).
   - Seluruh part: **`Anchored = true`**, **`CanCollide = false`**, **`NoSafePoint = true`**.
2. **`CentralHub` Melingkar (`(-390, 336, -65)`):**
   - Siluet pulau **lingkaran marble putih** (`HubDisc`, `CanCollide=true`, `NoSafePoint=true`) dengan cincin neon emas (`HubGoldRing`) dan batu bawah meruncing (`HubRock1`, `HubRockTip`).
   - Monumen arch `"EDU PARKOUR HUB — Level 1–10"`.
   - **10 `PortalMarker_L1..L10`** tersusun melingkar sesuai warna tema tiap level dengan label `BillboardGui` (`MaxDistance = 70`).
3. **Atmosfer & Kedalaman Dunia:**
   - **12 batu melayang (`AmbientFloatingRocks`)** tersebar di sekitar archipelago (`Anchored=true`, `CanCollide=false`, `NoSafePoint=true`).
   - Menambahkan **`Clouds`** di `Workspace.Terrain` (`Cover=0.55`, `Density=0.55`) dan menyelaraskan `Lighting.Atmosphere`.

---

## 3. Verifikasi Keamanan Gameplay

- **`Level 1–4` (`515` joints/constraints, `38` scripts):** **tidak diubah/digeser**.
- **`Level 5–10` gameplay, `Quiz`, `Checkpoints`, `Workspace.Finish`:** **tidak diubah**.
- **`DataStore`, `QuestionBank` (200 soal), `LevelService`, `CheckpointSystem`, `FallDetection`, `CoinsScript`, `QuizGachaSystem`, `Platformer`:** **tidak diubah**.
- **Screenshot terverifikasi:**
  - `P8CR_GlobalOverview`: platform putih raksasa **hilang 100%**; seluruh 10 pulau + Central Hub + floating rocks tampil sebagai satu archipelago yang utuh.
  - `P8CR_TopDown`: komposisi bersih dan terpisah jelas di atas langit biru berawan.
  - `P8CR_CentralHub`: pulau bundar marble/emas dengan 10 portal marker sangat menonjol & jelas.
  - `P8CR_SculptedSideSilhouette`: bawah pulau berlapis batu meruncing dan tonjolan tebing samping terlihat natural.

*(Catatan: pengujian live playtest ulang multiplayer & DataStore cloud tetap berstatus `NOT TESTED` / `BLOCKED` seperti pada Fase 7B–7C.)*
