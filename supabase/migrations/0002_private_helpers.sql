-- Move the RLS helper functions out of the exposed `public` schema, so they
-- can't be called through the REST API (Supabase lint 0029). Policies still
-- call them, so signed-in users keep EXECUTE and USAGE on the schema.

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create function private.is_member(g uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.members m where m.group_id = g and m.profile_id = (select auth.uid()));
$$;

create function private.is_group_creator(g uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.groups gr where gr.id = g and gr.created_by = (select auth.uid()));
$$;

revoke execute on function private.is_member(uuid) from public, anon;
revoke execute on function private.is_group_creator(uuid) from public, anon;
grant execute on function private.is_member(uuid) to authenticated;
grant execute on function private.is_group_creator(uuid) to authenticated;

drop policy "member or creator reads group" on public.groups;
drop policy "member updates group" on public.groups;
drop policy "member manages members" on public.members;
drop policy "member manages expenses" on public.expenses;
drop policy "member manages splits" on public.splits;
drop policy "member manages settlements" on public.settlements;

create policy "member or creator reads group" on public.groups for select to authenticated
  using (private.is_member(id) or created_by = (select auth.uid()));
create policy "member updates group" on public.groups for update to authenticated
  using (private.is_member(id)) with check (private.is_member(id));
create policy "member manages members" on public.members for all to authenticated
  using (private.is_member(group_id) or private.is_group_creator(group_id))
  with check (private.is_member(group_id) or private.is_group_creator(group_id));
create policy "member manages expenses" on public.expenses for all to authenticated
  using (private.is_member(group_id)) with check (private.is_member(group_id));
create policy "member manages splits" on public.splits for all to authenticated
  using (exists (select 1 from public.expenses e where e.id = expense_id and private.is_member(e.group_id)))
  with check (exists (select 1 from public.expenses e where e.id = expense_id and private.is_member(e.group_id)));
create policy "member manages settlements" on public.settlements for all to authenticated
  using (private.is_member(group_id)) with check (private.is_member(group_id));

drop function public.is_member(uuid);
drop function public.is_group_creator(uuid);
