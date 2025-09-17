<template>
  <el-card shadow="never">
    <template #header>{{ title }}</template>
    <el-empty :description="desc" />
  </el-card>
</template>

<script setup lang="ts">
const props = defineProps<{ title: string; desc?: string }>()
const title = props.title || '开发中'
const desc = props.desc || '功能开发中，敬请期待'
</script>
