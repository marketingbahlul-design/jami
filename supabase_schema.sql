-- =========================================================
-- SKEMA DATABASE SUPABASE (PostgreSQL + RLS)
-- Aplikasi: JAMI (Jadwal Mohammad Idris & Tokoh Se-Kota Depok)
-- Jalankan seluruh skrip ini di Supabase -> SQL Editor -> Run
-- =========================================================

-- 1. Master Wilayah Kota Depok (11 Kecamatan, 63 Kelurahan)
create table if not exists public.kecamatan (
  id int primary key,
  nama text not null unique
);

create table if not exists public.kelurahan (
  id bigint generated always as identity primary key,
  kecamatan_id int not null references public.kecamatan(id) on delete cascade,
  nama text not null,
  unique (kecamatan_id, nama)
);

-- 2. Profil Pengguna (terhubung ke auth.users Supabase)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  name text not null,
  role text not null check (role in ('Prinsipal','Super Admin','Admin Kota','Admin Protokoler','Koordinator Lapangan')) default 'Koordinator Lapangan',
  wilayah text not null default 'Kota Depok',
  wa text not null,
  avatar text not null default 'JM',
  photo_url text,
  status text not null check (status in ('online','busy','offline')) default 'online',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Helper function cek role user aktif
create or replace function public.current_user_role()
returns text language sql stable security definer as $$
  select role from public.profiles where id = auth.uid() and active = true limit 1;
$$;

-- 3. Database Tokoh Se-Kota Depok
create table if not exists public.tokoh (
  id bigint generated always as identity primary key,
  nama text not null,
  wa text not null unique,
  kategori text not null,
  kecamatan text not null,
  kelurahan text not null,
  org text not null,
  pengaruh text not null check (pengaruh in ('Kelurahan','Kecamatan','Kota')) default 'Kelurahan',
  catatan text,
  photo_url text,
  dikunjungi boolean not null default false,
  tanggal_kunjungan date,
  created_by text,
  created_at timestamptz not null default now(),
  updated_by text,
  updated_at timestamptz
);

-- 4. Penjadwalan Mohammad Idris (Mendukung Luar Kota Depok & Jadwal Internal Prinsipal)
create table if not exists public.jadwal (
  id bigint generated always as identity primary key,
  judul text not null,
  tanggal date not null,
  mulai time not null,
  selesai time not null,
  is_luar_depok boolean not null default false,
  kota_luar text,
  kecamatan text,
  kelurahan text,
  is_internal boolean not null default false,
  lokasi text not null,
  pic_id uuid references public.profiles(id) on delete set null,
  tokoh_id bigint references public.tokoh(id) on delete set null,
  status text not null check (status in ('Diajukan','Diverifikasi','Disetujui','Selesai')) default 'Diajukan',
  catatan_brief text,
  surat_name text,
  surat_url text,
  surat_type text,
  surat_is_image boolean not null default false,
  created_by text,
  created_at timestamptz not null default now(),
  updated_by text,
  updated_at timestamptz
);

-- 5. Tindak Lanjut Pasca-Kunjungan
create table if not exists public.tindak_lanjut (
  id bigint generated always as identity primary key,
  jadwal_id bigint not null references public.jadwal(id) on delete cascade,
  teks text not null,
  pic text not null,
  tenggat date not null,
  selesai boolean not null default false,
  created_at timestamptz not null default now()
);

-- 6. Chat Internal (Real-Time) & Riwayat Telepon VoIP
create table if not exists public.chat_rooms (
  id text primary key,
  name text not null,
  type text not null check (type in ('Grup','1-on-1')) default 'Grup',
  target_user_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.chat_messages (
  id bigint generated always as identity primary key,
  room_id text not null references public.chat_rooms(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  text text not null,
  card_json jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.call_logs (
  id bigint generated always as identity primary key,
  caller_id uuid not null references public.profiles(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  direction text not null,
  duration text not null default '00:00',
  status text not null,
  created_at timestamptz not null default now()
);

-- 7. Pengaturan Aplikasi (Gambar Samping Login — khusus Super Admin)
create table if not exists public.app_settings (
  setting_key text primary key,
  setting_value text,
  updated_by text,
  updated_at timestamptz not null default now()
);

-- =========================================================
-- SEED MASTER DATA 11 KECAMATAN & 63 KELURAHAN KOTA DEPOK
-- =========================================================
insert into public.kecamatan (id, nama) values
  (1, 'Beji'), (2, 'Bojongsari'), (3, 'Cilodong'), (4, 'Cimanggis'), (5, 'Cinere'), (6, 'Cipayung'), (7, 'Limo'), (8, 'Pancoran Mas'), (9, 'Sawangan'), (10, 'Sukmajaya'), (11, 'Tapos')
on conflict (id) do nothing;

insert into public.kelurahan (kecamatan_id, nama) values
  (1, 'Beji'), (1, 'Beji Timur'), (1, 'Kemirimuka'), (1, 'Kukusan'), (1, 'Pondokcina'), (1, 'Tanahbaru'), (2, 'Bojongsari'), (2, 'Bojongsari Baru'), (2, 'Curug'), (2, 'Durenmekar'), (2, 'Durenseribu'), (2, 'Pondokpetir'), (2, 'Serua'), (3, 'Cilodong'), (3, 'Jatimulya'), (3, 'Kalibaru'), (3, 'Kalimulya'), (3, 'Sukamaju'), (4, 'Cisalak Pasar'), (4, 'Curug'), (4, 'Harjamukti'), (4, 'Mekarsari'), (4, 'Pasir Gunung Selatan'), (4, 'Tugu'), (5, 'Cinere'), (5, 'Gandul'), (5, 'Pangkalan Jati'), (5, 'Pangkalan Jati Baru'), (6, 'Bojong Pondok Terong'), (6, 'Cipayung'), (6, 'Cipayung Jaya'), (6, 'Pondok Jaya'), (6, 'Ratujaya'), (7, 'Grogol'), (7, 'Krukut'), (7, 'Limo'), (7, 'Meruyung'), (8, 'Depok'), (8, 'Depok Jaya'), (8, 'Mampang'), (8, 'Pancoran Mas'), (8, 'Rangkapan Jaya'), (8, 'Rangkapan Jaya Baru'), (9, 'Bedahan'), (9, 'Cinangka'), (9, 'Kedaung'), (9, 'Pasir Putih'), (9, 'Pengasinan'), (9, 'Sawangan'), (9, 'Sawangan Baru'), (10, 'Abadijaya'), (10, 'Baktijaya'), (10, 'Cisalak'), (10, 'Mekarjaya'), (10, 'Sukmajaya'), (10, 'Tirtajaya'), (11, 'Cilangkap'), (11, 'Cimpaeun'), (11, 'Jatijajar'), (11, 'Leuwinanggung'), (11, 'Sukamaju Baru'), (11, 'Sukatani'), (11, 'Tapos')
on conflict (kecamatan_id, nama) do nothing;

insert into public.chat_rooms (id, name, type) values
  ('room_protokoler', 'Koordinasi Protokoler & Prinsipal', 'Grup'),
  ('room_sawangan',   'Tim Lapangan Sawangan-Bojongsari',  'Grup')
on conflict (id) do nothing;

insert into public.app_settings (setting_key, setting_value, updated_by) values
  ('login_side_image', null, 'System')
on conflict (setting_key) do nothing;

-- =========================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =========================================================
alter table public.kecamatan enable row level security;
alter table public.kelurahan enable row level security;
alter table public.profiles enable row level security;
alter table public.tokoh enable row level security;
alter table public.jadwal enable row level security;
alter table public.tindak_lanjut enable row level security;
alter table public.chat_rooms enable row level security;
alter table public.chat_messages enable row level security;
alter table public.call_logs enable row level security;
alter table public.app_settings enable row level security;

-- Wilayah: semua user login bisa membaca
create policy "wilayah_read_kec" on public.kecamatan for select to authenticated using (true);
create policy "wilayah_read_kel" on public.kelurahan for select to authenticated using (true);

-- Profiles: semua user login bisa membaca direktori; hanya Super Admin yang bisa tambah/edit
create policy "profiles_read" on public.profiles for select to authenticated using (true);
create policy "profiles_superadmin_all" on public.profiles for all to authenticated
  using (public.current_user_role() = 'Super Admin')
  with check (public.current_user_role() = 'Super Admin');

-- Tokoh: semua user login bisa baca & tambah; edit hanya Prinsipal, Super Admin, Admin Kota, Admin Protokoler
create policy "tokoh_read" on public.tokoh for select to authenticated using (true);
create policy "tokoh_insert" on public.tokoh for insert to authenticated with check (true);
create policy "tokoh_update_roles" on public.tokoh for update to authenticated
  using (public.current_user_role() in ('Prinsipal','Super Admin','Admin Kota','Admin Protokoler'));

-- Jadwal: internal = KHUSUS PRINSIPAL (lihat, tambah, edit)
create policy "jadwal_select" on public.jadwal for select to authenticated
  using (is_internal = false or public.current_user_role() = 'Prinsipal');
create policy "jadwal_insert" on public.jadwal for insert to authenticated
  with check (is_internal = false or public.current_user_role() = 'Prinsipal');
create policy "jadwal_update" on public.jadwal for update to authenticated
  using (
    (is_internal = true and public.current_user_role() = 'Prinsipal')
    or (is_internal = false and public.current_user_role() in ('Prinsipal','Super Admin','Admin Kota','Admin Protokoler'))
  )
  with check (
    (is_internal = true and public.current_user_role() = 'Prinsipal')
    or (is_internal = false and public.current_user_role() in ('Prinsipal','Super Admin','Admin Kota','Admin Protokoler'))
  );

-- Tindak lanjut & Chat & Call Logs
create policy "tl_read" on public.tindak_lanjut for select to authenticated using (true);
create policy "tl_write" on public.tindak_lanjut for all to authenticated using (true) with check (true);
create policy "chat_rooms_all" on public.chat_rooms for all to authenticated using (true) with check (true);
create policy "chat_messages_all" on public.chat_messages for all to authenticated using (true) with check (true);
create policy "call_logs_all" on public.call_logs for all to authenticated using (true) with check (true);

-- App settings (gambar samping login): publik boleh baca, HANYA Super Admin yang boleh ubah
create policy "settings_read_public" on public.app_settings for select using (true);
create policy "settings_write_superadmin" on public.app_settings for all to authenticated
  using (public.current_user_role() = 'Super Admin')
  with check (public.current_user_role() = 'Super Admin');

-- =========================================================
-- STORAGE BUCKET (untuk foto user, foto tokoh, surat undangan, gambar login)
-- =========================================================
insert into storage.buckets (id, name, public)
values ('jami-uploads', 'jami-uploads', true)
on conflict (id) do nothing;
