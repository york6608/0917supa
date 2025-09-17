<template>
  <el-card shadow="never">
    <template #header>
      <div style="display:flex;justify-content:space-between;align-items:center;">
        <span>供应商</span>
        <el-space>
          <el-button type="primary" @click="openCreate">新增</el-button>
          <el-button @click="loadData" :loading="loading">刷新</el-button>
        </el-space>
      </div>
    </template>

    <el-table :data="items" v-loading="loading" style="width:100%">
      <el-table-column prop="code" label="编号" width="140" />
      <el-table-column prop="name" label="名称" />
      <el-table-column prop="contact" label="联系人" width="140" />
      <el-table-column prop="phone" label="电话" width="160" />
      <el-table-column prop="email" label="邮箱" width="200" />
      <el-table-column prop="address" label="地址" />
      <el-table-column label="状态" width="100">
        <template #default="{ row }">{{ row.is_active ? '启用' : '停用' }}</template>
      </el-table-column>
      <el-table-column label="操作" width="200">
        <template #default="{ row }">
          <el-space>
            <el-button size="small" @click="openEdit(row)">编辑</el-button>
            <el-button size="small" type="danger" @click="remove(row)">删除</el-button>
          </el-space>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="visible" :title="editing ? '编辑供应商' : '新增供应商'" width="680px">
      <el-form :model="form" label-width="96px">
        <el-row :gutter="12">
          <el-col :span="12"><el-form-item label="编号"><el-input v-model="form.code" placeholder="系统自动生成（不可编辑）" disabled /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="名称"><el-input v-model="form.name" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="联系人"><el-input v-model="form.contact" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="电话"><el-input v-model="form.phone" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="邮箱"><el-input v-model="form.email" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="地址"><el-input v-model="form.address" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="TIN"><el-input v-model="form.tin" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="VRN"><el-input v-model="form.vrn" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="初期欠款"><el-input v-model.number="form.opening_payable_amount" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="欠款状态">
            <el-select v-model="form.payable_status" style="width:200px">
              <el-option label="NORMAL" value="NORMAL" />
              <el-option label="OVERDUE" value="OVERDUE" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="启用"><el-switch v-model="form.is_active" /></el-form-item></el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-space>
          <el-button @click="visible = false">取消</el-button>
          <el-button type="primary" :loading="submitting" @click="submit">保存</el-button>
        </el-space>
      </template>
    </el-dialog>

    <el-alert v-if="error" :title="error" type="error" show-icon style="margin-top:12px" />
  </el-card>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { supabase } from '../../supabase'

const items = ref<any[]>([])
const loading = ref(false)
const submitting = ref(false)
const error = ref('')

const visible = ref(false)
const editing = ref(false)
const currentId = ref<string | null>(null)
const form = reactive({
  code: '', name: '', contact: '', phone: '', email: '', address: '', tin: '', vrn: '',
  opening_payable_amount: 0, payable_status: 'NORMAL', is_active: true
})

async function loadData() {
  error.value = ''
  loading.value = true
  const { data, error: e } = await supabase
    .from('suppliers')
    .select('*')
    .order('created_at', { ascending: false })
  loading.value = false
  if (e) error.value = e.message
  else items.value = data || []
}

function openCreate() {
  editing.value = false
  currentId.value = null
  Object.assign(form, { code: '', name: '', contact: '', phone: '', email: '', address: '', tin: '', vrn: '', opening_payable_amount: 0, payable_status: 'NORMAL', is_active: true })
  visible.value = true
}

function openEdit(row: any) {
  editing.value = true
  currentId.value = row.id
  Object.assign(form, { ...row })
  visible.value = true
}

async function submit() {
  submitting.value = true
  const { code, ...payload } = form as any
  let e
  if (editing.value && currentId.value) {
    ;({ error: e } = await supabase.from('suppliers').update(payload).eq('id', currentId.value))
  } else {
    ;({ error: e } = await supabase.from('suppliers').insert(payload))
  }
  submitting.value = false
  if (e) error.value = e.message
  else { visible.value = false; await loadData() }
}

async function remove(row: any) {
  const { error: e } = await supabase.from('suppliers').delete().eq('id', row.id)
  if (e) error.value = e.message
  else await loadData()
}

onMounted(loadData)
</script>
