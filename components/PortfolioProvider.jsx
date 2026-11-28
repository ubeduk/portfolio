'use client'

import { createContext, useContext, useEffect, useState } from 'react'
import { supabase } from '@/lib/supabase'

const PortfolioContext = createContext({
  profile: null,
  projects: null,
  experiences: null,
  skills: null,
})

function applyThemeToDocument(profile) {
  if (typeof document === 'undefined' || !profile) return
  const root = document.documentElement
  root.dataset.theme = profile.theme_preset || 'apple'
  root.dataset.cardStyle = profile.card_style || 'glass'
  if (profile.accent_color) {
    root.style.setProperty('--theme-accent', profile.accent_color)
  }
}

export function PortfolioProvider({ children }) {
  const [data, setData] = useState({
    profile: null,
    projects: null,
    experiences: null,
    skills: null,
  })

  useEffect(() => {
    let active = true
    fetch('/api/portfolio')
      .then((res) => (res.ok ? res.json() : null))
      .then((json) => {
        if (!active || !json) return
        applyThemeToDocument(json.profile)
        setData({
          profile: json.profile ?? null,
          projects: json.projects ?? null,
          experiences: json.experiences ?? null,
          skills: json.skills ?? null,
        })
      })
      .catch(() => {})

    if (!supabase) {
      return () => {
        active = false
      }
    }

    const channel = supabase
      .channel('portfolio-profile-live')
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: 'profile', filter: 'id=eq.main' },
        (payload) => {
          if (!active || !payload?.new) return
          applyThemeToDocument(payload.new)
          setData((prev) => ({ ...prev, profile: payload.new }))
        }
      )
      .subscribe()

    return () => {
      active = false
      supabase.removeChannel(channel)
    }
  }, [])

  return <PortfolioContext.Provider value={data}>{children}</PortfolioContext.Provider>
}

export function usePortfolio() {
  return useContext(PortfolioContext)
}
