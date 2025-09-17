-- 基础数据补充：领料人、收支项目、施工部位
create table if not exists requisition_persons (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  name text not null,
  phone text,
  initial_cost numeric(18,2) not null default 0,
  cost_status text not null default 'NORMAL',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists idx_req_persons_active on requisition_persons(is_active);

create table if not exists income_expense_items (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  item_type text not null check (item_type in ('INCOME','EXPENSE')),
  currency_id uuid references currencies(id),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(name, item_type)
);
create index if not exists idx_inc_items_type on income_expense_items(item_type);

create table if not exists construction_sites (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  name text not null,
  remark text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists idx_sites_active on construction_sites(is_active);
