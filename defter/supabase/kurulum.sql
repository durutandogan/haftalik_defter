-- Haftalık defter: Supabase kurulumu.
-- Supabase panelinde SQL Editor'ü açıp bu dosyanın hepsini yapıştır ve "Run"a bas.
-- Tekrar çalıştırırsan bir şey bozulmaz.

create table if not exists public.people (
  id   uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  tone text not null default 'pink' check (tone in ('pink', 'lilac'))
);

create table if not exists public.notes (
  id         text primary key,
  week       text not null,
  author_id  uuid not null references auth.users(id) on delete cascade,
  type       text not null,
  title      text not null,
  creator    text not null default '',
  feelings   text[] not null default '{}',
  rating     int  not null default 0 check (rating between 0 and 5),
  text       text not null default '',
  created_at bigint not null,
  updated_at bigint
);
create index if not exists notes_week_idx on public.notes (week);

create table if not exists public.replies (
  id         text primary key,
  note_id    text not null references public.notes(id) on delete cascade,
  week       text not null,
  author_id  uuid not null references auth.users(id) on delete cascade,
  text       text not null,
  created_at bigint not null
);
create index if not exists replies_week_idx on public.replies (week);

-- Güvenlik: giriş yapan herkes okur, herkes yalnızca kendi kaydını yazar/siler.
alter table public.people  enable row level security;
alter table public.notes   enable row level security;
alter table public.replies enable row level security;

drop policy if exists "people okuma"  on public.people;
drop policy if exists "people ekleme" on public.people;
drop policy if exists "people guncelleme" on public.people;
create policy "people okuma"  on public.people for select to authenticated using (true);
create policy "people ekleme" on public.people for insert to authenticated with check (id = (select auth.uid()));
create policy "people guncelleme" on public.people for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists "notes okuma"  on public.notes;
drop policy if exists "notes ekleme" on public.notes;
drop policy if exists "notes guncelleme" on public.notes;
drop policy if exists "notes silme"  on public.notes;
create policy "notes okuma"  on public.notes for select to authenticated using (true);
create policy "notes ekleme" on public.notes for insert to authenticated with check (author_id = (select auth.uid()));
create policy "notes guncelleme" on public.notes for update to authenticated
  using (author_id = (select auth.uid())) with check (author_id = (select auth.uid()));
create policy "notes silme"  on public.notes for delete to authenticated using (author_id = (select auth.uid()));

drop policy if exists "replies okuma"  on public.replies;
drop policy if exists "replies ekleme" on public.replies;
drop policy if exists "replies guncelleme" on public.replies;
drop policy if exists "replies silme"  on public.replies;
create policy "replies okuma"  on public.replies for select to authenticated using (true);
create policy "replies ekleme" on public.replies for insert to authenticated with check (author_id = (select auth.uid()));
create policy "replies guncelleme" on public.replies for update to authenticated
  using (author_id = (select auth.uid())) with check (author_id = (select auth.uid()));
create policy "replies silme"  on public.replies for delete to authenticated using (author_id = (select auth.uid()));

-- Canlı güncelleme: biri not yazınca diğerinde sayfa yenilemeden görünsün.
do $$
begin
  begin alter publication supabase_realtime add table public.people;  exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.notes;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.replies; exception when duplicate_object then null; end;
end $$;
