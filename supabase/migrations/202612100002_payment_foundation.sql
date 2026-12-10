-- Together payment foundation. Adds intent and guest-contributor metadata only.
-- It does not enable payment collection, custody or anonymous database writes.
alter table public.occasions
  add column if not exists payment_mode text not null default 'immediate',
  add column if not exists release_policy text not null default 'target_reached',
  add column if not exists release_requested_at timestamptz,
  add column if not exists released_at timestamptz;
do $$ begin
  alter table public.occasions add constraint occasions_payment_mode_check check (payment_mode in ('immediate','target'));
exception when duplicate_object then null; end $$;
do $$ begin
  alter table public.occasions add constraint occasions_release_policy_check check (release_policy in ('target_reached','deadline_partial','refund_if_unmet'));
exception when duplicate_object then null; end $$;

-- Guest contributions will be created only by trusted server code. Store no raw access token.
alter table public.contributions
  alter column user_id drop not null,
  add column if not exists guest_name text,
  add column if not exists guest_email text,
  add column if not exists guest_access_token_hash text,
  add column if not exists provider_payment_reference text;
do $$ begin
  alter table public.contributions add constraint contributions_identity_check check (
    (user_id is not null and guest_email is null)
    or (user_id is null and guest_email is not null and guest_name is not null)
  );
exception when duplicate_object then null; end $$;
create unique index if not exists contributions_guest_token_hash_uidx on public.contributions(guest_access_token_hash) where guest_access_token_hash is not null;
create index if not exists contributions_guest_email_idx on public.contributions(lower(guest_email)) where guest_email is not null;

alter table public.payment_accounts
  add column if not exists provider_user_id text,
  add column if not exists recipient_type text not null default 'individual',
  add column if not exists verification_status text not null default 'pending',
  add column if not exists last_verified_at timestamptz;
do $$ begin
  alter table public.payment_accounts add constraint payment_accounts_recipient_type_check check (recipient_type in ('individual','business'));
exception when duplicate_object then null; end $$;
do $$ begin
  alter table public.payment_accounts add constraint payment_accounts_verification_status_check check (verification_status in ('pending','in_review','verified','rejected','restricted'));
exception when duplicate_object then null; end $$;

alter table public.payment_transactions
  add column if not exists idempotency_key text,
  add column if not exists provider_event_id text,
  add column if not exists gross_amount bigint,
  add column if not exists provider_fee bigint not null default 0,
  add column if not exists net_amount bigint,
  add column if not exists failure_code text,
  add column if not exists failure_message text;
create unique index if not exists payment_transactions_idempotency_uidx on public.payment_transactions(idempotency_key) where idempotency_key is not null;
create index if not exists payment_transactions_provider_event_idx on public.payment_transactions(provider,provider_event_id) where provider_event_id is not null;

alter table public.payout_records
  add column if not exists requested_at timestamptz,
  add column if not exists completed_at timestamptz,
  add column if not exists failure_reason text;
alter table public.webhook_events
  add column if not exists signature_verified boolean not null default false,
  add column if not exists processing_error text,
  add column if not exists payload_hash text;

-- Existing RLS remains in force. Do not add anonymous SELECT or INSERT policies.
