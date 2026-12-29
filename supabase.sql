-- Liegestütz-Challenge: Datenbank (Supabase-Projekt liegestuetz-challenge)
-- Max. 2 Spieler. Sätze nur für den heutigen Tag (Europe/Berlin), kein Nachtragen.

create table public.players (
  id uuid primary key references auth.users on delete cascade,
  name text not null check (char_length(name) between 1 and 30),
  created_at timestamptz not null default now()
);

create table public.sets (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references public.players on delete cascade,
  day date not null default ((now() at time zone 'Europe/Berlin')::date),
  n int not null check (n between 1 and 1000),
  video_path text,
  created_at timestamptz not null default now()
);
create index on public.sets (day);

alter table public.players enable row level security;
alter table public.sets enable row level security;

create or replace function public.is_player() returns boolean
language sql stable security definer set search_path = public as
$$ select exists (select 1 from players where id = auth.uid()) $$;

create or replace function public.join_challenge(p_name text) returns void
language plpgsql security definer set search_path = public as
$$
begin
  if auth.uid() is null then raise exception 'Nicht angemeldet'; end if;
  if exists (select 1 from players where id = auth.uid()) then
    update players set name = p_name where id = auth.uid(); return;
  end if;
  if (select count(*) from players) >= 2 then raise exception 'Die Challenge ist schon voll (2 Spieler)'; end if;
  insert into players (id, name) values (auth.uid(), p_name);
end
$$;

create or replace function public.forget_videos(p_paths text[]) returns void
language sql security definer set search_path = public as
$$ update sets set video_path = null where user_id = auth.uid() and video_path = any (p_paths) $$;

revoke all on function public.join_challenge(text), public.forget_videos(text[]), public.is_player() from public, anon;
grant execute on function public.join_challenge(text), public.forget_videos(text[]), public.is_player() to authenticated;
grant select on public.players to authenticated;
grant select, insert, delete on public.sets to authenticated;

create policy "Spieler sehen Spieler" on public.players for select to authenticated using (public.is_player());
create policy "Spieler sehen Saetze" on public.sets for select to authenticated using (public.is_player());
create policy "Eigene Saetze nur heute eintragen" on public.sets for insert to authenticated
  with check (user_id = auth.uid() and public.is_player() and day = (now() at time zone 'Europe/Berlin')::date);
create policy "Eigene Saetze nur heute loeschen" on public.sets for delete to authenticated
  using (user_id = auth.uid() and day = (now() at time zone 'Europe/Berlin')::date);

-- Videos: privater Speicher, max. 50 MB pro Datei, Ordner = Nutzer-ID
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('videos', 'videos', false, 52428800, array['video/*']);

create policy "Spieler laden eigene Videos hoch" on storage.objects for insert to authenticated
  with check (bucket_id = 'videos' and (storage.foldername(name))[1] = auth.uid()::text and public.is_player());
create policy "Spieler sehen alle Videos" on storage.objects for select to authenticated
  using (bucket_id = 'videos' and public.is_player());
create policy "Spieler loeschen eigene Videos" on storage.objects for delete to authenticated
  using (bucket_id = 'videos' and (storage.foldername(name))[1] = auth.uid()::text);
