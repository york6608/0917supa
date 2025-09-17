-- 恢复严格外键：为 materials 提供默认分类与默认单位，并恢复 NOT NULL

-- 1) 插入/更新默认分类与默认单位（使用固定 UUID，便于设置列默认值）
insert into material_categories (id, name, is_active)
values ('00000000-0000-0000-0000-000000000001', '未分类', true)
on conflict (name) do update set is_active = excluded.is_active;

insert into units (id, name, code, is_active)
values ('00000000-0000-0000-0000-000000000002', '默认单位', 'DEFAULT', true)
on conflict (code) do update set name = excluded.name, is_active = excluded.is_active;

-- 2) 为 materials 外键列设置默认值
alter table materials
  alter column category_id set default '00000000-0000-0000-0000-000000000001'::uuid,
  alter column base_unit_id set default '00000000-0000-0000-0000-000000000002'::uuid;

-- 3) 回填已有空值
update materials
   set category_id = coalesce(category_id, '00000000-0000-0000-0000-000000000001'::uuid),
       base_unit_id = coalesce(base_unit_id, '00000000-0000-0000-0000-000000000002'::uuid)
 where (category_id is null or base_unit_id is null);

-- 4) 恢复 NOT NULL 约束
alter table materials
  alter column category_id set not null,
  alter column base_unit_id set not null;
