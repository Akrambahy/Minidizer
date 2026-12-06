import { LucideIcon } from 'lucide-react'

interface StatCardProps {
  label: string
  value: number
  suffix?: string
  icon: LucideIcon
  tone?: 'navy' | 'success' | 'warning' | 'danger'
}

const toneMap = {
  navy: { bg: 'bg-navy/5', text: 'text-navy', bar: 'bg-navy' },
  success: { bg: 'bg-success/10', text: 'text-success', bar: 'bg-success' },
  warning: { bg: 'bg-warning/10', text: 'text-warning', bar: 'bg-warning' },
  danger: { bg: 'bg-danger/10', text: 'text-danger', bar: 'bg-danger' },
}

function toneForScore(score: number): keyof typeof toneMap {
  if (score >= 75) return 'success'
  if (score >= 50) return 'warning'
  return 'danger'
}

export default function StatCard({ label, value, suffix = '%', icon: Icon, tone }: StatCardProps) {
  const resolvedTone = tone ?? toneForScore(value)
  const palette = toneMap[resolvedTone]

  return (
    <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-card">
      <div className="flex items-start justify-between">
        <p className="text-[13px] font-medium text-slate-500">{label}</p>
        <div className={`flex h-8 w-8 items-center justify-center rounded-lg ${palette.bg}`}>
          <Icon size={16} className={palette.text} strokeWidth={2} />
        </div>
      </div>
      <p className="mt-3 text-[28px] font-bold leading-none text-navy">
        {value}
        <span className="text-base font-semibold text-slate-400">{suffix}</span>
      </p>
      <div className="mt-3 h-1.5 w-full overflow-hidden rounded-full bg-slate-100">
        <div className={`h-full rounded-full ${palette.bar}`} style={{ width: `${value}%` }} />
      </div>
    </div>
  )
}
