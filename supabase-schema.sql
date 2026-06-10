-- ============================================================
-- Legacy Tree — Supabase Schema
-- Run this in Supabase SQL Editor: Dashboard > SQL Editor > New query
-- ============================================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ────────────────────────────────────────────────────
-- Profiles (extends auth.users)
-- ────────────────────────────────────────────────────
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text not null,
  full_name text,
  avatar_url text,
  last_checkin_at timestamptz default now(),
  checkin_interval_days int default 90,
  created_at timestamptz default now()
);
alter table public.profiles enable row level security;
create policy "Users can view own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, avatar_url)
  values (new.id, new.email, new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'avatar_url');
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ────────────────────────────────────────────────────
-- Memories
-- ────────────────────────────────────────────────────
create table public.memories (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  title text not null,
  description text,
  chapter text check (chapter in ('childhood','school','career','love','family','custom')) not null,
  media_type text check (media_type in ('photo','video','audio','text')) not null,
  media_url text,
  taken_at date,
  created_at timestamptz default now()
);
alter table public.memories enable row level security;
create policy "Users manage own memories" on public.memories using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Story Chapters
-- ────────────────────────────────────────────────────
create table public.story_chapters (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  order_index int default 0,
  title text not null,
  content text,
  status text check (status in ('draft','complete')) default 'draft',
  word_count int default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.story_chapters enable row level security;
create policy "Users manage own chapters" on public.story_chapters using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Audio Legacy
-- ────────────────────────────────────────────────────
create table public.audio_legacies (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  title text not null,
  audio_url text not null,
  duration_seconds int default 0,
  created_at timestamptz default now()
);
alter table public.audio_legacies enable row level security;
create policy "Users manage own audio" on public.audio_legacies using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Video Letters
-- ────────────────────────────────────────────────────
create table public.video_letters (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  recipient_name text not null,
  relationship text not null,
  video_url text not null,
  thumbnail_url text,
  created_at timestamptz default now()
);
alter table public.video_letters enable row level security;
create policy "Users manage own videos" on public.video_letters using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Assets
-- ────────────────────────────────────────────────────
create table public.assets (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  name text not null,
  asset_type text check (asset_type in ('real_estate','vehicle','stocks','crypto','business','insurance','other')) not null,
  estimated_value numeric,
  currency text default 'THB',
  description text,
  created_at timestamptz default now()
);
alter table public.assets enable row level security;
create policy "Users manage own assets" on public.assets using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Beneficiaries
-- ────────────────────────────────────────────────────
create table public.beneficiaries (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  asset_id uuid references public.assets on delete set null,
  name text not null,
  relationship text not null,
  share_percentage numeric check (share_percentage >= 0 and share_percentage <= 100),
  contact_info text,
  created_at timestamptz default now()
);
alter table public.beneficiaries enable row level security;
create policy "Users manage own beneficiaries" on public.beneficiaries using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Vault Items
-- ────────────────────────────────────────────────────
create table public.vault_items (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  category text check (category in ('password','document','insurance','bank','crypto_key','other')) not null,
  label text not null,
  encrypted_content text not null, -- encrypt client-side before storing
  created_at timestamptz default now()
);
alter table public.vault_items enable row level security;
create policy "Users manage own vault" on public.vault_items using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Life Lessons
-- ────────────────────────────────────────────────────
create table public.life_lessons (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  question text not null,
  answer text,
  word_count int default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.life_lessons enable row level security;
create policy "Users manage own lessons" on public.life_lessons using (auth.uid() = user_id);

-- Seed default questions
create or replace function public.seed_life_lessons(p_user_id uuid)
returns void language plpgsql as $$
begin
  insert into public.life_lessons (user_id, question) values
    (p_user_id, 'อะไรคือความสุขสำหรับคุณ?'),
    (p_user_id, 'ความรักคืออะไรสำหรับคุณ?'),
    (p_user_id, 'สิ่งที่อยากบอกคนรุ่นหลังคืออะไร?'),
    (p_user_id, 'สิ่งที่เสียใจที่สุดในชีวิตคืออะไร?'),
    (p_user_id, 'ความฝันที่ยังไม่สำเร็จของคุณคืออะไร?'),
    (p_user_id, 'คนที่เปลี่ยนชีวิตคุณคือใคร และเพราะอะไร?'),
    (p_user_id, 'บทเรียนที่สำคัญที่สุดที่ชีวิตสอนคุณคืออะไร?');
end;
$$;

create table public.values_archive (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  label text not null,
  created_at timestamptz default now()
);
alter table public.values_archive enable row level security;
create policy "Users manage own values" on public.values_archive using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Family Members
-- ────────────────────────────────────────────────────
create table public.family_members (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  name text not null,
  relation text check (relation in ('self','parent','child','sibling','grandparent','grandchild','spouse','other')) not null,
  birth_year int,
  death_year int,
  bio text,
  photo_url text,
  parent_id uuid references public.family_members on delete set null,
  created_at timestamptz default now()
);
alter table public.family_members enable row level security;
create policy "Users manage own family" on public.family_members using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Future Messages
-- ────────────────────────────────────────────────────
create table public.future_messages (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  recipient_name text not null,
  relationship text not null,
  subject text not null,
  content text,
  audio_url text,
  video_url text,
  trigger_type text check (trigger_type in ('date','milestone')) not null,
  trigger_date date,
  trigger_milestone text check (trigger_milestone in ('wedding','graduation','birth','birthday','other')),
  sent_at timestamptz,
  created_at timestamptz default now()
);
alter table public.future_messages enable row level security;
create policy "Users manage own future messages" on public.future_messages using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Guardians
-- ────────────────────────────────────────────────────
create table public.guardians (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  name text not null,
  relationship text not null,
  email text not null,
  phone text,
  confirmed_at timestamptz,
  is_primary boolean default false,
  created_at timestamptz default now()
);
alter table public.guardians enable row level security;
create policy "Users manage own guardians" on public.guardians using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Release Conditions
-- ────────────────────────────────────────────────────
create table public.release_conditions (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles on delete cascade not null,
  condition_type text check (condition_type in ('doctor','guardian_vote','court','custom')) not null,
  description text not null,
  required_count int,
  created_at timestamptz default now()
);
alter table public.release_conditions enable row level security;
create policy "Users manage own conditions" on public.release_conditions using (auth.uid() = user_id);

-- ────────────────────────────────────────────────────
-- Storage Buckets
-- ────────────────────────────────────────────────────
insert into storage.buckets (id, name, public) values ('memories', 'memories', false);
insert into storage.buckets (id, name, public) values ('audio', 'audio', false);
insert into storage.buckets (id, name, public) values ('video', 'video', false);
insert into storage.buckets (id, name, public) values ('documents', 'documents', false);
insert into storage.buckets (id, name, public) values ('avatars', 'avatars', true);

create policy "Users can upload own files" on storage.objects for insert
  with check (auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can view own files" on storage.objects for select
  using (auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can delete own files" on storage.objects for delete
  using (auth.uid()::text = (storage.foldername(name))[1]);
