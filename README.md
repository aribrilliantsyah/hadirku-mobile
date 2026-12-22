<p align="center">
  <img src="assets/brand/hadirku.png" width="96" height="96" alt="Logo Hadirku">
</p>

# Hadirku Mobile

Hadirku Mobile adalah aplikasi Flutter untuk semua karyawan. Dari ponsel, karyawan absen masuk dan pulang, mengajukan izin, dan melihat riwayat. Atasan juga memakai aplikasi ini untuk mengajukan lembur anggota timnya dan menyetujui pengajuan secara bertahap. Data berasal dari [Hadirku API](https://github.com/aribrilliantsyah/hadirku-api).

> Status: desain selesai, layar aplikasi belum dibangun. Proyek Flutter berisi tema merek dan satu layar awal.

## Desain

File desain: [design/hadirku-mobile.figcraft](design/hadirku-mobile.figcraft). Buka dengan FigCraft. Arah visual, warna, dan huruf dijelaskan di [design/DESIGN.md](design/DESIGN.md).

### Semua karyawan

![Masuk, beranda, konfirmasi absen, absen tercatat, di luar radius, sudah masuk](design/preview-karyawan-1.png)

![Riwayat, pengajuan, ajukan izin, detail pengajuan, profil](design/preview-karyawan-2.png)

| Layar | Isi | Endpoint |
| --- | --- | --- |
| Masuk | Username, sandi, satu akun untuk satu ponsel | `POST /auth/login` |
| Beranda | Jam server, jarak ke kantor, absen masuk dan pulang, jatah cuti | `GET /attendance/today`, `GET /dashboard` |
| Konfirmasi absen masuk | Peta radius kantor, jarak, waktu server, pilihan WFO atau WFH | `GET /office` |
| Absen masuk tercatat | Ilustrasi berhasil, mode kerja, status terlambat, jam pulang paling cepat | `POST /attendance/check-in` |
| Di luar radius | Jarak ke kantor dan pilihan berikutnya bila absen WFO ditolak | `POST /attendance/check-in` |
| Riwayat | Presensi satu periode cut-off, saring terlambat, izin, atau lembur | `GET /recap` |
| Pengajuan | Izin milik sendiri dan lembur yang diajukan atasan; cari, saring, muat saat digulir | `GET /submissions?scope=mine` |
| Ajukan izin | Jenis izin, tanggal, alasan, lampiran, urutan persetujuan | `POST /submissions`, `POST /uploads` |
| Detail pengajuan | Tahap persetujuan, batalkan | `GET /submissions/{id}/approvals` |
| Profil | Atasan langsung, kantor, ganti sandi | `GET /me`, `PUT /me/password` |

### Hanya atasan

Tab **Persetujuan** muncul bila akun punya anggota tim (`GET /team` tidak kosong).

![Beranda tim, ajukan lembur, perlu persetujuan, detail persetujuan](design/preview-atasan.png)

| Layar | Isi | Endpoint |
| --- | --- | --- |
| Beranda tim | Kehadiran anggota langsung dan pengajuan yang menunggu | `GET /team`, `GET /approvals` |
| Ajukan lembur | Anggota terpilih, tanggal, jam, alasan; satu pengajuan per anggota | `POST /submissions` dengan `user_id` |
| Pilih anggota | Cari nama atau username, saring status hari ini, pilih semua hasil, muat 20 berikutnya saat digulir | `GET /team?q=&state=&limit=20&offset=` |
| Persetujuan | Pengajuan yang menunggu Anda; cari, saring jenis, muat saat digulir | `GET /approvals` |
| Detail persetujuan | Setujui dan teruskan, atau tolak | `POST /submissions/{id}/decision` |

## Daftar panjang

Daftar yang bisa bertambah banyak (pengajuan, persetujuan, anggota tim) dimuat 20 baris sekaligus. Saat pengguna menggulir dekat ujung daftar, aplikasi meminta halaman berikutnya dengan `offset` = jumlah baris yang sudah ada, dan berhenti saat jumlahnya sama dengan `total` dari API. Pencarian dikirim ke server 300 ms setelah pengguna berhenti mengetik, lalu daftar mulai lagi dari baris pertama. Pilihan anggota tetap tersimpan walaupun kata kuncinya berganti. Riwayat cukup dibatasi satu periode cut-off (paling banyak 31 hari), jadi tidak perlu dimuat bertahap.

## Aturan pengajuan

- Izin (sakit, cuti, acara keluarga) diajukan karyawan sendiri.
- Lembur karyawan yang punya atasan diajukan atasan langsungnya. Atasan dan karyawan tanpa atasan mengajukan lembur sendiri.
- Pengajuan disetujui bertahap oleh setiap atasan, lalu HRD. Jika ditolak di tahap mana pun, pengajuan selesai.

## Menjalankan

Siapkan Flutter 3.44 atau lebih baru.

```sh
flutter pub get
flutter run
```

Ikon memakai [Lucide](https://lucide.dev). Huruf memakai Plus Jakarta Sans; tambahkan berkas fontnya ke `pubspec.yaml` saat layar dibangun.
