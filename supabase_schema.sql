-- Supabase schema untuk Quiz Pahlawan.
-- Jalankan di Supabase SQL Editor.

-- 1) Profiles (pengganti Firestore users/{uid})
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  name text,
  is_admin boolean not null default false,
  total_score integer not null default 0,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- User boleh baca & update profilnya sendiri
create policy "profiles_select_own"
on public.profiles for select
using (auth.uid() = id);

create policy "profiles_update_own"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

-- Admin boleh baca semua profil
create policy "profiles_admin_select_all"
on public.profiles for select
using (
  exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.is_admin = true
  )
);

-- 2) Quizzes (pengganti Firestore collection quizzes)
create table if not exists public.quizzes (
  id text primary key,
  title text not null,
  description text not null default '',
  category text not null default 'pahlawan',
  image_url text,
  image_asset text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  show_on_homepage boolean not null default true,
  levels jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

alter table public.quizzes enable row level security;

-- Semua user login boleh baca quiz aktif (untuk homepage/gameplay)
create policy "quizzes_select_all_authed"
on public.quizzes for select
using (auth.uid() is not null);

-- Hanya admin yang boleh insert/update/delete quiz
create policy "quizzes_admin_write"
on public.quizzes for all
using (
  exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.is_admin = true
  )
)
with check (
  exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.is_admin = true
  )
);

