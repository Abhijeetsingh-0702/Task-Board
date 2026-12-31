create table task_comments (
  id bigint generated always as identity primary key,
  task_id bigint not null references tasks(id) on delete cascade,
  user_id uuid not null,
  author text not null,
  body text not null check (length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);

-- The database fills in who wrote it, so nobody can post as someone else.
create function set_author() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.user_id = auth.uid();
  new.author = (select name from profiles where id = auth.uid());
  new.created_at = now();
  return new;
end $$;
create trigger comment_author before insert on task_comments for each row execute function set_author();

alter table task_comments enable row level security;
-- If you can see the task (owner, super admin or shared), you can use its comments.
create policy read_comments on task_comments for select to authenticated
  using (exists (select 1 from tasks t where t.id = task_id));
create policy add_comments on task_comments for insert to authenticated
  with check (exists (select 1 from tasks t where t.id = task_id));
revoke all on task_comments from anon, authenticated;
grant select, insert on task_comments to authenticated;
