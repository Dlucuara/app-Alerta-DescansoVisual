-- Lets signed-in users delete their own account (FR-20). Every table with
-- the user's data references auth.users with "on delete cascade", so their
-- settings, scheduler state, history, push tokens and call counts go too.

-- Security definer because users cannot write to auth.users. It takes no
-- parameters: it can only delete the account of the session that calls it.
create function public.delete_account() returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not signed in' using errcode = 'insufficient_privilege';
  end if;
  delete from auth.users where id = uid;
end;
$$;

revoke execute on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
