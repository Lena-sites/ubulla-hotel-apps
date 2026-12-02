# UBULLA Hotel and Resort

UBULLA Hotel and Resort adalah aplikasi pemesanan hotel berbasis Flutter yang dirancang untuk memudahkan pengguna dalam mencari hotel, melihat informasi dan fasilitas hotel, serta melakukan pemesanan kamar secara praktis.

Aplikasi ini memiliki tiga jenis pengguna, yaitu **Customer, Partner, dan Admin**, dengan fitur dan hak akses yang berbeda sesuai perannya.

## Fitur Utama

### Customer
- **Splash and Onboarding Screen**: Tampilan pengenalan aplikasi bagi pengguna baru.
- **Authentication**: Registrasi dan login menggunakan email/password maupun Google, serta reset password.
- **Home Page**: Menampilkan rekomendasi hotel dan hotel yang baru dipesan.
- **Hotel Search**: Mencari hotel berdasarkan nama hotel, kota, dan negara, serta menerapkan filter harga.
- **Hotel Details**: Menampilkan informasi hotel, foto, fasilitas, lokasi, dan tipe kamar.
- **Favorites**: Menyimpan hotel ke daftar favorit.
- **Room Booking**: Melakukan pemesanan dengan menentukan tanggal check-in, check-out, jumlah tamu, dan jumlah kamar.
- **Payment**: Memilih metode pembayaran dan melihat status transaksi.
- **E-Ticket**: Menampilkan tiket digital (bisa di-downlaod) beserta QR Code sebagai informasi pemesanan untuk keperluan check-in.
- **Booking History**: Melihat riwayat dan status pemesanan.
- **User Profile**: Mengelola informasi personal akun, foto profil, dan mengganti password.
- **Dark Mode**: Mengubah tampilan aplikasi antara tema terang dan gelap.
- **Help and Support**: Melaporkan jika ada kendala selama penggunaan aplikasi.

### Partner
- **Become A Partner**: Mengajukan pendaftaran sebagai partner hotel.
- **Partner Dashboard**: Tampilan utama partner.
- **My Hotels**: Melihat dan mengelola hotel yang dimiliki, seperti menambahkan hotel baru, mengubah informasi hotel, mengelola foto, fasilitas, dan tipe kamar.
- **Reservation Reports**: Melihat laporan pemesanan hotel beserta informasi customer, kamar, tanggal menginap, dan status transaksi.
- **Partner Profile**: Mengelola informasi profil dan password akun partner.
- **Help and Support**: Melaporkan jika ada kendala selama penggunaan aplikasi.

### Admin
- **Admin Dashboard**: Tampilan utama admin.
- **Partner Approval**: Meninjau dan menyetujui atau menolak pengajuan partner.
- **Hotel Management**: Mengelola data hotel dan status ketersediaannya.
- **Customer Management**: Melihat dan mengelola data pengguna aplikasi.
- **Partner Management**: Melihat informasi partner yang terdaftar.
- **Payment Method Management**: Mengelola ketersediaan metode pembayaran.

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Framework pengembangan aplikasi |
| Dart | Bahasa pemrograman |
| Supabase | Backend, database, authentication, dan storage |
| Supabase PostgreSQL | Penyimpanan data aplikasi |
| Supabase Storage | Penyimpanan foto hotel dan profil |
| Google OAuth | Autentikasi menggunakan akun Google |
| OpenStreetMap | Menampilkan peta dan lokasi hotel |
| Geoapify | Mendukung pengambilan data lokasi hotel |

## Struktur Pengguna

- **Customer**: Mencari hotel, melakukan pemesanan, dan mengelola akun.
- **Partner**: Mengelola informasi hotel, menambah hotel (jika ada) dan melihat laporan reservasi.
- **Admin**: Mengelola data hotel, customer, dan pengajuan partner.

## Cara Menjalankan Project

1. **Clone repository**
   ```bash
   git clone https://github.com/Lena-sites/ubulla-hotel-apps.git
   ```

2. **Masuk ke direktori project**
   ```bash
   cd hotelapps
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Konfigurasi Supabase**

   Pastikan konfigurasi Supabase URL dan Anon Key sudah disesuaikan dengan project Supabase yang digunakan.

5. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

   Untuk menjalankan aplikasi melalui browser Microsoft Edge:
   ```bash
   flutter run -d edge --web-port 5000
   ```

## Repository

GitHub: https://github.com/Lena-sites/ubulla-hotel-apps

---

**UBULLA Hotel and Resort** — Your Stay, Your Comfort.