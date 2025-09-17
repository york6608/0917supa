# SRBG + Supabase 集成指引

本项目将使用 Supabase Cloud 提供的 Postgres、Auth、Storage 能力，结合前端无后端方案或后端应用层。默认当前为“无后端”模式（前端直连 Supabase）。

## 架构选项
- 方案 A：无后端（前端直连 Supabase PostgREST/Auth/Storage）。
- 方案 B：Supabase 作为基础设施 + 后端应用层（Django/DRF 等）。

## 快速开始
1) 旋转密钥：在 Supabase 控制台重新生成 `anon` 与 `service_role` 并更新部署端配置。
2) 配置环境变量：
   - 前端：复制 `frontend/env.example` 为 `frontend/.env.local`，填写 `VITE_SUPABASE_URL`、`VITE_SUPABASE_ANON_KEY`。
3) 初始化数据库：在 Supabase SQL Editor 依次执行：
   - `supabase/migrations/0001_init.sql`
   - （如已执行过可跳过）`supabase/migrations/0002_relax_materials.sql`
   - `supabase/migrations/0003_restore_materials_notnull.sql`
   - `supabase/functions.sql`
   - `supabase/policies.sql`
4) 前端接入：在 `frontend/` 目录执行 `npm install && npm run dev`。

## 注意事项
- 不在前端暴露 `SERVICE_ROLE_KEY`。
- RLS 当前为 authenticated 放行演示，生产需按仓库/用户等维度细化。
