'use client'

import { motion } from 'framer-motion'
import { Section, SectionHeading } from './Section'
import { usePortfolio } from './PortfolioProvider'

export default function About() {
  const { profile } = usePortfolio()

  const name = profile?.name || 'Ubed Kazi'
  const years = profile?.years_experience || '2+'
  const bio =
    profile?.bio ||
    "I specialize in creating scalable, user-friendly apps with clean UI, smooth performance, and strong backend integrations. I've shipped multiple production-level applications across logistics, community services, education systems, SaaS tools, and utility platforms."
  const focus =
    profile?.about_focus ||
    'My focus is on performance optimization, state management, and solving real-world problems through mobile technology — one pixel and one API call at a time.'

  const stats = [
    { label: 'Years of Experience', value: years },
    { label: 'Production Apps', value: profile?.production_apps || '6' },
    { label: 'Live on Play Store', value: profile?.live_apps || '2' },
    { label: 'Domains', value: profile?.domains_count || '5+' },
  ]

  return (
    <Section id="about">
      <SectionHeading eyebrow="About" title="Crafting apps with intent." />
      <div className="grid gap-10 md:grid-cols-5">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, margin: '-80px' }}
          transition={{ duration: 0.7 }}
          className="md:col-span-3 space-y-6 text-[16px] leading-[1.75] text-white/70 sm:text-[17px]"
        >
          <p>
            I&apos;m <span className="text-white">{name}</span>, a Flutter Developer with{' '}
            {years} years of experience building high-performance mobile applications.
          </p>
          <p>{bio}</p>
          <p>{focus}</p>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, margin: '-80px' }}
          transition={{ duration: 0.7, delay: 0.15 }}
          className="md:col-span-2"
        >
          <div className="grid grid-cols-2 gap-3">
            {stats.map((s) => (
              <div
                key={s.label}
                className="group relative overflow-hidden rounded-2xl border border-white/10 bg-white/[0.03] p-4 transition hover:bg-white/[0.06] sm:p-5"
              >
                <div className="text-2xl font-semibold tracking-tight text-white sm:text-3xl">{s.value}</div>
                <div className="mt-1 text-[10px] uppercase tracking-[0.14em] text-white/40 sm:text-[11px] sm:tracking-[0.15em]">
                  {s.label}
                </div>
                <div className="pointer-events-none absolute -right-10 -top-10 h-24 w-24 rounded-full bg-white/5 blur-2xl transition group-hover:bg-white/10" />
              </div>
            ))}
          </div>
        </motion.div>
      </div>
    </Section>
  )
}
