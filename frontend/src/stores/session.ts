import { defineStore } from 'pinia'
import { supabase } from '../supabase'

export const useSessionStore = defineStore('session', {
  state: () => ({
    user: null as any,
    loading: true
  }),
  getters: {
    isAuthenticated: (s) => !!s.user
  },
  actions: {
    async init() {
      const { data } = await supabase.auth.getSession()
      this.user = data.session?.user ?? null
      this.loading = false
      supabase.auth.onAuthStateChange((_event, session) => {
        this.user = session?.user ?? null
      })
    },
    async signInWithPassword(email: string, password: string) {
      const { error } = await supabase.auth.signInWithPassword({ email, password })
      if (error) throw error
    },
    async signInWithIdentifier(identifier: string, password: string) {
      const domain = (import.meta.env.VITE_USERNAME_EMAIL_DOMAIN as string) || 'srbg.local'
      const email = identifier.includes('@') ? identifier : `${identifier}@${domain}`
      const { error } = await supabase.auth.signInWithPassword({ email, password })
      if (error) throw error
    },
    async signOut() {
      await supabase.auth.signOut()
    }
  }
})
