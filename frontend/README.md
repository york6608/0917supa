# 前端（无后端）运行指引

## 环境
复制 `env.example` 为 `.env.local` 并填写：

```
VITE_SUPABASE_URL=你的SupabaseURL
VITE_SUPABASE_ANON_KEY=你的AnonKey
```

## 安装与运行
```bash
npm install
npm run dev
```

## 登录
在 Supabase Auth 打开邮箱+密码登录，创建用户后可直接在本页面登录。

## 数据表
首次在 Supabase SQL Editor 依次执行：
- `supabase/migrations/0001_init.sql`
- `supabase/migrations/0002_relax_materials.sql`
- `supabase/functions.sql`
- `supabase/policies.sql`

> `0002_relax_materials.sql` 仅为无后端最小可用临时方案，后续可恢复严格外键并在 UI 先创建分类/单位后再建物资。
