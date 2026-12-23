-- Replace only the email and display name below. Run in Supabase SQL Editor.
do $$
declare
  target_email text := 'REPLACE_EMAIL';
  target_name text := 'REPLACE_NAME';
  target_id uuid;
begin
  if target_email='REPLACE_EMAIL' or target_name='REPLACE_NAME' or trim(target_name)='' then
    raise exception 'Replace email and display name first';
  end if;
  select id into strict target_id from auth.users
    where lower(email)=lower(trim(target_email)) and email_confirmed_at is not null and deleted_at is null;
  lock table public.r8_admins in share row exclusive mode;
  if exists(select 1 from public.r8_admins where id<>target_id) then
    raise exception 'An administrator already exists';
  end if;
  insert into public.r8_members(id,display_name) values(target_id,trim(target_name))
    on conflict(id) do nothing;
  insert into public.r8_admins(id) values(target_id) on conflict do nothing;
end $$;
select count(*) as admin_count from public.r8_admins;
