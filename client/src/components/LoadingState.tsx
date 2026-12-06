import { Loader2 } from 'lucide-react'

export default function LoadingState({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-xl border border-slate-200 bg-white px-6 py-20 text-center shadow-card">
      <Loader2 size={28} className="animate-spin text-brand-blue" strokeWidth={2} />
      <p className="mt-4 text-[15px] font-medium text-navy">{title}</p>
      {subtitle && <p className="mt-1 text-[13px] text-slate-400">{subtitle}</p>}
    </div>
  )
}
