<template>
  <div class="auth-wrapper">
    <el-card class="auth-card" shadow="hover">
      <div class="auth-header">
        <el-icon style="margin-right:8px"><User /></el-icon>
        <div>
          <div class="auth-title">SRBG 物资设备管理系统</div>
          <div class="auth-subtitle">请使用用户名或邮箱登录</div>
        </div>
      </div>

      <el-form ref="formRef" :model="form" :rules="rules" label-position="top" @keyup.enter.native="onSubmit">
        <el-form-item label="用户名或邮箱" prop="identifier">
          <el-input v-model="form.identifier" placeholder="例如：jerry 或 jerry@srbg.local" clearable>
            <template #prefix><el-icon><Avatar /></el-icon></template>
          </el-input>
          <div v-if="domain && !form.identifier.includes('@')" class="hint">将登录为：{{ form.identifier ? form.identifier + '@' + domain : '用户名@' + domain }}</div>
        </el-form-item>

        <el-form-item label="密码" prop="password">
          <el-input :type="showPwd ? 'text' : 'password'" v-model="form.password" placeholder="请输入密码" clearable>
            <template #prefix><el-icon><Lock /></el-icon></template>
            <template #suffix>
              <el-icon style="cursor:pointer" @click="showPwd = !showPwd">{{ showPwd ? View : Hide }}</el-icon>
            </template>
          </el-input>
        </el-form-item>

        <div class="auth-actions">
          <el-checkbox v-model="remember">记住我</el-checkbox>
          <span></span>
        </div>

        <el-button type="primary" size="large" :loading="submitting" style="width:100%" @click="onSubmit">登录</el-button>

        <el-alert v-if="error" :title="error" type="error" show-icon style="margin-top:12px" />
      </el-form>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useSessionStore } from '../stores/session'
import { User, Avatar, Lock, View, Hide } from '@element-plus/icons-vue'

const router = useRouter()
const session = useSessionStore()

const domain = (import.meta.env.VITE_USERNAME_EMAIL_DOMAIN as string) || 'srbg.local'
const formRef = ref()
const form = reactive({ identifier: '', password: '' })
const rules = {
  identifier: [{ required: true, message: '请输入用户名或邮箱', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}

const error = ref('')
const submitting = ref(false)
const showPwd = ref(false)
const remember = ref(true)

onMounted(() => {
  const saved = localStorage.getItem('srbg:last_identifier')
  if (saved) form.identifier = saved
})

async function onSubmit() {
  error.value = ''
  await formRef.value?.validate(async (valid: boolean) => {
    if (!valid) return
    submitting.value = true
    try {
      await session.signInWithIdentifier(form.identifier, form.password)
      if (remember.value) localStorage.setItem('srbg:last_identifier', form.identifier)
      else localStorage.removeItem('srbg:last_identifier')
      router.replace('/dashboard')
    } catch (e: any) {
      error.value = e?.message ?? '登录失败'
    } finally {
      submitting.value = false
    }
  })
}
</script>

<style>
.auth-wrapper{ min-height:100vh; display:flex; align-items:center; justify-content:center; background: radial-gradient(1200px 600px at 30% -20%, #ecf5ff 0%, transparent 60%), linear-gradient(180deg, #f8fafc 0%, #f2f3f5 100%); }
.auth-card{ width: 420px; }
.auth-header{ display:flex; align-items:center; margin-bottom:12px; }
.auth-title{ font-size:16px; font-weight:600; }
.auth-subtitle{ font-size:12px; color:#909399; }
.auth-actions{ display:flex; align-items:center; justify-content:space-between; margin:6px 0 16px; }
.hint{ font-size:12px; color:#909399; margin-top:4px; }
</style>
