import { NextResponse } from 'next/server'
import { getServerSupabase } from '@/lib/supabase'

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

export async function POST(request: Request) {
  let body: Record<string, unknown>
  try {
    body = await request.json()
  } catch {
    return NextResponse.json({ error: 'Invalid JSON payload.' }, { status: 400 })
  }

  const name = typeof body.name === 'string' ? body.name.trim() : ''
  const email = typeof body.email === 'string' ? body.email.trim() : ''
  const phone = typeof body.phone === 'string' ? body.phone.trim() : ''
  const message = typeof body.message === 'string' ? body.message.trim() : ''

  if (!name || name.length < 2) {
    return NextResponse.json({ error: 'Please enter your name.' }, { status: 400 })
  }
  if (!email || !EMAIL_REGEX.test(email)) {
    return NextResponse.json({ error: 'Please enter a valid email address.' }, { status: 400 })
  }
  if (!phone || phone.length < 6) {
    return NextResponse.json({ error: 'Please enter a valid phone number.' }, { status: 400 })
  }
  if (!message || message.length < 5) {
    return NextResponse.json({ error: 'Please tell me a bit about your project.' }, { status: 400 })
  }

  const supabase = getServerSupabase()
  if (!supabase) {
    return NextResponse.json(
      {
        error:
          'Supabase is not configured yet. Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to .env.local.',
      },
      { status: 503 }
    )
  }

  const { error } = await supabase.from('contacts').insert([
    {
      name,
      email,
      phone,
      message,
    },
  ])

  if (error) {
    console.error('Supabase contacts insert error:', error.message)
    return NextResponse.json(
      { error: 'Unable to save your message right now. Please try again later.' },
      { status: 500 }
    )
  }

  return NextResponse.json({ ok: true, message: 'Message sent successfully.' }, { status: 201 })
}
