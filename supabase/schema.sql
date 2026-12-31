create table profiles (
  id uuid primary key references auth.users on delete cascade,
  name text not null,
  role text not null default 'user' check (role in ('super_admin','user'))
);
create table tasks (
  id bigint generated always as identity primary key,
  title text not null,
  description text not null default '',
  status text not null default 'todo'
    check (status in ('todo','in_progress','dev_completed','testing','done')),
  assigned_to uuid not null references profiles(id),
  task_date date not null default current_date,
  is_active smallint not null default 1 check (is_active in (0,1)),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now(),
  completed_at timestamptz
);

create function is_admin() returns boolean language sql stable security definer set search_path = public as
$$ select exists(select 1 from profiles where id = auth.uid() and role = 'super_admin') $$;

create function new_profile() returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into profiles(id, name)
  values (new.id, coalesce(new.raw_user_meta_data->>'name', split_part(new.email,'@',1)));
  return new;
end $$;
create trigger on_user_created after insert on auth.users for each row execute function new_profile();

create function guard_task() returns trigger language plpgsql as $$
begin
  if tg_op = 'UPDATE' and auth.uid() is not null and not is_admin() and
     (old.is_active = 0 or new.is_active <> old.is_active or new.assigned_to <> old.assigned_to
      or new.created_by is distinct from old.created_by) then
    raise exception 'Only the super admin can do this';
  end if;
  new.updated_at = now();
  if new.status <> 'done' then new.completed_at = null;
  elsif tg_op = 'INSERT' or old.status <> 'done' then new.completed_at = now();
  else new.completed_at = old.completed_at;
  end if;
  return new;
end $$;
create trigger task_guard before insert or update on tasks for each row execute function guard_task();

alter table profiles enable row level security;
alter table tasks enable row level security;
create policy read_profiles on profiles for select to authenticated using (id = auth.uid() or is_admin());
create policy read_tasks on tasks for select to authenticated using (assigned_to = auth.uid() or is_admin());
create policy add_tasks on tasks for insert to authenticated
  with check (is_admin() or (assigned_to = auth.uid() and created_by = auth.uid() and is_active = 1));
create policy edit_tasks on tasks for update to authenticated
  using (assigned_to = auth.uid() or is_admin()) with check (assigned_to = auth.uid() or is_admin());

revoke all on profiles, tasks from anon, authenticated;
grant select on profiles to authenticated;
grant select, insert, update on tasks to authenticated;
grant all on profiles, tasks to service_role;
