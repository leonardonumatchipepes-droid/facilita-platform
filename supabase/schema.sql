-- FACILITA | Supabase PostgreSQL schema
-- Apply in Supabase SQL Editor after creating a project.
-- Never place service-role keys or provider secrets in frontend code.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  phone text,
  avatar_url text,
  country_code text not null default 'AO',
  preferred_locale text not null default 'pt-AO',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  description text,
  country_code text not null default 'AO',
  created_at timestamptz not null default now()
);

create table if not exists public.organization_members (
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  member_role text not null default 'member' check (member_role in ('owner','admin','editor','member')),
  created_at timestamptz not null default now(),
  primary key (organization_id,user_id)
);

create table if not exists public.service_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  active boolean not null default true
);

create table if not exists public.service_listings (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete set null,
  category_id uuid references public.service_categories(id) on delete set null,
  title text not null check (char_length(title) between 4 and 120),
  description text not null check (char_length(description) between 10 and 4000),
  country_code text not null default 'AO',
  region text,
  city text,
  contact_phone text,
  price_amount numeric(14,2),
  currency_code char(3) not null default 'AOA',
  status text not null default 'draft' check (status in ('draft','published','paused','archived','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.service_requests (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  provider_id uuid references public.profiles(id) on delete set null,
  listing_id uuid references public.service_listings(id) on delete set null,
  category_id uuid references public.service_categories(id) on delete set null,
  title text not null,
  details text not null,
  country_code text not null default 'AO',
  region text,
  city text,
  budget_amount numeric(14,2),
  currency_code char(3) not null default 'AOA',
  status text not null default 'open' check (status in ('open','quoted','accepted','in_progress','completed','cancelled','closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.request_quotes (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.service_requests(id) on delete cascade,
  provider_id uuid not null references public.profiles(id) on delete cascade,
  message text not null,
  amount numeric(14,2),
  currency_code char(3) not null default 'AOA',
  status text not null default 'pending' check (status in ('pending','accepted','declined','withdrawn')),
  created_at timestamptz not null default now(),
  unique(request_id,provider_id)
);

create table if not exists public.favorites (
  user_id uuid not null references public.profiles(id) on delete cascade,
  listing_id uuid not null references public.service_listings(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id,listing_id)
);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  subject text,
  listing_id uuid references public.service_listings(id) on delete set null,
  request_id uuid references public.service_requests(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.conversation_participants (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key(conversation_id,user_id)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 10000),
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.service_listings(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  provider_id uuid not null references public.profiles(id) on delete cascade,
  rating integer not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now(),
  unique(listing_id,author_id)
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text,
  target_url text,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  listing_id uuid references public.service_listings(id) on delete cascade,
  reported_user_id uuid references public.profiles(id) on delete set null,
  reason text not null,
  details text,
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now()
);

create index if not exists idx_listings_public_search on public.service_listings(status,country_code,category_id,created_at desc);
create index if not exists idx_requests_provider_status on public.service_requests(provider_id,status,created_at desc);
create index if not exists idx_messages_conversation_date on public.messages(conversation_id,created_at);
create index if not exists idx_notifications_user_date on public.notifications(user_id,created_at desc);

alter table public.profiles enable row level security;
alter table public.organizations enable row level security;
alter table public.organization_members enable row level security;
alter table public.service_categories enable row level security;
alter table public.service_listings enable row level security;
alter table public.service_requests enable row level security;
alter table public.request_quotes enable row level security;
alter table public.favorites enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_participants enable row level security;
alter table public.messages enable row level security;
alter table public.reviews enable row level security;
alter table public.notifications enable row level security;
alter table public.reports enable row level security;

-- Public catalogue: only published offers are visible to everyone.
create policy "published listings are public" on public.service_listings for select using (status='published');
create policy "owners manage own listings" on public.service_listings for all to authenticated
using (owner_id=auth.uid()) with check (owner_id=auth.uid());

create policy "users read own profile" on public.profiles for select to authenticated using (id=auth.uid());
create policy "users create own profile" on public.profiles for insert to authenticated with check (id=auth.uid());
create policy "users update own profile" on public.profiles for update to authenticated using (id=auth.uid()) with check (id=auth.uid());

create policy "active categories readable" on public.service_categories for select using (active=true);

create policy "requesters and assigned providers read requests" on public.service_requests for select to authenticated
using (requester_id=auth.uid() or provider_id=auth.uid());
create policy "users create own requests" on public.service_requests for insert to authenticated
with check (requester_id=auth.uid());
create policy "requesters and providers update requests" on public.service_requests for update to authenticated
using (requester_id=auth.uid() or provider_id=auth.uid())
with check (requester_id=auth.uid() or provider_id=auth.uid());

create policy "users manage own favorites" on public.favorites for all to authenticated
using (user_id=auth.uid()) with check (user_id=auth.uid());

create policy "participants can see conversation participants" on public.conversation_participants for select to authenticated
using (user_id=auth.uid());
create policy "users can join own participant record" on public.conversation_participants for insert to authenticated
with check (user_id=auth.uid());

create policy "conversation members read conversations" on public.conversations for select to authenticated
using (exists(select 1 from public.conversation_participants cp where cp.conversation_id=id and cp.user_id=auth.uid()));
create policy "conversation members read messages" on public.messages for select to authenticated
using (exists(select 1 from public.conversation_participants cp where cp.conversation_id=conversation_id and cp.user_id=auth.uid()));
create policy "conversation members send own messages" on public.messages for insert to authenticated
with check (sender_id=auth.uid() and exists(select 1 from public.conversation_participants cp where cp.conversation_id=conversation_id and cp.user_id=auth.uid()));

create policy "reviews are public" on public.reviews for select using (true);
create policy "authenticated users create own reviews" on public.reviews for insert to authenticated with check (author_id=auth.uid());

create policy "users read own notifications" on public.notifications for select to authenticated using (user_id=auth.uid());
create policy "users update own notifications" on public.notifications for update to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());

create policy "users create own reports" on public.reports for insert to authenticated with check (reporter_id=auth.uid());
create policy "users read own reports" on public.reports for select to authenticated using (reporter_id=auth.uid());

-- NOTE: Admin moderation, organization membership workflows, quote visibility,
-- provider verification, payment flows, and AI Edge Functions require additional
-- server-side policies/functions and must be reviewed before production launch.
