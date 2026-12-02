-- LifeLoop: skema database Supabase.
-- Jalankan sekali di Supabase: SQL Editor > New query > tempel > Run.

create table if not exists public.pengaturan_pengguna (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  nama text not null default '',
  gender text not null default 'netral',
  gaya text not null default 'ramah',
  tema text not null default 'pinkHijau',
  bangun text not null default '05:00',
  tidur text not null default '22:30',
  cek_malam text not null default '21:00',
  fokus_menit int not null default 25,
  istirahat_menit int not null default 5,
  istirahat_panjang_menit int not null default 15,
  sesi_sebelum_panjang int not null default 4,
  pengingat_aktif boolean not null default true,
  kejutan_aktif boolean not null default true,
  diubah timestamptz not null default now()
);

create table if not exists public.rencana (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  tanggal date not null,
  jam text not null default '08:00',
  judul text not null,
  status text not null default 'belum'
    check (status in ('belum', 'berhasil', 'sebagian', 'dilewati')),
  dibuat timestamptz not null default now()
);
create index if not exists rencana_user_tanggal on public.rencana (user_id, tanggal);

create table if not exists public.materi (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  judul text not null,
  isi text not null default '',
  ringkasan text,
  dibuat timestamptz not null default now()
);

create table if not exists public.kartu (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  materi_id uuid not null references public.materi(id) on delete cascade,
  depan text not null,
  belakang text not null,
  interval_hari int not null default 0,
  jatuh_tempo date not null default current_date,
  ulang int not null default 0
);
create index if not exists kartu_user_tempo on public.kartu (user_id, jatuh_tempo);

create table if not exists public.sesi_fokus (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  mulai timestamptz not null default now(),
  menit int not null
);

create table if not exists public.lencana (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kode text not null,
  diraih timestamptz not null default now(),
  primary key (user_id, kode)
);

-- Keamanan: setiap pengguna hanya bisa membaca dan mengubah datanya sendiri.
do $$
declare t text;
begin
  foreach t in array array['pengaturan_pengguna','rencana','materi','kartu','sesi_fokus','lencana']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "milik sendiri" on public.%I', t);
    execute format(
      'create policy "milik sendiri" on public.%I for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid())',
      t);
  end loop;
end $$;
