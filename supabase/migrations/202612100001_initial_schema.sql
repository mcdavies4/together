-- Together v1.0 initial schema. GBP only. No live funds custody or payment execution.
create extension if not exists pgcrypto;

do $$ begin
  create type public.occasion_status as enum ('draft','published','collecting','target_reached','settlement_pending','completed','expired','cancelled','settlement_failed');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.payment_status as enum ('pending','processing','succeeded','failed','refunded');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  avatar_url text,
  country_code text not null default 'GB',
  is_admin boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.groups (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 80),
  description text,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.group_members (
  group_id uuid not null references public.groups(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null default 'member' check (role in ('member','organiser','admin')),
  status text not null default 'active' check (status in ('invited','active','removed')),
  joined_at timestamptz not null default now(),
  primary key (group_id,user_id)
);
create table if not exists public.occasions (
  id uuid primary key default gen_random_uuid(),
  group_id uuid references public.groups(id) on delete set null,
  organiser_id uuid not null references public.profiles(id),
  title text not null check (char_length(title) between 3 and 120),
  description text,
  category text not null default 'other',
  target_amount bigint not null check (target_amount > 0),
  currency text not null default 'GBP' check (currency='GBP'),
  contribution_mode text not null check (contribution_mode in ('equal','suggested','flexible')),
  destination_type text not null default 'organiser' check (destination_type in ('organiser','merchant')),
  destination_id uuid,
  deadline timestamptz,
  status public.occasion_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.occasion_members (
  id uuid primary key default gen_random_uuid(),
  occasion_id uuid not null references public.occasions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  invited_by uuid references public.profiles(id),
  status text not null default 'invited' check (status in ('invited','joined','declined')),
  invited_at timestamptz not null default now(),
  unique(occasion_id,user_id)
);
create table if not exists public.contributions (
  id uuid primary key default gen_random_uuid(),
  occasion_id uuid not null references public.occasions(id) on delete cascade,
  user_id uuid not null references public.profiles(id),
  amount bigint not null check (amount > 0),
  currency text not null default 'GBP' check (currency='GBP'),
  status public.payment_status not null default 'pending',
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.payment_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete cascade,
  merchant_id uuid,
  provider text not null,
  provider_account_id text not null unique,
  onboarding_status text not null default 'pending',
  payouts_enabled boolean not null default false,
  created_at timestamptz not null default now(),
  check (num_nonnulls(user_id,merchant_id)=1)
);
create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  contribution_id uuid not null references public.contributions(id),
  provider text not null,
  provider_reference text unique,
  amount bigint not null check (amount>0),
  currency text not null default 'GBP' check (currency='GBP'),
  status public.payment_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.payout_records (
  id uuid primary key default gen_random_uuid(),
  occasion_id uuid not null references public.occasions(id),
  destination_type text not null check (destination_type in ('organiser','merchant')),
  destination_id uuid not null,
  amount bigint not null check (amount>0),
  provider_reference text unique,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);
create table if not exists public.refunds (
  id uuid primary key default gen_random_uuid(),
  payment_transaction_id uuid not null references public.payment_transactions(id),
  amount bigint not null check (amount>0),
  reason text,
  provider_reference text unique,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);
create table if not exists public.merchants (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id),
  business_name text not null,
  description text,
  verification_status text not null default 'pending' check (verification_status in ('pending','verified','rejected','suspended')),
  created_at timestamptz not null default now()
);
alter table public.payment_accounts add constraint payment_accounts_merchant_fk foreign key (merchant_id) references public.merchants(id) on delete cascade;
create table if not exists public.merchant_bookings (
  id uuid primary key default gen_random_uuid(),
  occasion_id uuid not null references public.occasions(id),
  merchant_id uuid not null references public.merchants(id),
  booking_reference text,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);
create table if not exists public.recurring_plans (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  created_by uuid not null references public.profiles(id),
  amount bigint not null check (amount>0),
  currency text not null default 'GBP' check (currency='GBP'),
  frequency text not null check (frequency in ('weekly','monthly','quarterly','yearly')),
  status text not null default 'draft' check (status in ('draft','active','paused','cancelled')),
  created_at timestamptz not null default now()
);
create table if not exists public.recurring_payments (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.recurring_plans(id) on delete cascade,
  user_id uuid not null references public.profiles(id),
  provider_reference text,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  unique(plan_id,user_id)
);
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null,
  title text not null,
  message text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id),
  action text not null,
  entity_type text not null,
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create table if not exists public.webhook_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  event_id text not null,
  event_type text not null,
  processed_at timestamptz,
  created_at timestamptz not null default now(),
  unique(provider,event_id)
);

create index if not exists idx_occasions_organiser on public.occasions(organiser_id,created_at desc);
create index if not exists idx_occasions_group on public.occasions(group_id,created_at desc);
create index if not exists idx_group_members_user on public.group_members(user_id,status);
create index if not exists idx_contributions_occasion on public.contributions(occasion_id,status);
create index if not exists idx_contributions_user on public.contributions(user_id,created_at desc);
create index if not exists idx_notifications_user on public.notifications(user_id,created_at desc);

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path=public as $$
begin
  insert into public.profiles(id,full_name) values (new.id,coalesce(new.raw_user_meta_data->>'full_name',''))
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

create or replace function public.is_group_member(target_group uuid) returns boolean
language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.group_members gm where gm.group_id=target_group and gm.user_id=auth.uid() and gm.status='active');
$$;
create or replace function public.is_occasion_member(target_occasion uuid) returns boolean
language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.occasions o where o.id=target_occasion and o.organiser_id=auth.uid())
  or exists(select 1 from public.occasion_members om where om.occasion_id=target_occasion and om.user_id=auth.uid() and om.status in ('invited','joined'));
$$;

alter table public.profiles enable row level security;
alter table public.groups enable row level security;
alter table public.group_members enable row level security;
alter table public.occasions enable row level security;
alter table public.occasion_members enable row level security;
alter table public.contributions enable row level security;
alter table public.payment_accounts enable row level security;
alter table public.payment_transactions enable row level security;
alter table public.payout_records enable row level security;
alter table public.refunds enable row level security;
alter table public.merchants enable row level security;
alter table public.merchant_bookings enable row level security;
alter table public.recurring_plans enable row level security;
alter table public.recurring_payments enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;
alter table public.webhook_events enable row level security;

drop policy if exists "profiles_select_authenticated" on public.profiles;
create policy "profiles_select_authenticated" on public.profiles for select to authenticated using (true);
drop policy if exists "profiles_update_self" on public.profiles;
create policy "profiles_update_self" on public.profiles for update to authenticated using (id=auth.uid()) with check (id=auth.uid());

drop policy if exists "groups_select_members" on public.groups;
create policy "groups_select_members" on public.groups for select to authenticated using (public.is_group_member(id) or created_by=auth.uid());
drop policy if exists "groups_insert_owner" on public.groups;
create policy "groups_insert_owner" on public.groups for insert to authenticated with check (created_by=auth.uid());
drop policy if exists "groups_update_admin" on public.groups;
create policy "groups_update_admin" on public.groups for update to authenticated using (exists(select 1 from public.group_members gm where gm.group_id=id and gm.user_id=auth.uid() and gm.role='admin' and gm.status='active')) with check (exists(select 1 from public.group_members gm where gm.group_id=id and gm.user_id=auth.uid() and gm.role='admin' and gm.status='active'));

drop policy if exists "group_members_select_group" on public.group_members;
create policy "group_members_select_group" on public.group_members for select to authenticated using (user_id=auth.uid() or public.is_group_member(group_id));
drop policy if exists "group_members_insert_self" on public.group_members;
create policy "group_members_insert_self" on public.group_members for insert to authenticated with check (user_id=auth.uid() and exists(select 1 from public.groups g where g.id=group_id and g.created_by=auth.uid()));
drop policy if exists "group_members_update_admin" on public.group_members;
create policy "group_members_update_admin" on public.group_members for update to authenticated using (exists(select 1 from public.group_members gm where gm.group_id=group_id and gm.user_id=auth.uid() and gm.role='admin' and gm.status='active')) with check (exists(select 1 from public.group_members gm where gm.group_id=group_id and gm.user_id=auth.uid() and gm.role='admin' and gm.status='active'));

drop policy if exists "occasions_select_members" on public.occasions;
create policy "occasions_select_members" on public.occasions for select to authenticated using (organiser_id=auth.uid() or public.is_occasion_member(id) or (group_id is not null and public.is_group_member(group_id)));
drop policy if exists "occasions_insert_organiser" on public.occasions;
create policy "occasions_insert_organiser" on public.occasions for insert to authenticated with check (organiser_id=auth.uid() and (group_id is null or public.is_group_member(group_id)));
drop policy if exists "occasions_update_organiser" on public.occasions;
create policy "occasions_update_organiser" on public.occasions for update to authenticated using (organiser_id=auth.uid()) with check (organiser_id=auth.uid());

drop policy if exists "occasion_members_select_related" on public.occasion_members;
create policy "occasion_members_select_related" on public.occasion_members for select to authenticated using (user_id=auth.uid() or public.is_occasion_member(occasion_id));
drop policy if exists "occasion_members_insert_organiser" on public.occasion_members;
create policy "occasion_members_insert_organiser" on public.occasion_members for insert to authenticated with check (exists(select 1 from public.occasions o where o.id=occasion_id and o.organiser_id=auth.uid()));

drop policy if exists "contributions_select_related" on public.contributions;
create policy "contributions_select_related" on public.contributions for select to authenticated using (user_id=auth.uid() or public.is_occasion_member(occasion_id));
drop policy if exists "contributions_insert_self" on public.contributions;
create policy "contributions_insert_self" on public.contributions for insert to authenticated with check (user_id=auth.uid() and status='pending' and public.is_occasion_member(occasion_id));
-- No client-side update/delete policies for financial records.

drop policy if exists "payment_accounts_select_owner" on public.payment_accounts;
create policy "payment_accounts_select_owner" on public.payment_accounts for select to authenticated using (user_id=auth.uid());
drop policy if exists "merchants_select_verified_or_owner" on public.merchants;
create policy "merchants_select_verified_or_owner" on public.merchants for select to authenticated using (verification_status='verified' or owner_id=auth.uid());
drop policy if exists "merchant_bookings_select_related" on public.merchant_bookings;
create policy "merchant_bookings_select_related" on public.merchant_bookings for select to authenticated using (exists(select 1 from public.occasions o where o.id=occasion_id and (o.organiser_id=auth.uid() or public.is_occasion_member(o.id))) or exists(select 1 from public.merchants m where m.id=merchant_id and m.owner_id=auth.uid()));
drop policy if exists "recurring_plans_select_group" on public.recurring_plans;
create policy "recurring_plans_select_group" on public.recurring_plans for select to authenticated using (public.is_group_member(group_id));
drop policy if exists "recurring_plans_insert_group_admin" on public.recurring_plans;
create policy "recurring_plans_insert_group_admin" on public.recurring_plans for insert to authenticated with check (created_by=auth.uid() and exists(select 1 from public.group_members gm where gm.group_id=group_id and gm.user_id=auth.uid() and gm.role in ('admin','organiser') and gm.status='active'));
drop policy if exists "recurring_payments_select_self" on public.recurring_payments;
create policy "recurring_payments_select_self" on public.recurring_payments for select to authenticated using (user_id=auth.uid());
drop policy if exists "notifications_select_self" on public.notifications;
create policy "notifications_select_self" on public.notifications for select to authenticated using (user_id=auth.uid());
drop policy if exists "notifications_update_self" on public.notifications;
create policy "notifications_update_self" on public.notifications for update to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
-- Audit, webhook, payout, refund and payment transaction records are server-managed only.

-- Authenticated users can read their own profile and profiles of other authenticated users for member lists.
grant usage on schema public to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update on public.groups to authenticated;
grant select, insert, update on public.group_members to authenticated;
grant select, insert, update on public.occasions to authenticated;
grant select, insert on public.occasion_members to authenticated;
grant select, insert on public.contributions to authenticated;
grant select on public.payment_accounts, public.payment_transactions, public.payout_records, public.refunds, public.merchants, public.merchant_bookings, public.recurring_plans, public.recurring_payments, public.notifications to authenticated;
grant update on public.notifications to authenticated;

-- Additional permission helpers and member invitation RPC.
create or replace function public.is_group_admin(target_group uuid) returns boolean
language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.group_members gm where gm.group_id=target_group and gm.user_id=auth.uid() and gm.role='admin' and gm.status='active');
$$;
create or replace function public.invite_registered_member(target_occasion uuid, invite_email text)
returns uuid language plpgsql security definer set search_path=public,auth as $$
declare target_user uuid; owner_user uuid;
begin
  select organiser_id into owner_user from public.occasions where id=target_occasion;
  if owner_user is null or owner_user <> auth.uid() then raise exception 'Only the occasion organiser can invite members.'; end if;
  select id into target_user from auth.users where lower(email)=lower(trim(invite_email)) limit 1;
  if target_user is null then raise exception 'No Together account exists for that email address.'; end if;
  insert into public.occasion_members(occasion_id,user_id,invited_by,status)
  values(target_occasion,target_user,auth.uid(),'invited')
  on conflict(occasion_id,user_id) do update set status='invited';
  return target_user;
end;
$$;
grant execute on function public.invite_registered_member(uuid,text) to authenticated;

-- Tighten profile column grants: other signed-in members can see basic identity only.
revoke all on public.profiles from anon, authenticated;
grant select (id,full_name,avatar_url,country_code,created_at) on public.profiles to authenticated;
grant insert (id,full_name,country_code) on public.profiles to authenticated;
grant update (full_name,phone,avatar_url,country_code,updated_at) on public.profiles to authenticated;

-- Replace recursive membership policy checks with SECURITY DEFINER helpers.
drop policy if exists "groups_update_admin" on public.groups;
create policy "groups_update_admin" on public.groups for update to authenticated using (public.is_group_admin(id)) with check (public.is_group_admin(id));
drop policy if exists "group_members_update_admin" on public.group_members;
create policy "group_members_update_admin" on public.group_members for update to authenticated using (public.is_group_admin(group_id)) with check (public.is_group_admin(group_id));
drop policy if exists "recurring_plans_insert_group_admin" on public.recurring_plans;
create policy "recurring_plans_insert_group_admin" on public.recurring_plans for insert to authenticated with check (created_by=auth.uid() and public.is_group_admin(group_id));

create or replace function public.invite_group_member(target_group uuid, invite_email text)
returns uuid language plpgsql security definer set search_path=public,auth as $$
declare target_user uuid;
begin
  if not public.is_group_admin(target_group) then raise exception 'Only group administrators can invite members.'; end if;
  select id into target_user from auth.users where lower(email)=lower(trim(invite_email)) limit 1;
  if target_user is null then raise exception 'No Together account exists for that email address.'; end if;
  insert into public.group_members(group_id,user_id,role,status)
  values(target_group,target_user,'member','invited')
  on conflict(group_id,user_id) do update set status='invited';
  return target_user;
end;
$$;
create or replace function public.accept_group_invitation(target_group uuid)
returns void language plpgsql security definer set search_path=public as $$
begin
  update public.group_members set status='active',joined_at=now()
  where group_id=target_group and user_id=auth.uid() and status='invited';
  if not found then raise exception 'No pending invitation was found for this group.'; end if;
end;
$$;
grant execute on function public.invite_group_member(uuid,text) to authenticated;
grant execute on function public.accept_group_invitation(uuid) to authenticated;

create or replace function public.get_my_group_invites()
returns table(group_id uuid, group_name text, group_description text)
language sql stable security definer set search_path=public as $$
  select g.id,g.name,g.description from public.group_members gm
  join public.groups g on g.id=gm.group_id
  where gm.user_id=auth.uid() and gm.status='invited';
$$;
grant execute on function public.get_my_group_invites() to authenticated;

create or replace function public.get_my_occasion_invites()
returns table(occasion_id uuid, occasion_title text, target_amount bigint, deadline timestamptz)
language sql stable security definer set search_path=public as $$
  select o.id,o.title,o.target_amount,o.deadline from public.occasion_members om
  join public.occasions o on o.id=om.occasion_id
  where om.user_id=auth.uid() and om.status='invited';
$$;
create or replace function public.accept_occasion_invitation(target_occasion uuid)
returns void language plpgsql security definer set search_path=public as $$
begin
  update public.occasion_members set status='joined'
  where occasion_id=target_occasion and user_id=auth.uid() and status='invited';
  if not found then raise exception 'No pending invitation was found for this occasion.'; end if;
end;
$$;
grant execute on function public.get_my_occasion_invites() to authenticated;
grant execute on function public.accept_occasion_invitation(uuid) to authenticated;

-- No direct client updates to occasion state in the pilot release.
revoke update on public.occasions from authenticated;
revoke all on function public.invite_registered_member(uuid,text) from public, anon;
revoke all on function public.invite_group_member(uuid,text) from public, anon;
revoke all on function public.accept_group_invitation(uuid) from public, anon;
revoke all on function public.get_my_group_invites() from public, anon;
revoke all on function public.get_my_occasion_invites() from public, anon;
revoke all on function public.accept_occasion_invitation(uuid) from public, anon;
grant execute on function public.invite_registered_member(uuid,text) to authenticated;
grant execute on function public.invite_group_member(uuid,text) to authenticated;
grant execute on function public.accept_group_invitation(uuid) to authenticated;
grant execute on function public.get_my_group_invites() to authenticated;
grant execute on function public.get_my_occasion_invites() to authenticated;
grant execute on function public.accept_occasion_invitation(uuid) to authenticated;
