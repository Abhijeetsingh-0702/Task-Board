alter table profiles add column if not exists removed boolean not null default false;

-- A removed user can no longer read or change any task.
create policy block_removed on tasks as restrictive for all to authenticated
  using (not exists (select 1 from profiles where id = auth.uid() and removed));

create or replace function remove_user(target uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_admin() then raise exception 'Super admin only'; end if;
  if target = auth.uid() then raise exception 'You cannot remove yourself'; end if;
  update profiles set removed = true where id = target;
  update auth.users set banned_until = now() + interval '100 years' where id = target;
end $$;
revoke execute on function remove_user(uuid) from public, anon;
grant execute on function remove_user(uuid) to authenticated;
