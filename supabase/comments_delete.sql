-- is_active: 1 = comment exists, 0 = deleted
alter table task_comments
  add column is_active smallint not null default 1 check (is_active in (0,1)),
  add column deleted_at timestamptz,
  add column deleted_by uuid;

-- Deleted comments are no longer returned to the app.
drop policy read_comments on task_comments;
create policy read_comments on task_comments for select to authenticated
  using (is_active = 1 and exists (select 1 from tasks t where t.id = task_id));

create function delete_comment(comment bigint) returns void
language plpgsql security definer set search_path = public as $$
begin
  update task_comments c set is_active = 0, deleted_at = now(), deleted_by = auth.uid()
  where c.id = comment and c.is_active = 1
    and not exists(select 1 from profiles where id = auth.uid() and removed)
    and (is_admin() or (c.user_id = auth.uid() and (
      shared_with_me(c.task_id, false)
      or exists(select 1 from tasks t where t.id = c.task_id and t.assigned_to = auth.uid()))));
  if not found then raise exception 'You cannot delete this comment'; end if;
end $$;
revoke execute on function delete_comment(bigint) from public, anon;
grant execute on function delete_comment(bigint) to authenticated;
