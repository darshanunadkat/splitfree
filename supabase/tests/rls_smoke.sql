-- RLS smoke test. Run in the Supabase SQL editor or via execute_sql.
-- Everything happens in one DO block that ends by raising the results as an
-- error, so all test data is rolled back. Expected on 2026-12-10: every line
-- "ok"/"blocked"/"denied"/"0", none "BAD".
do $test$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  g uuid; m_a uuid; m_guest uuid; e uuid;
  r text := '';
  n int; nm text;
begin
  insert into auth.users (id, email, aud, role, raw_user_meta_data) values
    (a, 'rls-test-a@example.invalid', 'authenticated', 'authenticated', '{"display_name":"Ana"}'),
    (b, 'rls-test-b@example.invalid', 'authenticated', 'authenticated', '{}');
  select display_name into nm from public.profiles where id = a; r := r || 'profile auto-created for A: ' || coalesce(nm,'NONE (BAD)') || '; ';

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.groups (name, created_by) values ('Trip', a) returning id into g;
  insert into public.members (group_id, profile_id, display_name) values (g, a, 'Ana') returning id into m_a;
  insert into public.members (group_id, profile_id, display_name) values (g, null, 'Guest Ben') returning id into m_guest;
  insert into public.expenses (group_id, paid_by, amount_cents, currency, split_kind, created_by) values (g, m_a, 9000, 'USD', 'equal', m_a) returning id into e;
  insert into public.splits (expense_id, member_id, share_cents) values (e, m_a, 4500), (e, m_guest, 4500);
  insert into public.settlements (group_id, from_member, to_member, amount_cents, currency) values (g, m_guest, m_a, 4500, 'USD');
  r := r || 'A creates group, members, expense, splits, settlement: ok; ';

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  select count(*) into n from public.groups;  r := r || 'B sees groups: ' || n || '; ';
  select count(*) into n from public.expenses; r := r || 'B sees expenses: ' || n || '; ';
  begin
    insert into public.expenses (group_id, paid_by, amount_cents, currency, split_kind) values (g, m_a, 100, 'USD', 'equal');
    r := r || 'B writes to A group: ALLOWED (BAD); ';
  exception when others then r := r || 'B writes to A group: blocked; ';
  end;
  begin
    insert into public.members (group_id, profile_id, display_name) values (g, b, 'Intruder');
    r := r || 'B joins A group directly: ALLOWED (BAD); ';
  exception when others then r := r || 'B joins A group directly: blocked; ';
  end;
  update public.groups set name = 'hacked' where id = g; get diagnostics n = row_count; r := r || 'B renames A group: ' || n || ' rows; ';
  delete from public.expenses where id = e; get diagnostics n = row_count; r := r || 'B deletes A expense: ' || n || ' rows; ';

  execute 'reset role';
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
  begin
    select count(*) into n from public.groups; r := r || 'anon reads groups: ' || n || ' rows; ';
  exception when others then r := r || 'anon reads groups: denied; ';
  end;
  begin
    perform private.is_member(g); r := r || 'anon calls private helper: ALLOWED (BAD); ';
  exception when others then r := r || 'anon calls private helper: denied; ';
  end;

  raise exception 'RESULT (rolled back): %', r;
end
$test$;
