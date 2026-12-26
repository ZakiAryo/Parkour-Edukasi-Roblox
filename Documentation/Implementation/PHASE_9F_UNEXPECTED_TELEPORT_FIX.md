# PHASE 9F — Unexpected Player Teleportation on Yellow Platform Investigation & Fix

**Tanggal:** 2026-12-26  
**Place:** `Parkour Game` (`placeId: 112273493647714`, `universeId: 10787527428`, tidak di-Publish)  
**Status Fase 9F:** **`PASS (Live Playtest Verified)`**

---

## 1. Root Cause yang Ditemukan

Hasil audit seluruh platform kuning di Level 5–10 dan seluruh script yang menulis `HumanoidRootPart.CFrame`:
- Tidak ada script tersembunyi di dalam platform kuning mana pun.
- Seluruh `AnswerPlatform` (L7 & L8) menggunakan `WrongAction = "feedback"` (tidak pernah memicu teleport).
- **Penyebab sebenarnya:** `ServerScriptService.EduSystem.Services.LevelService` di dalam `setupFinishPart` memanggil **`LevelService.teleportToLevel(player, levelId + 1)` secara otomatis `0.6` detik** setelah pemain menyentuh platform `End` bertag `LevelFinish` (yang berwarna **kuning/emas** di `Level 5.End`, `Level 7.End`, dan `Level 10.End`, sama seperti platform parkour biasa tanpa peringatan teleport).
- Karena lintasan sudah tersambung fisik lewat `ObstacleTransitions`, auto-teleport `0.6s` tersebut terasa sebagai teleport mendadak ke depan saat menginjak platform kuning.

---

## 2. Perbaikan yang Diterapkan

Hanya memodifikasi **`ServerScriptService.EduSystem.Services.LevelService`** (tanpa mengubah desain Level 1–4, QuestionBank, DataStore schema, reward, gacha, atau progression):
- Menghapus `task.delay(0.6, LevelService.teleportToLevel(player, levelId + 1))` dari `setupFinishPart`.
- Tetap memanggil `completeLevel(player, levelId, "level_finish")` sehingga **progression, XP, score, coin, dan unlock level berikutnya tetap berjalan normal**.
- Mengirim notifikasi toast ramah melalui `GateStateChanged`:
  `"Level X selesai! Level X+1 terbuka — lanjutkan ke depan!"`
- Fungsi manual `LevelService.teleportToLevel` / `RequestTeleport` tetap utuh dan aman.

---

## 3. Hasil Regression Test Live Playtest

| Platform | Posisi Awal (`p0`) | Posisi Akhir (`p1`) | Perpindahan (`delta`) | Teleport? | Status |
|---|---|---|---:|---|---|
| `Level 5.Jump 4` (kuning normal) | `(-173.2, 348.4, -188.0)` | `(-173.2, 348.4, -188.0)` | `0.00 studs` | `false` | **PASS** |
| `Level 5.End` (kuning `LevelFinish`) | `(-173.2, 347.8, -262.0)` | `(-173.2, 347.8, -262.0)` | `0.00 studs` | `false` | **PASS** |
| `Level 7.End` (kuning `LevelFinish`) | `(-173.2, 347.8, -954.0)` | `(-173.2, 347.8, -954.0)` | `0.00 studs` | `false` | **PASS** |
| `Level 7.AnswerPlat_L7_1` (salah) | `(-186.7, 348.6, -835.0)` | `(-186.7, 348.6, -835.0)` | `0.00 studs` | `false` | **PASS** |
| `Level 7.AnswerPlat_L7_2` (benar) | `(-177.7, 348.6, -835.0)` | `(-177.7, 348.6, -835.0)` | `0.00 studs` | `false` | **PASS** |

- `NoSafePoint` pada seluruh `AnswerPlatform` tetap utuh.
- Progression `completeLevel` & `unlockedLevel` tetap aktif (terverifikasi pada Fase 9E.1).
- Tidak ada script existing yang dihapus dan tidak ada perubahan pada `Level 1–4`.
