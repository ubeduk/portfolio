'use client'

import { usePortfolio } from './PortfolioProvider'

export default function Footer() {
  const { profile } = usePortfolio()
  const name = profile?.name || 'Ubed Kazi'
  const location = profile?.location || 'Bhavnagar, India'
  const email = profile?.email || 'Ubedkazii5151@gmail.com'
  const phone = profile?.phone || '+91 70410 38720'

  return (
    <footer className="relative z-10 border-t border-white/10 bg-black/40">
      <div className="mx-auto flex max-w-6xl flex-col items-start justify-between gap-6 px-4 py-8 sm:px-6 sm:py-10 md:flex-row md:items-center">
        <div>
          <div className="text-sm font-medium text-white">{name}</div>
          <div className="mt-1 text-[12px] text-white/40">
            Flutter Developer · {location}
          </div>
        </div>
        <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-[12px] text-white/40">
          <a href={`mailto:${email}`} className="transition hover:text-white">
            {email}
          </a>
          <a href={`tel:${phone.replace(/\s+/g, '')}`} className="transition hover:text-white">
            {phone}
          </a>
          <span>© {new Date().getFullYear()} All rights reserved</span>
        </div>
      </div>
    </footer>
  )
}
