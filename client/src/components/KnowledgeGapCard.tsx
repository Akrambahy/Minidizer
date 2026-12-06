import { useTranslation } from 'react-i18next'
import { CheckCircle2, AlertTriangle, XCircle } from 'lucide-react'
import { KnowledgeGap } from '../types'

const statusConfig = {
  strong: { icon: CheckCircle2, color: 'text-success', bg: 'bg-success/10' },
  partial: { icon: AlertTriangle, color: 'text-warning', bg: 'bg-warning/10' },
  weak: { icon: XCircle, color: 'text-danger', bg: 'bg-danger/10' },
}

const severityConfig = {
  low: 'bg-success/10 text-success',
  medium: 'bg-warning/10 text-warning',
  high: 'bg-danger/10 text-danger',
}

export default function KnowledgeGapCard({ gap }: { gap: KnowledgeGap }) {
  const { t } = useTranslation()
  const status = statusConfig[gap.status]
  const Icon = status.icon

  return (
    <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-card">
      <div className="flex items-start justify-between gap-3">
        <div className="flex items-center gap-2.5">
          <div className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-lg ${status.bg}`}>
            <Icon size={16} className={status.color} strokeWidth={2} />
          </div>
          <div>
            <p className="text-[14px] font-semibold text-navy">{gap.topic}</p>
            <p className="text-[12px] text-slate-400">{t(`analysis.status.${gap.status}`)}</p>
          </div>
        </div>
        <span className={`shrink-0 rounded-full px-2.5 py-1 text-[11px] font-medium ${severityConfig[gap.severity]}`}>
          {t('analysis.severitySuffix', { level: t(`analysis.severity.${gap.severity}`) })}
        </span>
      </div>

      <p className="mt-3 text-[13px] leading-relaxed text-slate-600">{gap.problem}</p>

      <div className="mt-3 rounded-lg bg-canvas px-3 py-2">
        <p className="text-[11px] font-medium uppercase tracking-wide text-slate-400">{t('analysis.evidence')}</p>
        <p className="mt-0.5 text-[13px] text-slate-600">{gap.evidence}</p>
      </div>

      <div className="mt-3 border-t border-slate-100 pt-3">
        <p className="text-[13px] text-slate-600">
          <span className="font-medium text-navy">{t('analysis.suggested')}</span>
          {gap.suggestion}
        </p>
      </div>
    </div>
  )
}
