<template>
  <el-card shadow="never">
    <template #header>
      <div style="display:flex;justify-content:space-between;align-items:center;">
        <span>物资库</span>
        <el-space>
          <el-button type="primary" @click="openCreate">新增</el-button>
          <el-button @click="loadData" :loading="loading">刷新</el-button>
        </el-space>
      </div>
    </template>

    <el-table :data="items" v-loading="loading">
      <el-table-column prop="code" label="编号" width="160" />
      <el-table-column prop="name" label="名称" />
      <el-table-column prop="spec" label="规格" />
      <el-table-column label="分类" width="200">
        <template #default="{ row }">{{ categoryMap[row.category_id] || '-' }}</template>
      </el-table-column>
      <el-table-column label="单位" width="160">
        <template #default="{ row }">{{ unitMap[row.base_unit_id] || '-' }}</template>
      </el-table-column>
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

    <el-dialog v-model="visible" :title="editing ? '编辑物资' : '新增物资'" width="720px">
      <el-form :model="form" label-width="96px">
        <el-row :gutter="12">
          <el-col :span="12"><el-form-item label="编号">
            <el-input v-model="form.code" placeholder="系统自动生成（不可编辑）" disabled />
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="名称"><el-input v-model="form.name" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="规格"><el-input v-model="form.spec" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="分类">
            <el-select v-model="form.category_id" placeholder="选择分类" filterable style="width:100%">
              <el-option v-for="c in categories" :key="c.id" :label="c.name" :value="c.id" />
            </el-select>
          </el-form-item></el-col>
          <el-col :span="12"><el-form-item label="单位">
            <el-select v-model="form.base_unit_id" placeholder="选择单位" filterable style="width:100%">
              <el-option v-for="u in units" :key="u.id" :label="`${u.name}(${u.code})`" :value="u.id" />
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
const categories = ref<any[]>([])
const units = ref<any[]>([])
const categoryMap: Record<string, string> = {}
const unitMap: Record<string, string> = {}
const loading = ref(false)
const submitting = ref(false)
const visible = ref(false)
const editing = ref(false)
const currentId = ref<string | null>(null)
const error = ref('')
const form = reactive({ code: '', name: '', spec: '', category_id: null as any, base_unit_id: null as any, is_active: true })

async function loadRef() {
  const [{ data: cats }, { data: us }] = await Promise.all([
    supabase.from('material_categories').select('id,name').order('name'),
    supabase.from('units').select('id,name,code').order('name')
  ])
  categories.value = cats || []
  units.value = us || []
  categories.value.forEach((c: any) => (categoryMap[c.id] = c.name))
  units.value.forEach((u: any) => (unitMap[u.id] = `${u.name}(${u.code})`))
}

async function loadData() {
  error.value = ''
  loading.value = true
  await loadRef()
  const { data, error: e } = await supabase
    .from('materials')
    .select('id, code, name, spec, category_id, base_unit_id, is_active')
    .order('created_at', { ascending: false })
  loading.value = false
  if (e) error.value = e.message
  else items.value = data || []
}

function openCreate() {
  editing.value = false
  currentId.value = null
  Object.assign(form, { code: '', name: '', spec: '', category_id: null, base_unit_id: null, is_active: true })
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
    ;({ error: e } = await supabase.from('materials').update(payload).eq('id', currentId.value))
  } else {
    ;({ error: e } = await supabase.from('materials').insert(payload))
  }
  submitting.value = false
  if (e) error.value = e.message
  else { visible.value = false; await loadData() }
}

async function remove(row: any) {
  const { error: e } = await supabase.from('materials').delete().eq('id', row.id)
  if (e) error.value = e.message
  else await loadData()
}

async function logout() {
  location.href = '/login'
}

onMounted(loadData)
</script>

<style>
.mb-3 { margin-bottom: 12px; }
.mt-2 { margin-top: 8px; }
</style>
