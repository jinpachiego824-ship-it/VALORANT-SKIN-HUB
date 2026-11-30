-- Run in the Supabase SQL editor. This schema is the starting point for multi-user sync.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  avatar_url text,
  is_public boolean not null default false,
  rankings_public boolean not null default false,
  collection_public boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.weapons (
  id text primary key, name text not null unique, category text not null
);
create table if not exists public.skins (
  id uuid primary key default gen_random_uuid(), weapon_id text references public.weapons(id),
  name text not null, collection_name text, edition text, price_vp integer,
  source text not null default 'official' check (source in ('official','community')),
  image_url text, verified boolean not null default false, created_at timestamptz not null default now()
);
create table if not exists public.user_rankings (
  user_id uuid not null references auth.users(id) on delete cascade,
  weapon_id text not null references public.weapons(id),
  place smallint not null check (place between 1 and 3),
  skin_id uuid not null references public.skins(id),
  updated_at timestamptz not null default now(),
  primary key(user_id, weapon_id, place), unique(user_id, weapon_id, skin_id)
);
create table if not exists public.purchase_wishlist (
  user_id uuid not null references auth.users(id) on delete cascade,
  priority smallint not null check (priority between 1 and 3),
  skin_id uuid not null references public.skins(id),
  created_at timestamptz not null default now(),
  primary key(user_id, priority), unique(user_id, skin_id)
);
create table if not exists public.user_collection (
  user_id uuid not null references auth.users(id) on delete cascade,
  skin_id uuid not null references public.skins(id), note text,
  purchased_at timestamptz not null default now(), primary key(user_id, skin_id)
);
create table if not exists public.user_themes (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null, tokens jsonb not null, created_at timestamptz not null default now()
);
create table if not exists public.friendships (
  requester_id uuid not null references auth.users(id) on delete cascade,
  addressee_id uuid not null references auth.users(id) on delete cascade,
  status text not null check(status in ('pending','accepted','declined')) default 'pending',
  created_at timestamptz not null default now(), primary key(requester_id, addressee_id),
  check(requester_id <> addressee_id)
);
create table if not exists public.community_votes (
  user_id uuid not null references auth.users(id) on delete cascade,
  skin_id uuid not null references public.skins(id), score smallint not null check(score between 1 and 3),
  created_at timestamptz not null default now(), primary key(user_id, skin_id)
);

alter table public.profiles enable row level security;
alter table public.user_rankings enable row level security;
alter table public.purchase_wishlist enable row level security;
alter table public.user_collection enable row level security;
alter table public.user_themes enable row level security;
alter table public.friendships enable row level security;
alter table public.community_votes enable row level security;
alter table public.skins enable row level security;
alter table public.weapons enable row level security;

create policy "Profiles are viewable when public or own" on public.profiles for select using (id = auth.uid() or is_public);
create policy "Users update own profile" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());
create policy "Users insert own profile" on public.profiles for insert with check (id = auth.uid());
create policy "Public catalog readable" on public.weapons for select using (true);
create policy "Public skins readable" on public.skins for select using (true);
create policy "Users manage own rankings" on public.user_rankings for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Users manage own wishlist" on public.purchase_wishlist for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Users manage own collection" on public.user_collection for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Users manage own themes" on public.user_themes for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "Users view relevant friendships" on public.friendships for select using (requester_id = auth.uid() or addressee_id = auth.uid());
create policy "Users create own friendship requests" on public.friendships for insert with check (requester_id = auth.uid());
create policy "Participants update friendships" on public.friendships for update using (requester_id = auth.uid() or addressee_id = auth.uid()) with check (requester_id = auth.uid() or addressee_id = auth.uid());
create policy "Users manage own votes" on public.community_votes for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- One private JSON payload per account for reliable cross-device sync of the current app state.
create table if not exists public.user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.user_data enable row level security;
drop policy if exists "Users manage own app data" on public.user_data;
create policy "Users manage own app data" on public.user_data
  for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Automatically create a basic profile when a new Supabase Auth user signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (
    new.id,
    left(coalesce(nullif(new.raw_user_meta_data->>'username',''), split_part(new.email,'@',1), 'player'), 18) || '_' || left(new.id::text, 6)
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
