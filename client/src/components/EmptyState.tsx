import { LucideIcon } from 'lucide-react'

interface EmptyStateProps {
  icon: LucideIcon
  title: string
  description: string
  actionLabel?: string
  onAction?: () => void
}

export default function EmptyState({ icon: Icon, title, description, actionLabel, onAction }: EmptyStateProps) {
  return (
    <div className="flex flex-col items-center justify-center rounded-xl border border-slate-200 bg-white px-6 py-20 text-center shadow-card">
      <div className="flex h-12 w-12 items-center justify-center rounded-full bg-navy/5">
        <Icon size={20} className="text-navy" strokeWidth={1.75} />
      </div>
      <p className="mt-4 text-[15px] font-medium text-navy">{title}</p>
      <p className="mt-1 max-w-sm text-[13px] text-slate-400">{description}</p>
      {actionLabel && onAction && (
        <button
          onClick={onAction}
          className="focus-ring mt-5 rounded-lg bg-brand-blue px-4 py-2 text-[13px] font-bold text-[#1F241B] transition hover:bg-[#F27F2A]"
        >
          {actionLabel}
        </button>
      )}
    </div>
  )
}
