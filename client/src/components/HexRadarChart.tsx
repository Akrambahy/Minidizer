import { Radar, RadarChart, PolarGrid, PolarAngleAxis, PolarRadiusAxis, ResponsiveContainer, Tooltip } from 'recharts'
import { useTranslation } from 'react-i18next'
import { RadarDimension } from '../types'

interface HexRadarChartProps {
  data: RadarDimension[]
}

export default function HexRadarChart({ data }: HexRadarChartProps) {
  const { t } = useTranslation()
  const chartData = (data ?? []).slice(0, 6)
  return (
    <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-card">
      <div className="mb-1 flex items-center justify-between">
        <h3 className="text-[15px] font-semibold text-navy">{t('analysis.radarTitle')}</h3>
        <span className="text-xs text-slate-400">{t('analysis.radarSubtitle')}</span>
      </div>
      <p className="mb-4 text-[13px] text-slate-400">{t('analysis.radarDescription')}</p>
      <div className="h-[360px] w-full">
        {chartData.length >= 3 ? <ResponsiveContainer width="100%" height="100%">
          <RadarChart data={chartData} outerRadius="72%">
            <PolarGrid stroke="#D4C7B0" />
            <PolarAngleAxis
              dataKey="dimension"
              tick={{ fill: '#4B5A3C', fontSize: 12, fontWeight: 500 }}
            />
            <PolarRadiusAxis angle={90} domain={[0, 100]} tick={{ fill: '#8A8D7C', fontSize: 10 }} axisLine={false} />
            <Radar
              name={t('analysis.studentProfile')}
              dataKey="score"
              stroke="#4B5A3C"
              fill="#FF8F3A"
              fillOpacity={0.2}
              strokeWidth={2}
              dot={{ r: 3, fill: '#4B5A3C', strokeWidth: 0 }}
            />
            <Tooltip
              contentStyle={{
                borderRadius: 8,
                border: '1px solid #D4C7B0',
                fontSize: 12,
                boxShadow: '0 4px 12px rgba(31,36,27,0.08)',
              }}
              formatter={(value: number) => [`${value}/100`, t('analysis.score')]}
            />
          </RadarChart>
        </ResponsiveContainer> : <div className="flex h-full items-center justify-center text-sm text-slate-400">—</div>}
      </div>
    </div>
  )
}
