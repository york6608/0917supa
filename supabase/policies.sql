-- 基础 RLS 设置：示例对若干表启用 RLS 并对 authenticated 放行

-- 启用 RLS（根据表逐步开启）
alter table if exists currencies enable row level security;
alter table if exists warehouses enable row level security;
alter table if exists suppliers enable row level security;
alter table if exists units enable row level security;
alter table if exists material_categories enable row level security;
alter table if exists materials enable row level security;
alter table if exists material_unit_conversions enable row level security;
alter table if exists inventory enable row level security;
alter table if exists inventory_ledger enable row level security;
alter table if exists accounts enable row level security;
alter table if exists supplier_balances enable row level security;
alter table if exists finance_ledger enable row level security;
alter table if exists audit_logs enable row level security;

-- 新增：基础数据扩展表
alter table if exists requisition_persons enable row level security;
alter table if exists income_expense_items enable row level security;
alter table if exists construction_sites enable row level security;

-- 简化策略：authenticated 全表读写（请在生产前细化）
-- currencies
DROP POLICY IF EXISTS p_read_all_on_currencies ON currencies;
CREATE POLICY p_read_all_on_currencies
ON currencies FOR SELECT
TO authenticated USING (true);

DROP POLICY IF EXISTS p_write_all_on_currencies ON currencies;
CREATE POLICY p_write_all_on_currencies
ON currencies FOR INSERT
TO authenticated WITH CHECK (true);

DROP POLICY IF EXISTS p_update_all_on_currencies ON currencies;
CREATE POLICY p_update_all_on_currencies
ON currencies FOR UPDATE
TO authenticated USING (true) WITH CHECK (true);

-- units
DROP POLICY IF EXISTS p_sel_units ON units;
CREATE POLICY p_sel_units ON units FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_ins_units ON units;
CREATE POLICY p_ins_units ON units FOR INSERT TO authenticated WITH CHECK (true);
DROP POLICY IF EXISTS p_upd_units ON units;
CREATE POLICY p_upd_units ON units FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

-- materials
DROP POLICY IF EXISTS p_sel_materials ON materials;
CREATE POLICY p_sel_materials ON materials FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_materials ON materials;
CREATE POLICY p_mut_materials ON materials FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- inventory
DROP POLICY IF EXISTS p_sel_inventory ON inventory;
CREATE POLICY p_sel_inventory ON inventory FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_inventory ON inventory;
CREATE POLICY p_mut_inventory ON inventory FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- finance_ledger（通常只读，按需放开写入）
DROP POLICY IF EXISTS p_sel_finledger ON finance_ledger;
CREATE POLICY p_sel_finledger ON finance_ledger FOR SELECT TO authenticated USING (true);

-- requisition_persons
DROP POLICY IF EXISTS p_sel_req_persons ON requisition_persons;
CREATE POLICY p_sel_req_persons ON requisition_persons FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_req_persons ON requisition_persons;
CREATE POLICY p_mut_req_persons ON requisition_persons FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- income_expense_items
DROP POLICY IF EXISTS p_sel_inc_items ON income_expense_items;
CREATE POLICY p_sel_inc_items ON income_expense_items FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_inc_items ON income_expense_items;
CREATE POLICY p_mut_inc_items ON income_expense_items FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- construction_sites
DROP POLICY IF EXISTS p_sel_sites ON construction_sites;
CREATE POLICY p_sel_sites ON construction_sites FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_sites ON construction_sites;
CREATE POLICY p_mut_sites ON construction_sites FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- suppliers
DROP POLICY IF EXISTS p_sel_suppliers ON suppliers;
CREATE POLICY p_sel_suppliers ON suppliers FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_suppliers ON suppliers;
CREATE POLICY p_mut_suppliers ON suppliers FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- warehouses
DROP POLICY IF EXISTS p_sel_warehouses ON warehouses;
CREATE POLICY p_sel_warehouses ON warehouses FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_warehouses ON warehouses;
CREATE POLICY p_mut_warehouses ON warehouses FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- accounts
DROP POLICY IF EXISTS p_sel_accounts ON accounts;
CREATE POLICY p_sel_accounts ON accounts FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS p_mut_accounts ON accounts;
CREATE POLICY p_mut_accounts ON accounts FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 注意：生产环境务必最小权限化，根据用户、仓库、租户（单租户可按用户）进一步约束
