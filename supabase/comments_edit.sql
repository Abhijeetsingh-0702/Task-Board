alter table task_comments add column edited_at timestamptz;

-- Only the person who wrote a comment can edit it.
create function edit_comment(comment bigint, new_body text) returns void
language plpgsql security definer set search_path = public as $$
begin
  update task_comments c set body = new_body, edited_at = now()
  where c.id = comment and c.is_active = 1 and c.user_id = auth.uid()
    and not exists(select 1 from profiles where id = auth.uid() and removed)
    and (is_admin() or shared_with_me(c.task_id, false)
      or exists(select 1 from tasks t where t.id = c.task_id and t.assigned_to = auth.uid()));
  if not found then raise exception 'You cannot edit this comment'; end if;
end $$;
revoke execute on function edit_comment(bigint, text) from public, anon;
grant execute on function edit_comment(bigint, text) to authenticated;
