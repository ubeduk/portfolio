'use client'

import dynamic from 'next/dynamic'
import { usePortfolio } from './PortfolioProvider'

const ThreeBackground = dynamic(() => import('./ThreeBackground'), {
  ssr: false,
  loading: () => null,
})

export default function DynamicBackground() {
  const { profile } = usePortfolio()
  const theme = profile?.theme_preset || 'apple'
  const preset = profile?.background_preset || 'auto'

  const effective =
    preset !== 'auto'
      ? preset
      : theme === 'gemini'
        ? 'gemini_aurora'
        : theme === 'minimal_light'
          ? 'light_clean'
          : theme === 'cyber'
            ? 'grid'
            : theme === 'royal'
              ? 'royal_glow'
              : 'particles'

  if (effective === 'gemini_aurora' || effective === 'aurora') {
    return (
      <div className="pointer-events-none fixed inset-0 z-0 overflow-hidden">
        <div className="absolute -top-40 left-1/4 h-[560px] w-[560px] rounded-full bg-blue-500/20 blur-[150px]" />
        <div className="absolute top-1/3 right-1/5 h-[480px] w-[480px] rounded-full bg-violet-500/20 blur-[150px]" />
        <div className="absolute bottom-0 left-1/3 h-[420px] w-[420px] rounded-full bg-pink-500/15 blur-[150px]" />
      </div>
    )
  }

  if (effective === 'light_clean') {
    return (
      <div className="pointer-events-none fixed inset-0 z-0 bg-[radial-gradient(ellipse_80%_50%_at_50%_0%,rgba(59,130,246,0.08),transparent_60%)]" />
    )
  }

  if (effective === 'royal_glow') {
    return (
      <div className="pointer-events-none fixed inset-0 z-0 overflow-hidden">
        <div className="absolute -top-36 left-1/3 h-[520px] w-[520px] rounded-full bg-amber-500/15 blur-[150px]" />
        <div className="absolute bottom-0 right-1/4 h-[440px] w-[440px] rounded-full bg-yellow-600/10 blur-[150px]" />
      </div>
    )
  }

  if (effective === 'grid') {
    return (
      <div
        className="pointer-events-none fixed inset-0 z-0"
        style={{
          backgroundImage:
            'radial-gradient(rgba(16,185,129,0.22) 1px, transparent 1px), linear-gradient(to right, rgba(16,185,129,0.05) 1px, transparent 1px), linear-gradient(to bottom, rgba(16,185,129,0.05) 1px, transparent 1px)',
          backgroundSize: '32px 32px, 64px 64px, 64px 64px',
        }}
      />
    )
  }

  if (effective === 'nebula') {
    return (
      <>
        <div className="pointer-events-none fixed inset-0 z-0 overflow-hidden">
          <div className="absolute -top-32 right-1/4 h-[520px] w-[520px] rounded-full bg-violet-600/20 blur-[150px]" />
          <div className="absolute bottom-0 left-1/5 h-[440px] w-[440px] rounded-full bg-fuchsia-500/10 blur-[150px]" />
        </div>
        <ThreeBackground />
      </>
    )
  }

  if (effective === 'minimal') {
    return (
      <div className="pointer-events-none fixed inset-0 z-0 bg-[radial-gradient(ellipse_75%_45%_at_50%_0%,rgba(255,255,255,0.07),transparent_70%)]" />
    )
  }

  return <ThreeBackground />
}
