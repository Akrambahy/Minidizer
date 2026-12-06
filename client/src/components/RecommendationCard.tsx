import { Recommendation } from '../types'

export default function RecommendationCard({ rec }: { rec: Recommendation }) {
  return (
    <div className="flex gap-4 rounded-xl border border-slate-200 bg-white p-5 shadow-card">
      <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-navy text-[13px] font-semibold text-white">
        {rec.priority}
      </div>
      <div>
        <p className="text-[14px] font-semibold text-navy">{rec.title}</p>
        <p className="mt-1 text-[13px] leading-relaxed text-slate-600">{rec.description}</p>
        <span className="mt-2 inline-block rounded-full bg-brand-blue/10 px-2.5 py-0.5 text-[11px] font-medium text-[#A66B1E]">
          {rec.relatedTopic}
        </span>
      </div>
    </div>
  )
}
