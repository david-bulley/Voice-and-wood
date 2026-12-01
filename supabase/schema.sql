-- Voice & Wood: initial anonymous guitar-contribution schema
-- Run this entire file once in Supabase SQL Editor.
-- Public contributors can INSERT only. They cannot read, update, or delete submissions.

create table if not exists public.guitar_submissions (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  manufacturer text not null default 'Unknown' check (char_length(manufacturer) <= 160),
  model text not null default 'Unknown' check (char_length(model) <= 160),
  approximate_year text not null default 'Unknown' check (char_length(approximate_year) <= 40),
  body_shape text not null default 'Unknown' check (char_length(body_shape) <= 100),
  top_wood text not null default 'Unknown' check (char_length(top_wood) <= 120),
  back_and_sides text not null default 'Unknown' check (char_length(back_and_sides) <= 160),
  strings text not null default 'Unknown' check (char_length(strings) <= 160),
  playing_method text not null default 'Unknown' check (char_length(playing_method) <= 80),
  audio_path text not null,
  audio_mime_type text not null,
  recording_duration_ms integer not null check (recording_duration_ms > 0),
  sample_sequence jsonb not null default '[]'::jsonb,
  segments jsonb not null default '[]'::jsonb,
  contributor_note text not null default 'Recorded in the contributor environment.'
);

alter table public.guitar_submissions enable row level security;

-- Remove/recreate the policy to make this script safe to re-run.
drop policy if exists "Anyone can submit guitar records" on public.guitar_submissions;
create policy "Anyone can submit guitar records"
  on public.guitar_submissions
  for insert
  to anon
  with check (true);

grant usage on schema public to anon;
grant insert on table public.guitar_submissions to anon;

-- Private bucket: recordings are stored centrally but are not publicly readable.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'guitar-recordings',
  'guitar-recordings',
  false,
  26214400,
  array['audio/webm', 'audio/mp4', 'audio/ogg', 'audio/wav', 'audio/mpeg']
)
on conflict (id) do update
set public = false,
    file_size_limit = 26214400,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can upload guitar recordings" on storage.objects;
create policy "Anyone can upload guitar recordings"
  on storage.objects
  for insert
  to anon
  with check (bucket_id = 'guitar-recordings');

-- Deliberately do not create anonymous SELECT, UPDATE, or DELETE policies.
