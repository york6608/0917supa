import { createApp } from 'vue'
import { createPinia } from 'pinia'
import App from './App.vue'
import router from './router'
import { useSessionStore } from './stores/session'
import 'element-plus/dist/index.css'

const app = createApp(App)
app.use(createPinia())

// 初始化会话
const session = useSessionStore()
session.init()

app.use(router)
app.mount('#app')
