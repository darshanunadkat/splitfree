-- SplitFree initial schema. Money is integer cents + ISO 4217 currency.
-- Balances are computed from expenses, splits and settlements; never stored.

create extension if not exists pgcrypto with schema extensions;

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null check (length(display_name) between 1 and 80),
  created_at timestamptz not null default now()
);

create table groups (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 120),
  default_currency char(3) not null default 'USD',
  invite_token text not null unique default encode(extensions.gen_random_bytes(18), 'hex'),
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
create index on members (profile_id);
create index on groups (created_by);
create index on expenses (paid_by);
create index on expenses (created_by);
create index on splits (member_id);
create index on settlements (from_member);
create index on settlements (to_member);

-- Row-level security: you can see and change a group only if you are a member.
alter table profiles enable row level security;
alter table groups enable row level security;
alter table members enable row level security;
alter table expenses enable row level security;
alter table splits enable row level security;
alter table settlements enable row level security;

create function public.is_member(g uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.members m where m.group_id = g and m.profile_id = (select auth.uid()));
$$;

-- The creator of a group may add members before they are a member themselves
-- (needed to add yourself as the first member).
create function public.is_group_creator(g uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.groups gr where gr.id = g and gr.created_by = (select auth.uid()));
$$;

revoke execute on function public.is_member(uuid) from public, anon;
revoke execute on function public.is_group_creator(uuid) from public, anon;
grant execute on function public.is_member(uuid) to authenticated;
grant execute on function public.is_group_creator(uuid) to authenticated;

create policy "own profile" on profiles for all to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));
create policy "member or creator reads group" on groups for select to authenticated using (is_member(id) or created_by = (select auth.uid()));
create policy "member updates group" on groups for update to authenticated using (is_member(id)) with check (is_member(id));
create policy "signed-in user creates group" on groups for insert to authenticated with check (created_by = (select auth.uid()));
create policy "member manages members" on members for all to authenticated using (is_member(group_id) or is_group_creator(group_id)) with check (is_member(group_id) or is_group_creator(group_id));
create policy "member manages expenses" on expenses for all to authenticated using (is_member(group_id)) with check (is_member(group_id));
create policy "member manages splits" on splits for all to authenticated
  using (exists (select 1 from expenses e where e.id = expense_id and is_member(e.group_id)))
  with check (exists (select 1 from expenses e where e.id = expense_id and is_member(e.group_id)));
create policy "member manages settlements" on settlements for all to authenticated using (is_member(group_id)) with check (is_member(group_id));

-- TODO(issue): guest access by invite link goes through an edge function that
-- checks invite_token, never through a public RLS policy.
