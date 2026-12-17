# JAMI — Jadwal Mohammad Idris & Database Tokoh Se-Kota Depok

Paket deployment **GitHub Pages + Supabase (PostgreSQL, Auth, Storage, & RLS)**.

## Isi Repository
- `index.html` — Antarmuka aplikasi web JAMI (logo, favicon, dan gambar samping login sudah tertanam).
- `supabase_schema.sql` — Skema database PostgreSQL lengkap beserta master data 11 kecamatan & 63 kelurahan Kota Depok, aturan **Row Level Security (RLS)**, dan bucket Storage `jami-uploads`.
- `supabase-config.js` — Template konfigurasi `SUPABASE_URL` & `SUPABASE_ANON_KEY`.
- `.github/workflows/deploy.yml` — Workflow otomatis deploy ke **GitHub Pages** setiap ada push ke branch `main`.

## Langkah 1: Siapkan Database di Supabase
1. Daftar / login di [https://supabase.com](https://supabase.com), lalu klik **New Project**.
2. Isi nama project (mis. `jami-depok`), buat password database, dan pilih region **Singapore (`ap-southeast-1`)**.
3. Setelah project aktif, buka menu **SQL Editor → New Query**.
4. Salin seluruh isi file `supabase_schema.sql`, tempel ke editor, lalu klik **Run**.
5. Buka **Project Settings → API**, salin **Project URL** dan **anon public key**.
6. Masukkan kedua nilai tersebut ke dalam file `supabase-config.js`.

## Langkah 2: Buat Akun Pengguna Awal di Supabase
1. Buka menu **Authentication → Users → Add User** di Supabase.
2. Buat akun untuk Prinsipal, Super Admin, Admin Kota, Protokoler, dan Koordinator Lapangan.
3. Salin UUID masing-masing user, lalu daftarkan peran dan `username`-nya ke tabel `public.profiles` lewat SQL Editor:
```sql
insert into public.profiles (id, username, name, role, wilayah, wa, avatar) values
  ('UUID_PRINSIPAL',  'm_idris',      'KH. Mohammad Idris', 'Prinsipal',   'Kota Depok',       '081119452026', 'MI'),
  ('UUID_SUPERADMIN', 'hendra_admin', 'H. Hendra Wijaya',   'Super Admin', 'Sekretariat Kota', '081280001100', 'HW');
```

## Langkah 3: Upload & Deploy ke GitHub Pages
1. Buat repository baru di [https://github.com/new](https://github.com/new) (mis. `jami-depok`).
2. Unggah seluruh isi paket ini (termasuk folder `.github/`) ke branch `main` menggunakan **Upload files** di GitHub atau lewat Git CLI:
```bash
git init
git add .
git commit -m "Initial deploy JAMI"
git branch -M main
git remote add origin https://github.com/USERNAME/jami-depok.git
git push -u origin main
```
3. Buka tab **Settings → Pages** di repository GitHub.
4. Pada bagian **Build and deployment → Source**, pilih **GitHub Actions**.
5. Tunggu beberapa detik hingga workflow selesai — aplikasi akan online di `https://USERNAME.github.io/jami-depok/`.

## Catatan Teknis
- Semua aturan keamanan data sudah dikunci di sisi database Supabase melalui **RLS**: jadwal *Internal* hanya bisa dilihat/ditambah/diedit oleh **Prinsipal**, ganti gambar samping login dan kelola user hanya oleh **Super Admin**, serta edit jadwal/tokoh hanya oleh peran berwenang.
- File `index.html` di paket ini sudah langsung berjalan sebagai aplikasi web di GitHub Pages (penyimpanan sesi browser), dan tinggal disambungkan dengan `@supabase/supabase-js` menggunakan `supabase-config.js` untuk sinkronisasi database & *chat real-time* lintas perangkat.
