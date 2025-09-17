<template>
  <el-container style="height:100vh;">
    <el-aside :width="collapsed ? '64px' : '220px'" style="border-right:1px solid #eee;">
      <div class="logo" @click="$router.push('/dashboard')">
        <el-icon style="margin-right:8px"><Grid /></el-icon>
        <span v-show="!collapsed">SRBG</span>
      </div>
      <el-menu :default-active="activePath" class="el-menu-vertical" :collapse="collapsed" router>
        <el-menu-item index="/dashboard"><el-icon><DataAnalysis /></el-icon><span>工作台</span></el-menu-item>

        <el-sub-menu index="reports">
          <template #title><el-icon><TrendCharts /></el-icon><span>报表中心</span></template>
          <el-menu-item index="/reports/purchase">采购统计</el-menu-item>
          <el-menu-item index="/reports/requisition">领料/成本统计</el-menu-item>
          <el-menu-item index="/reports/inventory">库存明细/汇总</el-menu-item>
          <el-menu-item index="/reports/finance">资金流水/账户余额</el-menu-item>
          <el-menu-item index="/reports/custom">自定义报表</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="basic">
          <template #title><el-icon><Collection /></el-icon><span>基础数据</span></template>
          <el-menu-item index="/basic/persons">领料人</el-menu-item>
          <el-menu-item index="/basic/suppliers">供应商</el-menu-item>
          <el-menu-item index="/basic/warehouses">仓库信息</el-menu-item>
          <el-menu-item index="/basic/accounts">结算账户</el-menu-item>
          <el-menu-item index="/basic/items">收支项目</el-menu-item>
          <el-menu-item index="/basic/currencies">币种</el-menu-item>
          <el-menu-item index="/basic/sites">施工部位</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="materials">
          <template #title><el-icon><Box /></el-icon><span>物资</span></template>
          <el-menu-item index="/materials/categories">分类</el-menu-item>
          <el-menu-item index="/materials/units">单位</el-menu-item>
          <el-menu-item index="/materials">物资库</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="purchase">
          <template #title><el-icon><ShoppingCart /></el-icon><span>采购</span></template>
          <el-menu-item index="/purchase/orders">采购开单</el-menu-item>
          <el-menu-item index="/purchase/records">采购记录</el-menu-item>
          <el-menu-item index="/purchase/returns">采购退货</el-menu-item>
          <el-menu-item index="/purchase/return-records">退货记录</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="requisition">
          <template #title><el-icon><Tickets /></el-icon><span>领料</span></template>
          <el-menu-item index="/requisition/orders">领料开单</el-menu-item>
          <el-menu-item index="/requisition/records">领料记录</el-menu-item>
          <el-menu-item index="/requisition/returns">领料退库</el-menu-item>
          <el-menu-item index="/requisition/return-records">退库记录</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="warehouse">
          <template #title><el-icon><House /></el-icon><span>仓库</span></template>
          <el-menu-item index="/warehouse/entries">入库任务</el-menu-item>
          <el-menu-item index="/warehouse/exits">出库任务</el-menu-item>
          <el-menu-item index="/warehouse/inventory">盘点</el-menu-item>
          <el-menu-item index="/warehouse/transfer">调拨</el-menu-item>
          <el-menu-item index="/warehouse/ledger">库存流水</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="finance">
          <template #title><el-icon><CreditCard /></el-icon><span>财务</span></template>
          <el-menu-item index="/finance/payables">应付欠款</el-menu-item>
          <el-menu-item index="/finance/payments">付款</el-menu-item>
          <el-menu-item index="/finance/receipts">收款</el-menu-item>
          <el-menu-item index="/finance/transfer">账户转账</el-menu-item>
          <el-menu-item index="/finance/cashflow">日常收支</el-menu-item>
          <el-menu-item index="/finance/ledger">资金流水</el-menu-item>
          <el-menu-item index="/finance/invoices">发票管理</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="equipment">
          <template #title><el-icon><Cpu /></el-icon><span>设备</span></template>
          <el-menu-item index="/equipment/assets">设备档案</el-menu-item>
          <el-menu-item index="/equipment/runs">运行记录</el-menu-item>
          <el-menu-item index="/equipment/fuel">加油记录</el-menu-item>
          <el-menu-item index="/equipment/maintenance">维保记录</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="mixing">
          <template #title><el-icon><Management /></el-icon><span>拌合站</span></template>
          <el-menu-item index="/mixing/plans">生产计划</el-menu-item>
          <el-menu-item index="/mixing/records">生产记录</el-menu-item>
          <el-menu-item index="/mixing/formulas">配合比</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="notifications">
          <template #title><el-icon><Bell /></el-icon><span>通知中心</span></template>
          <el-menu-item index="/notifications/list">消息列表</el-menu-item>
          <el-menu-item index="/notifications/templates">消息模板</el-menu-item>
          <el-menu-item index="/notifications/subscriptions">订阅设置</el-menu-item>
          <el-menu-item index="/notifications/history">推送历史</el-menu-item>
          <el-menu-item index="/notifications/stats">消息统计</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="system">
          <template #title><el-icon><Setting /></el-icon><span>系统管理</span></template>
          <el-menu-item index="/system/appearance">界面外观</el-menu-item>
          <el-menu-item index="/system/roles">角色权限</el-menu-item>
          <el-menu-item index="/system/users">员工账号</el-menu-item>
          <el-menu-item index="/system/settings">系统配置</el-menu-item>
        </el-sub-menu>
      </el-menu>
    </el-aside>

    <el-container>
      <el-header class="app-header">
        <el-space>
          <el-button text @click="collapsed = !collapsed" :icon="collapsed ? Expand : Fold" />
          <span class="title">SRBG 物资设备管理系统</span>
        </el-space>
        <div class="spacer"></div>
        <el-space>
          <el-dropdown>
            <span class="el-dropdown-link">
              <el-icon><User /></el-icon>
              <span>{{ userEmail }}</span>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item @click="logout">退出登录</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </el-space>
      </el-header>
      <el-main style="padding:16px;background:#f7f8fa;">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useSessionStore } from '../stores/session'
import { Grid, DataAnalysis, TrendCharts, Collection, Box, ShoppingCart, Tickets, House, CreditCard, Cpu, Management, Bell, Setting, User, Fold, Expand } from '@element-plus/icons-vue'

const route = useRoute()
const router = useRouter()
const session = useSessionStore()

const collapsed = ref(false)
const activePath = computed(() => route.path)
const userEmail = computed(() => session.user?.email || '')

function goto(path: string) { router.push(path) }
async function logout() { await session.signOut(); router.replace('/login') }
</script>

<style>
.logo{ height:56px; display:flex; align-items:center; padding:0 12px; cursor:pointer; font-weight:600; }
.el-menu-vertical{ border-right:none; }
.app-header{ display:flex; align-items:center; height:56px; border-bottom:1px solid #eee; }
.app-header .spacer{ flex:1; }
.title{ font-weight:600; }
</style>
