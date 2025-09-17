import { createRouter, createWebHistory, RouteRecordRaw } from 'vue-router'
import { useSessionStore } from '../stores/session'

const routes: RouteRecordRaw[] = [
  { path: '/login', component: () => import('../views/Login.vue') },
  {
    path: '/',
    component: () => import('../layouts/AppLayout.vue'),
    children: [
      { path: '', redirect: '/dashboard' },
      { path: 'dashboard', component: () => import('../views/Dashboard.vue') },

      // 报表
      { path: 'reports/purchase', component: () => import('../views/UnderConstruction.vue'), props: { title: '采购统计' } },
      { path: 'reports/requisition', component: () => import('../views/UnderConstruction.vue'), props: { title: '领料/成本统计' } },
      { path: 'reports/inventory', component: () => import('../views/UnderConstruction.vue'), props: { title: '库存明细/汇总' } },
      { path: 'reports/finance', component: () => import('../views/UnderConstruction.vue'), props: { title: '资金流水/账户余额' } },
      { path: 'reports/custom', component: () => import('../views/UnderConstruction.vue'), props: { title: '自定义报表' } },

      // 基础数据（接入真实页面）
      { path: 'basic/persons', component: () => import('../views/basic/RequisitionPersons.vue') },
      { path: 'basic/suppliers', component: () => import('../views/basic/Suppliers.vue') },
      { path: 'basic/warehouses', component: () => import('../views/basic/Warehouses.vue') },
      { path: 'basic/accounts', component: () => import('../views/basic/Accounts.vue') },
      { path: 'basic/items', component: () => import('../views/basic/IncomeExpenseItems.vue') },
      { path: 'basic/currencies', component: () => import('../views/basic/Currencies.vue') },
      { path: 'basic/sites', component: () => import('../views/basic/ConstructionSites.vue') },

      // 物资（接入真实页面）
      { path: 'materials/categories', component: () => import('../views/materials/Categories.vue') },
      { path: 'materials/units', component: () => import('../views/materials/Units.vue') },
      { path: 'materials', component: () => import('../views/materials/Materials.vue') },

      // 采购
      { path: 'purchase/orders', component: () => import('../views/UnderConstruction.vue'), props: { title: '采购开单' } },
      { path: 'purchase/records', component: () => import('../views/UnderConstruction.vue'), props: { title: '采购记录' } },
      { path: 'purchase/returns', component: () => import('../views/UnderConstruction.vue'), props: { title: '采购退货' } },
      { path: 'purchase/return-records', component: () => import('../views/UnderConstruction.vue'), props: { title: '退货记录' } },

      // 领料
      { path: 'requisition/orders', component: () => import('../views/UnderConstruction.vue'), props: { title: '领料开单' } },
      { path: 'requisition/records', component: () => import('../views/UnderConstruction.vue'), props: { title: '领料记录' } },
      { path: 'requisition/returns', component: () => import('../views/UnderConstruction.vue'), props: { title: '领料退库' } },
      { path: 'requisition/return-records', component: () => import('../views/UnderConstruction.vue'), props: { title: '退库记录' } },

      // 仓库
      { path: 'warehouse/entries', component: () => import('../views/UnderConstruction.vue'), props: { title: '入库任务' } },
      { path: 'warehouse/exits', component: () => import('../views/UnderConstruction.vue'), props: { title: '出库任务' } },
      { path: 'warehouse/inventory', component: () => import('../views/UnderConstruction.vue'), props: { title: '盘点' } },
      { path: 'warehouse/transfer', component: () => import('../views/UnderConstruction.vue'), props: { title: '调拨' } },
      { path: 'warehouse/ledger', component: () => import('../views/UnderConstruction.vue'), props: { title: '库存流水' } },

      // 财务
      { path: 'finance/payables', component: () => import('../views/UnderConstruction.vue'), props: { title: '应付欠款' } },
      { path: 'finance/payments', component: () => import('../views/UnderConstruction.vue'), props: { title: '付款' } },
      { path: 'finance/receipts', component: () => import('../views/UnderConstruction.vue'), props: { title: '收款' } },
      { path: 'finance/transfer', component: () => import('../views/UnderConstruction.vue'), props: { title: '账户转账' } },
      { path: 'finance/cashflow', component: () => import('../views/UnderConstruction.vue'), props: { title: '日常收支' } },
      { path: 'finance/ledger', component: () => import('../views/UnderConstruction.vue'), props: { title: '资金流水' } },
      { path: 'finance/invoices', component: () => import('../views/UnderConstruction.vue'), props: { title: '发票管理' } },

      // 设备
      { path: 'equipment/assets', component: () => import('../views/UnderConstruction.vue'), props: { title: '设备档案' } },
      { path: 'equipment/runs', component: () => import('../views/UnderConstruction.vue'), props: { title: '运行记录' } },
      { path: 'equipment/fuel', component: () => import('../views/UnderConstruction.vue'), props: { title: '加油记录' } },
      { path: 'equipment/maintenance', component: () => import('../views/UnderConstruction.vue'), props: { title: '维保记录' } },

      // 拌合站
      { path: 'mixing/plans', component: () => import('../views/UnderConstruction.vue'), props: { title: '生产计划' } },
      { path: 'mixing/records', component: () => import('../views/UnderConstruction.vue'), props: { title: '生产记录' } },
      { path: 'mixing/formulas', component: () => import('../views/UnderConstruction.vue'), props: { title: '配合比' } },

      // 通知中心
      { path: 'notifications/list', component: () => import('../views/UnderConstruction.vue'), props: { title: '消息列表' } },
      { path: 'notifications/templates', component: () => import('../views/UnderConstruction.vue'), props: { title: '消息模板' } },
      { path: 'notifications/subscriptions', component: () => import('../views/UnderConstruction.vue'), props: { title: '订阅设置' } },
      { path: 'notifications/history', component: () => import('../views/UnderConstruction.vue'), props: { title: '推送历史' } },
      { path: 'notifications/stats', component: () => import('../views/UnderConstruction.vue'), props: { title: '消息统计' } },

      // 系统管理
      { path: 'system/appearance', component: () => import('../views/UnderConstruction.vue'), props: { title: '界面外观' } },
      { path: 'system/roles', component: () => import('../views/UnderConstruction.vue'), props: { title: '角色权限' } },
      { path: 'system/users', component: () => import('../views/UnderConstruction.vue'), props: { title: '员工账号' } },
      { path: 'system/settings', component: () => import('../views/UnderConstruction.vue'), props: { title: '系统配置' } },
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach(async (to) => {
  const session = useSessionStore()
  if (to.path.startsWith('/login')) return
  if (session.loading) await session.init()
  if (!session.isAuthenticated) return '/login'
})

export default router
