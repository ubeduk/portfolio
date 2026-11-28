import { NextResponse } from 'next/server'
import { getServerSupabase } from '@/lib/supabase'

export const dynamic = 'force-dynamic'

export async function GET() {
  const supabase = getServerSupabase()
  if (!supabase) {
    return NextResponse.json({
      configured: false,
      profile: null,
      projects: null,
      experiences: null,
      skills: null,
    })
  }

  const [profileRes, projectsRes, experiencesRes, skillsRes] = await Promise.all([
    supabase.from('profile').select('*').eq('id', 'main').maybeSingle(),
    supabase.from('projects').select('*').order('sort_order', { ascending: true }),
    supabase.from('experiences').select('*').order('sort_order', { ascending: true }),
    supabase.from('skills').select('*').order('sort_order', { ascending: true }),
  ])

  return NextResponse.json({
    configured: true,
    profile: profileRes.data ?? null,
    projects: projectsRes.data?.length ? projectsRes.data : null,
    experiences: experiencesRes.data?.length ? experiencesRes.data : null,
    skills: skillsRes.data?.length ? skillsRes.data : null,
  })
}
