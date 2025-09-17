<template>
  <el-card shadow="never">
    <template #header>
      <div style="display:flex;justify-content:space-between;align-items:center;">
        <span>币种</span>
        <el-space>
          <el-button type="primary" @click="openCreate">新增</el-button>
          <el-button @click="loadData" :loading="loading">刷新</el-button>
        </el-space>
      </div>
    </template>

    <el-table :data="items" v-loading="loading">
      <el-table-column prop="name" label="名称" />
      <el-table-column prop="code" label="代码" width="140" />
      <el-table-column prop="is_base" label="本位币" width="120">
        <template #default="{ row }">{{ row.is_base ? '是' : '否' }}</template>
      </el-table-column>
      <el-table-column prop="rate_to_base" label="对本位币汇率" width="160" />
      <el-table-column label="状态" width="120">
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

    <el-dialog v-model="visible" :title="editing ? '编辑币种' : '新增币种'" width="520px">
      <el-form :model="form" label-width="96px">
        <el-form-item label="名称"><el-input v-model="form.name" /></el-form-item>
        <el-form-item label="代码"><el-input v-model="form.code" /></el-form-item>
        <el-form-item label="本位币"><el-switch v-model="form.is_base" /></el-form-item>
        <el-form-item label="汇率"><el-input v-model.number="form.rate_to_base" /></el-form-item>
        <el-form-item label="启用"><el-switch v-model="form.is_active" /></el-form-item>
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
const form = reactive({ name: '', code: '', is_base: false, rate_to_base: 1, is_active: true })

async function loadData() {
  error.value = ''
  loading.value = true
  const { data, error: e } = await supabase.from('currencies').select('*').order('created_at', { ascending: false })
  loading.value = false
  if (e) error.value = e.message
  else items.value = data || []
}

function openCreate() {
  editing.value = false
  currentId.value = null
  Object.assign(form, { name: '', code: '', is_base: false, rate_to_base: 1, is_active: true })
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
  const payload = { ...form }
  let e
  if (editing.value && currentId.value) {
    ;({ error: e } = await supabase.from('currencies').update(payload).eq('id', currentId.value))
  } else {
    ;({ error: e } = await supabase.from('currencies').insert(payload))
  }
  submitting.value = false
  if (e) error.value = e.message
  else { visible.value = false; await loadData() }
}

async function remove(row: any) {
  const { error: e } = await supabase.from('currencies').delete().eq('id', row.id)
  if (e) error.value = e.message
  else await loadData()
}

onMounted(loadData)
</script>
