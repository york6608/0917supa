-- 初始化 schema：公共表、基础数据、库存与台账（简化版，可迭代）
-- 注意：数量精度 decimal(18,6)，金额 decimal(18,2)

-- 扩展
create extension if not exists "uuid-ossp";

-- 基础：通用字典表（币种、仓库、供应商、单位、分类、物资）
create table if not exists currencies (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  code text not null unique,
  is_base boolean not null default false,
  rate_to_base numeric(18,6) not null default 1,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists warehouses (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  name text not null,
  manager text,
  phone text,
  address text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists suppliers (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  name text not null,
  tin text,
  vrn text,
  contact text,
  phone text,
  email text,
  address text,
  opening_payable_amount numeric(18,2) default 0,
  payable_status text default 'NORMAL',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists units (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  code text not null unique,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists material_categories (
  id uuid primary key default uuid_generate_v4(),
  name text not null unique,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists materials (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  name text not null,
  spec text,
  category_id uuid not null references material_categories(id),
  base_unit_id uuid not null references units(id),
  support_multi_unit boolean not null default false,
  enable_warning boolean not null default false,
  warning_threshold numeric(18,6) not null default 0,
  average_purchase_price numeric(18,2) not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- 单位换算（可选：采购/库存/出入库单位）
create table if not exists material_unit_conversions (
  id uuid primary key default uuid_generate_v4(),
  material_id uuid not null references materials(id) on delete cascade,
  unit_id uuid not null references units(id),
  unit_type text not null check (unit_type in ('base','purchase','inventory','inout')),
  conversion_rate numeric(18,6) not null check (conversion_rate > 0),
  unique (material_id, unit_type)
);

-- 库存与台账
create table if not exists inventory (
  id uuid primary key default uuid_generate_v4(),
  material_id uuid not null references materials(id),
  warehouse_id uuid not null references warehouses(id),
  quantity numeric(18,6) not null default 0,
  average_cost numeric(18,2) not null default 0,
  unique (material_id, warehouse_id)
);

create index if not exists idx_inventory_material on inventory(material_id);
create index if not exists idx_inventory_warehouse on inventory(warehouse_id);

create table if not exists inventory_ledger (
  id uuid primary key default uuid_generate_v4(),
  material_id uuid not null references materials(id),
  warehouse_id uuid not null references warehouses(id),
  transaction_type text not null, -- ENTRY/EXIT/ADJUST/TRANSFER
  direction text not null check (direction in ('IN','OUT')),
  quantity numeric(18,6) not null,
  unit_cost numeric(18,2) not null default 0,
  total_amount numeric(18,2) not null default 0,
  balance_quantity numeric(18,6) not null default 0,
  balance_amount numeric(18,2) not null default 0,
  related_id uuid,
  description text,
  created_at timestamptz not null default now()
);
create index if not exists idx_inv_ledger_mat_wh on inventory_ledger(material_id, warehouse_id, created_at);

-- 财务：账户、供应商欠款、资金流水
create table if not exists accounts (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  name text not null,
  account_type text not null check (account_type in ('CASH','BANK','EWALLET','OTHER')),
  account_no text,
  currency_id uuid references currencies(id),
  opening_balance numeric(18,2) not null default 0,
  balance numeric(18,2) not null default 0,
  balance_status text default 'NORMAL',
  created_at timestamptz not null default now()
);

create table if not exists supplier_balances (
  id uuid primary key default uuid_generate_v4(),
  supplier_id uuid not null references suppliers(id),
  currency_id uuid not null references currencies(id),
  balance numeric(18,2) not null default 0,
  unique (supplier_id, currency_id)
);

create table if not exists finance_ledger (
  id uuid primary key default uuid_generate_v4(),
  account_id uuid references accounts(id),
  supplier_id uuid references suppliers(id),
  requisition_person_id uuid,
  construction_site_id uuid,
  direction text not null check (direction in ('DEBIT','CREDIT')),
  transaction_type text not null,
  amount numeric(18,2) not null,
  balance numeric(18,2),
  related_id uuid,
  description text,
  created_at timestamptz not null default now()
);
create index if not exists idx_fin_ledger_acc on finance_ledger(account_id, created_at);
create index if not exists idx_fin_ledger_sup on finance_ledger(supplier_id, created_at);

-- 审计日志（最简）
create table if not exists audit_logs (
  id uuid primary key default uuid_generate_v4(),
  actor_id uuid,
  action text not null,
  object_type text,
  object_id uuid,
  changes jsonb,
  created_at timestamptz not null default now()
);
