'use client'

import { useState, useEffect } from 'react'
import { Mail, Phone, MapPin, Send, Link as LinkIcon, X } from 'lucide-react'
import { Section, SectionHeading } from './Section'

export default function Contact() {
  const [state, setState] = useState({
    name: '',
    email: '',
    phone: '',
    message: '',
  })

  const [sending, setSending] = useState(false)
  const [success, setSuccess] = useState(false)
  const [errorMsg, setErrorMsg] = useState('')
  const [showPopup, setShowPopup] = useState(false)

  useEffect(() => {
    if (!showPopup) return
    const onKeyDown = (e) => {
      if (e.key === 'Escape') setShowPopup(false)
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [showPopup])

  const submit = async (e) => {
    e.preventDefault()
    setErrorMsg('')
    setSuccess(false)

    if (!state.name.trim() || !state.email.trim() || !state.phone.trim() || !state.message.trim()) {
      setErrorMsg('Please fill in all fields before sending.')
      return
    }

    setSending(true)

    try {
      const res = await fetch('/api/contact', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(state),
      })

      const data = await res.json().catch(() => ({}))

      if (!res.ok) {
        setErrorMsg(data.error || 'Failed to send message. Please try again.')
        setSending(false)
        return
      }

      setSending(false)
      setSuccess(true)
      setShowPopup(true)
      setState({
        name: '',
        email: '',
        phone: '',
        message: '',
      })

      setTimeout(() => setShowPopup(false), 4000)
    } catch {
      setErrorMsg('Network error. Please check your connection and try again.')
      setSending(false)
    }
  }

  return (
    <Section id="contact">
      <SectionHeading
        eyebrow="Contact"
        title="Let’s build something real."
        description="Got an idea for an app, website, or SaaS product? Let’s turn it into reality."
      />

      <div className="grid gap-6 md:grid-cols-5 md:gap-8">
        {/* LEFT SIDE */}
        <div className="space-y-4 md:col-span-2 md:space-y-5">
          <a href="mailto:Ubedkazii5151@gmail.com" className="block">
            <ContactCard icon={<Mail className="h-4 w-4 text-white/80" />} title="Email" value="Ubedkazii5151@gmail.com" />
          </a>

          <a href="tel:+917041038720" className="block">
            <ContactCard icon={<Phone className="h-4 w-4 text-white/80" />} title="Phone" value="+91 70410 38720" />
          </a>

          <a
            href="https://www.linkedin.com/in/kazi-ubed-5151uk"
            target="_blank"
            rel="noopener noreferrer"
            className="block"
          >
            <ContactCard icon={<LinkIcon className="h-4 w-4 text-white/80" />} title="LinkedIn" value="Linkedin/Ubedkazi" />
          </a>

          <ContactCard icon={<MapPin className="h-4 w-4 text-white/80" />} title="Location" value="Bhavnagar, India" />
        </div>

        {/* FORM */}
        <form
          onSubmit={submit}
          className="space-y-4 rounded-3xl border border-white/10 bg-white/[0.02] p-5 sm:p-6 md:col-span-3 md:p-8"
        >
          <div className="grid gap-4 sm:grid-cols-2">
            <FloatInput
              label="Your Name"
              value={state.name}
              onChange={(v) => setState((prev) => ({ ...prev, name: v }))}
            />
            <FloatInput
              label="Email"
              type="email"
              value={state.email}
              onChange={(v) => setState((prev) => ({ ...prev, email: v }))}
            />
          </div>

          <FloatInput
            label="Phone"
            type="tel"
            value={state.phone}
            onChange={(v) => setState((prev) => ({ ...prev, phone: v }))}
          />

          <FloatTextarea
            label="Tell me about your project (App / Website / SaaS)"
            value={state.message}
            onChange={(v) => setState((prev) => ({ ...prev, message: v }))}
          />

          <button
            type="submit"
            disabled={sending}
            className="flex w-full items-center justify-center gap-2 rounded-full bg-white px-6 py-3 text-sm font-medium text-black transition hover:bg-white/90 active:scale-[0.99] disabled:cursor-not-allowed disabled:opacity-60"
          >
            {sending ? 'Sending...' : 'Start Your Project →'}
            <Send size={14} />
          </button>

          <p className="text-center text-xs leading-relaxed text-white/50">
            Available for <strong className="text-white/75">Freelance</strong>,{' '}
            <strong className="text-white/75">Onsite</strong>, and{' '}
            <strong className="text-white/75">Remote</strong> work. I usually respond within a few hours.
          </p>

          {errorMsg && (
            <p role="alert" className="text-center text-xs text-red-400">
              {errorMsg}
            </p>
          )}

          {success && (
            <p role="status" className="text-center text-xs text-emerald-400">
              Message sent successfully
            </p>
          )}
        </form>
      </div>

      {/* POPUP */}
      {showPopup && (
        <div
          onClick={() => setShowPopup(false)}
          className="fixed inset-0 z-[9999] flex items-center justify-center bg-black/70 p-4 backdrop-blur-sm"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="relative w-full max-w-sm rounded-2xl border border-white/10 bg-[#0e0e11] p-6 text-center shadow-2xl sm:p-8"
          >
            <button
              type="button"
              onClick={() => setShowPopup(false)}
              aria-label="Close confirmation dialog"
              className="absolute right-4 top-4 rounded-full p-1 text-white/40 transition hover:bg-white/10 hover:text-white"
            >
              <X className="h-4 w-4" />
            </button>
            <h3 className="mb-2 text-lg font-semibold text-white">Message Sent</h3>
            <p className="text-sm leading-relaxed text-white/65">
              Ubed Kazi will contact you shortly to discuss your project.
            </p>
            <button
              type="button"
              onClick={() => setShowPopup(false)}
              className="mt-5 rounded-full bg-white px-6 py-2 text-xs font-medium text-black transition hover:bg-white/90"
            >
              OK
            </button>
          </div>
        </div>
      )}
    </Section>
  )
}

function ContactCard({ icon, title, value }) {
  return (
    <div className="flex items-center gap-4 rounded-2xl border border-white/10 bg-white/[0.03] p-4 transition hover:border-white/20 hover:bg-white/[0.05] sm:p-5">
      <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-white/15 bg-white/5">
        {icon}
      </div>
      <div className="min-w-0">
        <div className="text-xs text-white/40">{title}</div>
        <div className="truncate text-sm text-white/90">{value}</div>
      </div>
    </div>
  )
}

function FloatInput({ label, value, onChange, type = 'text' }) {
  return (
    <input
      required
      type={type}
      value={value}
      onChange={(e) => onChange(e.target.value)}
      placeholder={label}
      className="w-full rounded-xl border border-white/10 bg-white/[0.03] px-4 py-3 text-sm text-white placeholder:text-white/35 transition focus:border-white/30 focus:outline-none"
    />
  )
}

function FloatTextarea({ label, value, onChange }) {
  return (
    <textarea
      required
      rows={5}
      value={value}
      onChange={(e) => onChange(e.target.value)}
      placeholder={label}
      className="w-full rounded-xl border border-white/10 bg-white/[0.03] px-4 py-3 text-sm text-white placeholder:text-white/35 transition focus:border-white/30 focus:outline-none"
    />
  )
}
