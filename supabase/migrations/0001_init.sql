-- SplitFree initial schema. Money is integer cents + ISO 4217 currency.
-- Balances are computed from expenses, splits and settlements; never stored.

create extension if not exists pgcrypto;

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null check (length(display_name) between 1 and 80),
  created_at timestamptz not null default now()
);

create table groups (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 120),
  default_currency char(3) not null default 'USD',
  invite_token text not null unique default encode(gen_random_bytes(18), 'base64'),
  created_by uuid references profiles on delete set null,
  created_at timestamptz not null default now()
);

-- A member may be a guest with no account (profile_id null): friends join by link.
create table members (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references groups on delete cascade,
  profile_id uuid references profiles on delete set null,
  display_name text not null check (length(display_name) between 1 and 80),
  created_at timestamptz not null default now(),
  unique (group_id, profile_id)
);

create table expenses (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references groups on delete cascade,
  paid_by uuid not null references members on delete restrict,
  amount_cents bigint not null,
  currency char(3) not null,
  split_kind text not null check (split_kind in ('equal', 'exact', 'percent', 'shares')),
  note text check (length(note) <= 500),
  spent_on date not null default current_date,
  receipt_path text,
  created_by uuid references members on delete set null,
  created_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- Each member's share of one expense, already resolved to cents by @splitfree/core.
create table splits (
  expense_id uuid not null references expenses on delete cascade,
  member_id uuid not null references members on delete restrict,
  share_cents bigint not null,
  weight numeric, -- the percent or share count the user entered, for editing later
  primary key (expense_id, member_id)
);

create table settlements (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references groups on delete cascade,
  from_member uuid not null references members on delete restrict,
  to_member uuid not null references members on delete restrict,
  amount_cents bigint not null check (amount_cents > 0),
  currency char(3) not null,
  settled_on date not null default current_date,
  created_at timestamptz not null default now(),
  check (from_member <> to_member)
);

create index on members (group_id);
create index on expenses (group_id, spent_on desc);
create index on settlements (group_id);

-- Row-level security: you can see and change a group only if you are a member.
alter table profiles enable row level security;
alter table groups enable row level security;
alter table members enable row level security;
alter table expenses enable row level security;
alter table splits enable row level security;
alter table settlements enable row level security;

create function is_member(g uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where group_id = g and profile_id = auth.uid());
$$;

create policy "own profile" on profiles for all using (id = auth.uid()) with check (id = auth.uid());
create policy "member reads group" on groups for select using (is_member(id));
create policy "member updates group" on groups for update using (is_member(id));
create policy "signed-in user creates group" on groups for insert with check (created_by = auth.uid());
create policy "member manages members" on members for all using (is_member(group_id)) with check (is_member(group_id));
create policy "member manages expenses" on expenses for all using (is_member(group_id)) with check (is_member(group_id));
create policy "member manages splits" on splits for all
  using (exists (select 1 from expenses e where e.id = expense_id and is_member(e.group_id)))
  with check (exists (select 1 from expenses e where e.id = expense_id and is_member(e.group_id)));
create policy "member manages settlements" on settlements for all using (is_member(group_id)) with check (is_member(group_id));

-- TODO(issue): guest access by invite link goes through an edge function that
-- checks invite_token, never through a public RLS policy.
