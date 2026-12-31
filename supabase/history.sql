create table task_history (
  id bigint generated always as identity primary key,
  task_id bigint not null references tasks(id) on delete cascade,
  user_id uuid,
  changes text not null,
  changed_at timestamptz not null default now()
);
alter table task_history enable row level security;
revoke all on task_history from anon, authenticated;

create function status_name(s smallint) returns text language sql immutable as
$$ select (array['To do','In progress','Development completed','In testing','Done'])[s] $$;

create function log_task() returns trigger language plpgsql security definer set search_path = public as $$
declare c text;
begin
  c := concat_ws('; ',
    case when new.title <> old.title then 'Title: ' || old.title || ' → ' || new.title end,
    case when new.description <> old.description then 'Description: ' || new.description end,
    case when new.status <> old.status then 'Status: ' || status_name(old.status) || ' → ' || status_name(new.status) end,
    case when new.task_date <> old.task_date then 'Date: ' || old.task_date || ' → ' || new.task_date end,
    case when new.assigned_to <> old.assigned_to then 'Reassigned' end,
    case when new.is_active <> old.is_active then case when new.is_active = 0 then 'Deleted' else 'Restored' end end);
  if c <> '' then
    insert into task_history(task_id, user_id, changes) values (new.id, auth.uid(), c);
  end if;
  return new;
end $$;
create trigger task_log after update on tasks for each row execute function log_task();

-- Only the task owner and super admin can see access and history.
create function shared_list() returns table(task_id bigint, name text, can_edit boolean)
language sql stable security definer set search_path = public as $$
  select s.task_id, p.name, s.can_edit from task_shares s
  join tasks t on t.id = s.task_id join profiles p on p.id = s.user_id
  where (t.assigned_to = auth.uid() or is_admin()) and not p.removed
    and not exists(select 1 from profiles where id = auth.uid() and removed) $$;

create function history_of(task bigint) returns table(name text, changes text, changed_at timestamptz)
language sql stable security definer set search_path = public as $$
  select coalesce(p.name, 'Database'), h.changes, h.changed_at from task_history h
  join tasks t on t.id = h.task_id left join profiles p on p.id = h.user_id
  where h.task_id = task and (t.assigned_to = auth.uid() or is_admin())
    and not exists(select 1 from profiles where id = auth.uid() and removed)
  order by h.changed_at desc $$;

revoke execute on function shared_list(), history_of(bigint) from public, anon;
grant execute on function shared_list(), history_of(bigint) to authenticated;
