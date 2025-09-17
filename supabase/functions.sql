-- 通用函数：统一编号生成（前缀+日期+序号）与更新时间戳

-- 序列表（可按业务拆分，这里用一张表简化）
create table if not exists numbering_sequences (
  id uuid primary key default uuid_generate_v4(),
  prefix text not null,
  date_key date not null,
  seq int not null default 0,
  unique(prefix, date_key)
);

create or replace function generate_number(p_prefix text)
returns text as $$
declare
  v_today date := current_date;
  v_seq int;
  v_formatted text;
begin
  insert into numbering_sequences(prefix, date_key, seq)
  values (p_prefix, v_today, 0)
  on conflict(prefix, date_key) do nothing;

  update numbering_sequences
     set seq = numbering_sequences.seq + 1
   where prefix = p_prefix and date_key = v_today
  returning seq into v_seq;

  v_formatted := p_prefix || to_char(v_today, 'YYYYMMDD') || '-' || lpad(v_seq::text, 3, '0');
  return v_formatted;
end;
$$ language plpgsql;

-- 通用更新时间戳触发器（若有 updated_at 字段）
create or replace function set_updated_at()
returns trigger as $$
begin
  if new is distinct from old then
    new.updated_at = now();
  end if;
  return new;
end;
$$ language plpgsql;
