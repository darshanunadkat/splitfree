-- 1. Table privileges. Newer Supabase projects don't grant table access to the
--    API roles by default; RLS policies only filter rows once access exists.
--    Signed-in users (including anonymous sign-ins for guests) get access;
--    the anon role gets none.
grant select, insert, update, delete on
  public.profiles, public.groups, public.members,
  public.expenses, public.splits, public.settlements
  to authenticated;

-- 2. Create a profile row automatically when someone signs up.
create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    left(coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Guest'
    ), 80)
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke execute on function private.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();
