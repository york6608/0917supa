-- 用户名登录支持：profiles 表 + 触发器 + RPC（SECURITY DEFINER）

-- 1) profiles 表（与 auth.users 对应）
create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null,
  email text not null,
  created_at timestamptz not null default now(),
  unique (username)
);

-- 大小写不敏感唯一约束（表达式索引）
create unique index if not exists profiles_username_ci_idx on profiles (lower(username));

-- 2) 生成默认用户名函数（从 email 前缀派生，冲突则追加序号）
create or replace function gen_default_username(p_email text)
returns text as $$
declare
  base text := regexp_replace(split_part(p_email, '@', 1), '[^a-zA-Z0-9_]+', '', 'g');
  candidate text := base;
  i int := 0;
begin
  if base is null or length(base) = 0 then
    base := 'user';
    candidate := base;
  end if;
  while exists(select 1 from profiles where lower(username) = lower(candidate)) loop
    i := i + 1;
    candidate := base || '_' || i::text;
  end loop;
  return candidate;
end;
$$ language plpgsql;

-- 3) 触发器：auth.users 新增 -> 初始化 profiles（若不存在）
create or replace function handle_new_user_profile()
returns trigger as $$
begin
  insert into profiles (id, username, email)
  values (new.id, gen_default_username(new.email), new.email)
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user_profile();

-- 3.1) 回填现有用户
insert into profiles (id, username, email)
select u.id, gen_default_username(u.email), u.email
from auth.users u
where not exists (select 1 from profiles p where p.id = u.id);

-- 4) RLS：默认仅本人可读写
alter table if exists profiles enable row level security;

drop policy if exists p_profiles_select_self on profiles;
create policy p_profiles_select_self on profiles
for select to authenticated using (id = auth.uid());

drop policy if exists p_profiles_update_self on profiles;
create policy p_profiles_update_self on profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- 5) RPC：根据用户名查邮箱
create or replace function get_email_by_username(p_username text)
returns text as $$
declare v_email text;
begin
  select email into v_email from profiles where lower(username) = lower(p_username) limit 1;
  return v_email;
end;
$$ language plpgsql security definer set search_path = public;

revoke all on function get_email_by_username(text) from public;
grant execute on function get_email_by_username(text) to anon, authenticated;
