-- Cairn database schema. This is the schema applied to the live Supabase project.
-- Every table has Row Level Security.

-- ---------- tables ----------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 40),
  created_at timestamptz not null default now()
);

create table public.rooms (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 60),
  invite_code text not null unique,
  created_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now()
);

create table public.room_members (
  room_id uuid not null references public.rooms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (room_id, user_id)
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  day date not null,                     -- user's local calendar date, set by the client
  title text not null check (char_length(title) between 1 and 200),
  photo_path text,
  thumb_path text,
  status text not null default 'pending'
    check (status in ('pending', 'done', 'partial', 'missed')),
  position int not null default 0,
  created_at timestamptz not null default now()
);

create index tasks_room_day_idx on public.tasks (room_id, day);
create index tasks_user_day_idx on public.tasks (user_id, day);
create index room_members_user_idx on public.room_members (user_id);

create table public.reviews (
  room_id uuid not null references public.rooms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  day date not null,
  note text not null default '' check (char_length(note) <= 2000),
  mood smallint check (mood between 1 and 5),
  created_at timestamptz not null default now(),
  primary key (room_id, user_id, day)
);

-- ---------- helpers ----------

-- security definer avoids recursive policy checks on room_members
create function public.is_room_member(rid uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.room_members
    where room_id = rid and user_id = auth.uid()
  );
$$;

-- create a profile automatically when someone signs up
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''), 'Friend')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- create a room and add the caller as its first member
create function public.create_room(room_name text)
returns public.rooms
language plpgsql
security definer
set search_path = public
as $$
declare
  new_room public.rooms;
begin
  if auth.uid() is null then
    raise exception 'not authenticated';
  end if;

  insert into public.rooms (name, invite_code, created_by)
  values (room_name, upper(substr(md5(gen_random_uuid()::text), 1, 8)), auth.uid())
  returning * into new_room;

  insert into public.room_members (room_id, user_id)
  values (new_room.id, auth.uid());

  return new_room;
end;
$$;

-- join a room by invite code
create function public.join_room(code text)
returns public.rooms
language plpgsql
security definer
set search_path = public
as $$
declare
  target public.rooms;
begin
  if auth.uid() is null then
    raise exception 'not authenticated';
  end if;

  select * into target from public.rooms where invite_code = upper(trim(code));
  if not found then
    raise exception 'invalid invite code';
  end if;

  insert into public.room_members (room_id, user_id)
  values (target.id, auth.uid())
  on conflict do nothing;

  return target;
end;
$$;

revoke all on function public.create_room(text) from public, anon;
revoke all on function public.join_room(text) from public, anon;
grant execute on function public.create_room(text) to authenticated;
grant execute on function public.join_room(text) to authenticated;

-- internal helpers: not callable through the API by anonymous users
revoke all on function public.handle_new_user() from public, anon, authenticated;
revoke all on function public.is_room_member(uuid) from public, anon;
grant execute on function public.is_room_member(uuid) to authenticated;

-- ---------- row level security ----------

alter table public.profiles enable row level security;
alter table public.rooms enable row level security;
alter table public.room_members enable row level security;
alter table public.tasks enable row level security;
alter table public.reviews enable row level security;

-- profiles: see yourself and people who share a room with you
create policy profiles_select on public.profiles
  for select to authenticated
  using (
    id = (select auth.uid())
    or exists (
      select 1
      from public.room_members mine
      join public.room_members theirs on theirs.room_id = mine.room_id
      where mine.user_id = (select auth.uid()) and theirs.user_id = profiles.id
    )
  );
create policy profiles_update on public.profiles
  for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- rooms: members only (joining goes through join_room)
create policy rooms_select on public.rooms
  for select to authenticated
  using (public.is_room_member(id));

-- room_members: see co-members, and leave a room yourself
create policy room_members_select on public.room_members
  for select to authenticated
  using (public.is_room_member(room_id));
create policy room_members_delete on public.room_members
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- tasks: room members read; only the owner writes
create policy tasks_select on public.tasks
  for select to authenticated
  using (public.is_room_member(room_id));
create policy tasks_insert on public.tasks
  for insert to authenticated
  with check (user_id = (select auth.uid()) and public.is_room_member(room_id));
create policy tasks_update on public.tasks
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and public.is_room_member(room_id));
create policy tasks_delete on public.tasks
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- reviews: same rules as tasks
create policy reviews_select on public.reviews
  for select to authenticated
  using (public.is_room_member(room_id));
create policy reviews_insert on public.reviews
  for insert to authenticated
  with check (user_id = (select auth.uid()) and public.is_room_member(room_id));
create policy reviews_update on public.reviews
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and public.is_room_member(room_id));
create policy reviews_delete on public.reviews
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- ---------- storage ----------
-- Private bucket. Object path: {room_id}/{user_id}/{file}.jpg

insert into storage.buckets (id, name, public)
values ('task-photos', 'task-photos', false)
on conflict (id) do nothing;

create policy task_photos_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'task-photos'
    and public.is_room_member(((storage.foldername(name))[1])::uuid)
  );

create policy task_photos_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'task-photos'
    and (storage.foldername(name))[2] = (select auth.uid())::text
    and public.is_room_member(((storage.foldername(name))[1])::uuid)
  );

create policy task_photos_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'task-photos'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );
