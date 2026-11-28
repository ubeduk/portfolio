import { NextResponse } from 'next/server'
import { getServerSupabase } from '@/lib/supabase'

interface PortfolioContext {
  profile: {
    name?: string
    title?: string
    tagline?: string
    bio?: string
    location?: string
    email?: string
    phone?: string
    available_for_work?: boolean
    years_experience?: string
  } | null
  projects: Array<{
    title?: string
    category?: string
    short_description?: string
    stack?: string[]
    live?: boolean
  }>
  experiences: Array<{
    company?: string
    role?: string
    period?: string
    is_current?: boolean
  }>
  skills: Array<{
    name?: string
    level?: number
    category?: string
  }>
}

async function loadPortfolioContext(): Promise<PortfolioContext> {
  const supabase = getServerSupabase()
  if (!supabase) {
    return { profile: null, projects: [], experiences: [], skills: [] }
  }

  const [profileRes, projectsRes, expRes, skillsRes] = await Promise.all([
    supabase.from('profile').select('*').eq('id', 'main').maybeSingle(),
    supabase.from('projects').select('title,category,short_description,stack,live').order('sort_order'),
    supabase.from('experiences').select('company,role,period,is_current').order('sort_order'),
    supabase.from('skills').select('name,level,category').order('sort_order'),
  ])

  return {
    profile: profileRes.data ?? null,
    projects: projectsRes.data ?? [],
    experiences: expRes.data ?? [],
    skills: skillsRes.data ?? [],
  }
}

function buildSystemPrompt(ctx: PortfolioContext): string {
  const name = ctx.profile?.name || 'Ubed Kazi'
  const title = ctx.profile?.title || 'Software Developer · Flutter Specialist'
  const location = ctx.profile?.location || 'Bhavnagar, India'
  const email = ctx.profile?.email || 'Ubedkazii5151@gmail.com'
  const phone = ctx.profile?.phone || '+91 70410 38720'
  const available = ctx.profile?.available_for_work ?? true

  const projectLines =
    ctx.projects.length > 0
      ? ctx.projects
          .map((p) => `- ${p.title} (${p.category}): ${p.short_description} [Stack: ${(p.stack || []).join(', ')}]`)
          .join('\n')
      : '- Open Fashion App, Drone Logistics App, JUB Service App (Live on Play Store), Madrasa Management App (Live), Mosque Aqsa App, Simplifyte SaaS App, Waqt-e-Namaz (Supabase), Gym Management System, Doctor Patient App'

  const expLines =
    ctx.experiences.length > 0
      ? ctx.experiences.map((e) => `- ${e.company} — ${e.role} (${e.period})`).join('\n')
      : '- Ziaat Technolabs (Flutter Developer, Oct 2024 — Present)\n- Usha Neuros (Flutter Developer · Drone Systems)\n- Rudra IT Hub (Mobile Development Intern)'

  const skillLines =
    ctx.skills.length > 0
      ? ctx.skills.map((s) => `${s.name}${s.category === 'core' ? ` (${s.level}%)` : ''}`).join(', ')
      : 'Flutter & Dart, State Management (GetX, Riverpod, Provider), REST API, Firebase, Supabase, Next.js & React'

  return [
    `You are the AI assistant for ${name}'s developer portfolio.`,
    `Role: ${title}. Location: ${location}.`,
    `Availability: ${available ? 'Available for Freelance, Remote, and Onsite opportunities' : 'Currently booked'}.`,
    `Contact: ${email} | ${phone}.`,
    `Skills: ${skillLines}.`,
    `Experience:\n${expLines}`,
    `Projects:\n${projectLines}`,
    `Answer visitor questions concisely, accurately, and professionally based only on the portfolio facts above.`,
  ].join('\n\n')
}

function buildFallbackAnswer(question: string, ctx: PortfolioContext): string {
  const q = question.toLowerCase()
  const name = ctx.profile?.name || 'Ubed Kazi'
  const email = ctx.profile?.email || 'Ubedkazii5151@gmail.com'
  const phone = ctx.profile?.phone || '+91 70410 38720'
  const available = ctx.profile?.available_for_work ?? true

  if (q.includes('contact') || q.includes('hire') || q.includes('email') || q.includes('phone') || q.includes('available')) {
    return `${name} is ${available ? 'currently available for Freelance, Remote, and Onsite work' : 'currently booked'}. You can reach out via the Contact form below, by email at ${email}, or by phone at ${phone}.`
  }

  if (q.includes('project') || q.includes('app') || q.includes('work') || q.includes('built')) {
    if (ctx.projects.length > 0) {
      const list = ctx.projects.slice(0, 5).map((p) => `${p.title} (${p.category})`).join(', ')
      return `${name} has shipped ${ctx.projects.length} featured applications including ${list}. Expand any card in the Selected Work section for full architecture and highlights.`
    }
    return `${name} has shipped 9 featured applications across e-commerce, real-time drone logistics, community services (live on Google Play), education, SaaS, healthcare, and Supabase-powered utilities like Waqt-e-Namaz.`
  }

  if (q.includes('skill') || q.includes('stack') || q.includes('tech') || q.includes('flutter') || q.includes('supabase')) {
    const skillsList =
      ctx.skills.length > 0
        ? ctx.skills.map((s) => s.name).join(', ')
        : 'Flutter & Dart, GetX / Riverpod / Provider, REST APIs, Firebase, Supabase, and Next.js & React'
    return `${name}'s core stack includes ${skillsList}.`
  }

  if (q.includes('experience') || q.includes('job') || q.includes('company') || q.includes('career')) {
    if (ctx.experiences.length > 0) {
      const list = ctx.experiences.map((e) => `${e.role} at ${e.company} (${e.period})`).join('; ')
      return `${name}'s experience includes: ${list}.`
    }
    return `${name} has 2+ years of experience, currently working as a Flutter Developer at Ziaat Technolabs, with previous work on real-time drone systems at Usha Neuros and an internship at Rudra IT Hub.`
  }

  return `${name} is a Software Developer & Flutter Specialist based in ${ctx.profile?.location || 'Bhavnagar, India'} with ${ctx.profile?.years_experience || '2+'} years of experience building scalable mobile and web applications. Ask about projects, tech stack, experience, or availability!`
}

async function generateAIAnswer(question: string, systemPrompt: string, ctx: PortfolioContext): Promise<{ answer: string; provider: string }> {
  const geminiKey = process.env.GEMINI_API_KEY
  if (geminiKey) {
    try {
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(geminiKey)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: systemPrompt }] },
            contents: [{ role: 'user', parts: [{ text: question }] }],
          }),
        }
      )
      if (res.ok) {
        const data = await res.json()
        const text = data?.candidates?.[0]?.content?.parts?.[0]?.text?.trim()
        if (text) return { answer: text, provider: 'gemini' }
      }
    } catch {
      // Fall through to next provider
    }
  }

  const openaiKey = process.env.OPENAI_API_KEY
  if (openaiKey) {
    try {
      const res = await fetch('https://api.openai.com/v1/chat/completions', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${openaiKey}`,
        },
        body: JSON.stringify({
          model: 'gpt-4o-mini',
          messages: [
            { role: 'system', content: systemPrompt },
            { role: 'user', content: question },
          ],
          max_tokens: 300,
        }),
      })
      if (res.ok) {
        const data = await res.json()
        const text = data?.choices?.[0]?.message?.content?.trim()
        if (text) return { answer: text, provider: 'openai' }
      }
    } catch {
      // Fall through to built-in responder
    }
  }

  return {
    answer: buildFallbackAnswer(question, ctx),
    provider: 'portfolio-context',
  }
}

export async function POST(request: Request) {
  let body: Record<string, unknown>
  try {
    body = await request.json()
  } catch {
    return NextResponse.json({ error: 'Invalid JSON payload.' }, { status: 400 })
  }

  const question = typeof body.question === 'string' ? body.question.trim() : ''
  if (!question || question.length < 2) {
    return NextResponse.json({ error: 'Please enter a question.' }, { status: 400 })
  }

  const ctx = await loadPortfolioContext()
  const systemPrompt = buildSystemPrompt(ctx)
  const { answer, provider } = await generateAIAnswer(question, systemPrompt, ctx)

  const supabase = getServerSupabase()
  if (supabase) {
    const { error } = await supabase.from('ai_queries').insert([
      {
        question,
        answer,
        source: provider,
      },
    ])
    if (error) {
      console.error('Supabase ai_queries insert error:', error.message)
    }
  }

  return NextResponse.json({ answer, provider })
}
