-- Run this SQL in your Supabase project's SQL Editor

-- 1. Contacts table (already used by Next.js /api/contact and Flutter inbox)
create table if not exists public.contacts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text not null,
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- Ensure is_read exists if table was created earlier
alter table public.contacts add column if not exists is_read boolean not null default false;

alter table public.contacts enable row level security;

drop policy if exists "Allow public contact inserts" on public.contacts;
create policy "Allow public contact inserts"
  on public.contacts
  for insert
  to anon, authenticated
  with check (true);

drop policy if exists "Allow authenticated contact management" on public.contacts;
create policy "Allow authenticated contact management"
  on public.contacts
  for all
  to authenticated
  using (true)
  with check (true);

-- 2. Profile table (single-row portfolio owner details)
create table if not exists public.profile (
  id text primary key default 'main',
  name text not null,
  title text not null,
  tagline text not null,
  bio text not null,
  location text not null,
  email text not null,
  phone text not null,
  linkedin_url text,
  available_for_work boolean not null default true,
  years_experience text not null default '2+',
  production_apps text not null default '6',
  live_apps text not null default '2',
  domains_count text not null default '5+',
  about_focus text,
  background_preset text not null default 'particles',
  theme_preset text not null default 'apple',
  accent_color text not null default '#ffffff',
  card_style text not null default 'glass',
  resume_url text not null default '/Kazi Ubed-2.pdf',
  updated_at timestamptz not null default now()
);
alter table public.profile add column if not exists production_apps text not null default '6';
alter table public.profile add column if not exists live_apps text not null default '2';
alter table public.profile add column if not exists domains_count text not null default '5+';
alter table public.profile add column if not exists about_focus text;
alter table public.profile add column if not exists background_preset text not null default 'particles';
alter table public.profile add column if not exists theme_preset text not null default 'apple';
alter table public.profile add column if not exists accent_color text not null default '#ffffff';
alter table public.profile add column if not exists card_style text not null default 'glass';
alter table public.profile add column if not exists resume_url text not null default '/Kazi Ubed-2.pdf';

alter table public.profile enable row level security;

drop policy if exists "Public can read profile" on public.profile;
create policy "Public can read profile"
  on public.profile
  for select
  to anon, authenticated
  using (true);

drop policy if exists "Authenticated can manage profile" on public.profile;
create policy "Authenticated can manage profile"
  on public.profile
  for all
  to authenticated
  using (true)
  with check (true);

-- 3. Projects table
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  category text not null,
  short_description text not null,
  description text not null,
  stack text[] not null default '{}',
  highlights text[] not null default '{}',
  live boolean not null default false,
  live_url text,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.projects enable row level security;

drop policy if exists "Public can read projects" on public.projects;
create policy "Public can read projects"
  on public.projects
  for select
  to anon, authenticated
  using (true);

drop policy if exists "Authenticated can manage projects" on public.projects;
create policy "Authenticated can manage projects"
  on public.projects
  for all
  to authenticated
  using (true)
  with check (true);

-- 4. Experiences table
create table if not exists public.experiences (
  id uuid primary key default gen_random_uuid(),
  company text not null,
  role text not null,
  period text not null,
  duration text not null,
  is_current boolean not null default false,
  points text[] not null default '{}',
  tags text[] not null default '{}',
  metrics jsonb not null default '[]'::jsonb,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.experiences enable row level security;

drop policy if exists "Public can read experiences" on public.experiences;
create policy "Public can read experiences"
  on public.experiences
  for select
  to anon, authenticated
  using (true);

drop policy if exists "Authenticated can manage experiences" on public.experiences;
create policy "Authenticated can manage experiences"
  on public.experiences
  for all
  to authenticated
  using (true)
  with check (true);

-- 5. Skills table
create table if not exists public.skills (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  level int not null default 85,
  category text not null default 'core' check (category in ('core', 'tool')),
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.skills enable row level security;

drop policy if exists "Public can read skills" on public.skills;
create policy "Public can read skills"
  on public.skills
  for select
  to anon, authenticated
  using (true);

drop policy if exists "Authenticated can manage skills" on public.skills;
create policy "Authenticated can manage skills"
  on public.skills
  for all
  to authenticated
  using (true)
  with check (true);

-- 6. AI Queries table (logs visitor AI assistant questions & answers)
create table if not exists public.ai_queries (
  id uuid primary key default gen_random_uuid(),
  question text not null,
  answer text not null,
  source text not null default 'portfolio-ai',
  created_at timestamptz not null default now()
);

alter table public.ai_queries enable row level security;

drop policy if exists "Allow public ai_queries inserts" on public.ai_queries;
create policy "Allow public ai_queries inserts"
  on public.ai_queries
  for insert
  to anon, authenticated
  with check (true);

drop policy if exists "Allow authenticated ai_queries management" on public.ai_queries;
create policy "Allow authenticated ai_queries management"
  on public.ai_queries
  for all
  to authenticated
  using (true)
  with check (true);

-- 7. Storage bucket for Resume PDFs
insert into storage.buckets (id, name, public)
values ('resumes', 'resumes', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can read resumes" on storage.objects;
create policy "Public can read resumes"
  on storage.objects
  for select
  to anon, authenticated
  using (bucket_id = 'resumes');

drop policy if exists "Authenticated can upload resumes" on storage.objects;
create policy "Authenticated can upload resumes"
  on storage.objects
  for all
  to authenticated
  using (bucket_id = 'resumes')
  with check (bucket_id = 'resumes');

-- Refresh PostgREST schema cache immediately
notify pgrst, 'reload schema';
