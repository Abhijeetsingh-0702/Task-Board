-- Run once. Status: 1 To do, 2 In progress, 3 Dev completed, 4 Testing, 5 Done.
-- Role: 1 super admin, 2 user.
alter table tasks drop constraint tasks_status_check;
alter table tasks alter column status drop default;
alter table tasks alter column status type smallint using
  case status when 'todo' then 1 when 'in_progress' then 2
    when 'dev_completed' then 3 when 'testing' then 4 when 'done' then 5 end;
alter table tasks alter column status set default 1,
  add constraint tasks_status_check check (status between 1 and 5);

alter table profiles drop constraint profiles_role_check;
alter table profiles alter column role drop default;
alter table profiles alter column role type smallint using
  case role when 'super_admin' then 1 else 2 end;
alter table profiles alter column role set default 2,
  add constraint profiles_role_check check (role in (1,2));

create or replace function is_admin() returns boolean language sql stable security definer set search_path = public as
$$ select exists(select 1 from profiles where id = auth.uid() and role = 1) $$;

create or replace function guard_task() returns trigger language plpgsql as $$
begin
  if tg_op = 'UPDATE' and auth.uid() is not null and not is_admin() and
     (old.is_active = 0 or new.is_active <> old.is_active or new.assigned_to <> old.assigned_to
      or new.created_by is distinct from old.created_by) then
    raise exception 'Only the super admin can do this';
  end if;
  new.updated_at = now();
  if new.status <> 5 then new.completed_at = null;
  elsif tg_op = 'INSERT' or old.status <> 5 then new.completed_at = now();
  else new.completed_at = old.completed_at;
  end if;
  return new;
end $$;

-- Sharing
create table task_shares (
  task_id bigint references tasks(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade,
  can_edit boolean not null default false,
  primary key (task_id, user_id)
);
alter table task_shares enable row level security;
create policy my_shares on task_shares for select to authenticated using (user_id = auth.uid());
revoke all on task_shares from anon, authenticated;
grant select on task_shares to authenticated;

create function shared_with_me(t bigint, need_edit boolean) returns boolean
language sql stable security definer set search_path = public as
$$ select exists(select 1 from task_shares where task_id = t and user_id = auth.uid()
   and (can_edit or not need_edit)) $$;

create function shares_with_me(owner uuid) returns boolean
language sql stable security definer set search_path = public as
$$ select exists(select 1 from task_shares s join tasks t on t.id = s.task_id
   where s.user_id = auth.uid() and t.assigned_to = owner) $$;

create policy read_shared on tasks for select to authenticated using (shared_with_me(id, false));
create policy edit_shared on tasks for update to authenticated
  using (shared_with_me(id, true)) with check (shared_with_me(id, true));
create policy read_sharers on profiles for select to authenticated using (shares_with_me(id));

-- access: 'view', 'edit' or 'remove'
create function share_task(task bigint, email text, access text) returns void
language plpgsql security definer set search_path = public as $$
declare target uuid;
begin
  if not exists(select 1 from tasks where id = task and is_active = 1
      and (assigned_to = auth.uid() or is_admin()))
    or exists(select 1 from profiles where id = auth.uid() and removed) then
    raise exception 'You cannot share this task';
  end if;
  select u.id into target from auth.users u join profiles p on p.id = u.id
    where lower(u.email) = lower(trim(share_task.email)) and not p.removed;
  if target is null then raise exception 'No user with that email'; end if;
  if access = 'remove' then
    delete from task_shares where task_id = task and user_id = target;
  else
    insert into task_shares values (task, target, access = 'edit')
    on conflict (task_id, user_id) do update set can_edit = excluded.can_edit;
  end if;
end $$;
revoke execute on function share_task(bigint, text, text) from public, anon;
grant execute on function share_task(bigint, text, text) to authenticated;
