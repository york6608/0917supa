-- 自动编号：无日期前缀 + 固定位数流水号（如 MAT0001 / S001）

-- 简单序列表：prefix 唯一
create table if not exists simple_number_sequences (
  prefix text primary key,
  seq int not null default 0
);

create or replace function generate_simple_number(p_prefix text, p_width int)
returns text as $$
declare
  v_seq int;
  v_formatted text;
begin
  insert into simple_number_sequences(prefix, seq)
  values (p_prefix, 0)
  on conflict(prefix) do nothing;

  update simple_number_sequences
     set seq = simple_number_sequences.seq + 1
   where prefix = p_prefix
  returning seq into v_seq;

  v_formatted := p_prefix || lpad(v_seq::text, p_width, '0');
  return v_formatted;
end;
$$ language plpgsql;

-- 通用触发器函数：使用 TG_ARGV[0]=prefix, TG_ARGV[1]=width；总是覆盖 new.code
create or replace function set_code_if_missing()
returns trigger as $$
declare
  v_prefix text := TG_ARGV[0];
  v_width int := TG_ARGV[1]::int;
begin
  new.code = generate_simple_number(v_prefix, v_width);
  return new;
end;
$$ language plpgsql;

-- materials: MAT0001（4位）
drop trigger if exists trg_mat_autocode on materials;
create trigger trg_mat_autocode
before insert on materials
for each row execute function set_code_if_missing('MAT','4');

-- suppliers: S001（3位）
drop trigger if exists trg_sup_autocode on suppliers;
create trigger trg_sup_autocode
before insert on suppliers
for each row execute function set_code_if_missing('S','3');

-- warehouses: WH001（3位）
drop trigger if exists trg_wh_autocode on warehouses;
create trigger trg_wh_autocode
before insert on warehouses
for each row execute function set_code_if_missing('WH','3');

-- accounts: A001（3位）
drop trigger if exists trg_acc_autocode on accounts;
create trigger trg_acc_autocode
before insert on accounts
for each row execute function set_code_if_missing('A','3');

-- requisition_persons: C001（3位）
drop trigger if exists trg_rp_autocode on requisition_persons;
create trigger trg_rp_autocode
before insert on requisition_persons
for each row execute function set_code_if_missing('C','3');

-- construction_sites: CS001（3位）
drop trigger if exists trg_cs_autocode on construction_sites;
create trigger trg_cs_autocode
before insert on construction_sites
for each row execute function set_code_if_missing('CS','3');
