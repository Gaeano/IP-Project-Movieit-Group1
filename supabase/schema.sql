-- Pending-review additions for the existing MovieIT Supabase schema.
-- Requires scheduled_movie_nights, watch_logs, and reviews to already exist.

create table if not exists public.pending_reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  scheduled_night_id uuid not null unique references public.scheduled_movie_nights(id) on delete cascade,
  tmdb_id integer not null,
  title text not null,
  scheduled_for timestamptz not null,
  created_at timestamptz not null default now()
);

alter table public.pending_reviews enable row level security;

drop policy if exists "users manage own pending reviews" on public.pending_reviews;
create policy "users manage own pending reviews" on public.pending_reviews for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select, insert, update, delete on public.pending_reviews to authenticated;

-- Keep pending rows in sync for both new schedules and schedules already present.
create or replace function public.sync_pending_review_for_night()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.status = 'cancelled' then
    delete from public.pending_reviews where scheduled_night_id = new.id;
  else
    insert into public.pending_reviews (user_id, scheduled_night_id, tmdb_id, title, scheduled_for)
    values (new.user_id, new.id, new.tmdb_id, new.title, new.starts_at)
    on conflict (scheduled_night_id) do update
      set tmdb_id = excluded.tmdb_id, title = excluded.title, scheduled_for = excluded.scheduled_for;
  end if;
  return new;
end;
$$;

drop trigger if exists scheduled_nights_sync_pending_review on public.scheduled_movie_nights;
create trigger scheduled_nights_sync_pending_review
  after insert or update of status, tmdb_id, title, starts_at on public.scheduled_movie_nights
  for each row execute function public.sync_pending_review_for_night();

insert into public.pending_reviews (user_id, scheduled_night_id, tmdb_id, title, scheduled_for)
select n.user_id, n.id, n.tmdb_id, n.title, n.starts_at
from public.scheduled_movie_nights n
where n.status <> 'cancelled'
  and not exists (
    select 1 from public.watch_logs l
    join public.reviews r on r.watch_log_id = l.id
    where l.scheduled_night_id = n.id and l.user_id = n.user_id
  )
on conflict (scheduled_night_id) do nothing;

-- Keep completion of a scheduled night, its watch log, and its review atomic.
create or replace function public.review_scheduled_movie_night(
  p_night_id uuid,
  p_rating integer,
  p_body text,
  p_genres text[] default '{}'
) returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  night public.scheduled_movie_nights%rowtype;
  new_log_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Sign in is required';
  end if;
  if p_rating < 1 or p_rating > 5 then
    raise exception 'Rating must be between 1 and 5';
  end if;

  update public.scheduled_movie_nights
    set status = 'watched', notes = p_body, updated_at = now()
    where id = p_night_id and user_id = auth.uid()
    returning * into night;
  if not found then
    raise exception 'Scheduled movie night was not found';
  end if;

  insert into public.watch_logs
    (user_id, tmdb_id, title, poster_path, runtime_minutes, watched_on, scheduled_night_id, genres)
  values
    (night.user_id, night.tmdb_id, night.title, night.poster_path, night.runtime_minutes, night.starts_at, night.id, coalesce(p_genres, '{}'))
  returning id into new_log_id;

  insert into public.reviews (user_id, tmdb_id, watch_log_id, rating, body)
  values (night.user_id, night.tmdb_id, new_log_id, p_rating, p_body);

  delete from public.pending_reviews where scheduled_night_id = night.id and user_id = night.user_id;
end;
$$;

revoke all on function public.review_scheduled_movie_night(uuid, integer, text, text[]) from public, anon;
grant execute on function public.review_scheduled_movie_night(uuid, integer, text, text[]) to authenticated;
