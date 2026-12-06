import { useMemo } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import {
  Target, CheckSquare, Lightbulb, MessageSquareText, History,
  BarChart3, Upload, Sparkles, CheckCircle2, BookOpen
} from 'lucide-react'
import { useAppState } from '../context/AppContext'
import StatCard from '../components/StatCard'
import HexRadarChart from '../components/HexRadarChart'
import KnowledgeGapCard from '../components/KnowledgeGapCard'
import RecommendationCard from '../components/RecommendationCard'
import QuestionReviewCard from '../components/QuestionReviewCard'
import EmptyState from '../components/EmptyState'

export default function AnalysisPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const { t } = useTranslation()
  const { assessment, answers, analysis, reset } = useAppState()

  const answerMap = useMemo(() => new Map(answers.map((answer) => [answer.questionId, answer])), [answers])

  if (!assessment || !analysis || assessment.id !== id) {
    return (
      <div className="mx-auto max-w-2xl px-6 py-12">
        <EmptyState
          icon={BarChart3}
          title={t('analysis.noAnalysisTitle')}
          description={t('analysis.noAnalysisDesc')}
          actionLabel={t('assessment.goToUpload')}
          onAction={() => navigate('/upload')}
        />
      </div>
    )
  }

  const total = assessment.questions.length
  const correct = assessment.questions.filter((question) =>
    answerMap.get(question.id)?.selectedOptionId === question.correctOptionId
  ).length
  const answered = assessment.questions.filter((question) => answerMap.get(question.id)?.selectedOptionId).length
  const gaps = analysis.knowledgeGaps ?? []
  const recommendations = analysis.recommendations ?? []
  const feedback = analysis.questionFeedback ?? {}
  const score = Math.max(0, Math.min(100, analysis.overallScore ?? 0))

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:px-6 sm:py-10">
      <div className="mb-7 flex flex-wrap items-start justify-between gap-4">
        <div className="min-w-0">
          <div className="mb-2 inline-flex items-center gap-2 rounded-full border border-brand-blue/15 bg-brand-blue/5 px-3 py-1 text-[11px] font-semibold text-[#A66B1E]">
            <Sparkles size={13} /> {t('analysis.generatedBy')}
          </div>
          <p className="text-[12px] font-semibold tracking-wide text-[#A66B1E]">{t('analysis.stepLabel')}</p>
          <h1 className="mt-1 text-2xl font-bold tracking-tight text-navy sm:text-[28px]">{t('analysis.title')}</h1>
          <p className="mt-2 max-w-2xl truncate text-[13px] text-slate-500" title={`${assessment.title} · ${assessment.sourceFileName}`}>
            {t('analysis.basedOn', { title: assessment.title, file: assessment.sourceFileName })}
          </p>
        </div>
        <button
          onClick={() => { reset(); navigate('/upload') }}
          className="focus-ring inline-flex shrink-0 items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-[13px] font-semibold text-slate-600 shadow-sm transition hover:border-slate-300 hover:bg-slate-50"
        >
          <Upload size={15} /> {t('analysis.newAssessment')}
        </button>
      </div>

      <section className="mb-7 overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-card">
        <div className="grid md:grid-cols-[1.15fr_2fr]">
          <div className="relative overflow-hidden bg-navy px-6 py-7 text-white sm:px-8">
            <div className="pointer-events-none absolute -end-12 -top-16 h-48 w-48 rounded-full border-[28px] border-white/5" />
            <p className="relative text-[13px] font-medium text-white/70">{t('analysis.overallScore')}</p>
            <div className="relative mt-3 flex items-end gap-2">
              <span className="text-6xl font-bold leading-none tracking-tight">{score}</span>
              <span className="mb-1 text-sm text-white/60">/ 100</span>
            </div>
            <div className="relative mt-5 h-2 overflow-hidden rounded-full bg-white/15">
              <div className="h-full rounded-full bg-[#FF8F3A] transition-all" style={{ width: `${score}%` }} />
            </div>
            <p className="relative mt-4 max-w-sm text-[12px] leading-relaxed text-white/65">{t('analysis.scoreContext')}</p>
          </div>
          <div className="grid grid-cols-2 gap-px bg-slate-100 sm:grid-cols-3">
            <div className="bg-white p-5 sm:p-6">
              <div className="flex items-center gap-2 text-slate-400"><BookOpen size={15} /><span className="text-[11px] font-medium">{t('analysis.questionsAnswered')}</span></div>
              <p className="mt-3 text-2xl font-bold text-navy">{answered}<span className="ms-1 text-sm font-medium text-slate-400">/ {total}</span></p>
            </div>
            <div className="bg-white p-5 sm:p-6">
              <div className="flex items-center gap-2 text-slate-400"><CheckCircle2 size={15} /><span className="text-[11px] font-medium">{t('analysis.correctAnswers')}</span></div>
              <p className="mt-3 text-2xl font-bold text-navy">{correct}<span className="ms-1 text-sm font-medium text-slate-400">/ {total}</span></p>
            </div>
            <div className="col-span-2 bg-white p-5 sm:col-span-1 sm:p-6">
              <div className="flex items-center gap-2 text-slate-400"><Target size={15} /><span className="text-[11px] font-medium">{t('analysis.mcqAccuracy')}</span></div>
              <p className="mt-3 text-2xl font-bold text-navy">{analysis.mcqAccuracy}<span className="ms-0.5 text-sm font-medium text-slate-400">%</span></p>
            </div>
          </div>
        </div>
      </section>

      <section className="mb-8">
        <div className="mb-3">
          <h2 className="text-[16px] font-bold text-navy">{t('analysis.performanceSummary')}</h2>
          <p className="mt-1 text-[12px] text-slate-400">{t('analysis.scoreContext')}</p>
        </div>
        <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-5">
          <StatCard label={t('analysis.mcqAccuracy')} value={analysis.mcqAccuracy} icon={CheckSquare} />
          <StatCard label={t('analysis.conceptualUnderstanding')} value={analysis.conceptualUnderstanding} icon={Target} />
          <StatCard label={t('analysis.criticalThinking')} value={analysis.criticalThinking} icon={Lightbulb} />
          <StatCard label={t('analysis.explanationQuality')} value={analysis.explanationQuality} icon={MessageSquareText} />
          <StatCard label={t('analysis.knowledgeRetention')} value={analysis.knowledgeRetention} icon={History} />
        </div>
      </section>

      <section className="mb-8">
        <HexRadarChart data={analysis.radar ?? []} />
        <p className="mt-2 px-1 text-[11px] leading-relaxed text-slate-400">{t('analysis.radarNote')}</p>
      </section>

      <section className="mb-8">
        <div className="mb-4">
          <h2 className="text-[17px] font-bold text-navy">{t('analysis.gapsTitle')}</h2>
          <p className="mt-1 text-[13px] text-slate-500">{t('analysis.gapsSubtitle')}</p>
        </div>
        {gaps.length > 0 ? (
          <div className="grid gap-4 md:grid-cols-2">
            {gaps.map((gap, index) => <KnowledgeGapCard key={`${gap.topic}-${index}`} gap={gap} />)}
          </div>
        ) : (
          <div className="rounded-xl border border-dashed border-slate-300 bg-white px-5 py-8 text-center text-[13px] text-slate-500">{t('analysis.noGaps')}</div>
        )}
      </section>

      <section className="mb-8">
        <div className="mb-4">
          <h2 className="text-[17px] font-bold text-navy">{t('analysis.recsTitle')}</h2>
          <p className="mt-1 text-[13px] text-slate-500">{t('analysis.recsSubtitle')}</p>
        </div>
        {recommendations.length > 0 ? (
          <div className="grid gap-3 md:grid-cols-2">
            {recommendations.map((rec) => <RecommendationCard key={rec.priority} rec={rec} />)}
          </div>
        ) : (
          <div className="rounded-xl border border-dashed border-slate-300 bg-white px-5 py-8 text-center text-[13px] text-slate-500">{t('analysis.noRecommendations')}</div>
        )}
      </section>

      <section>
        <div className="mb-4">
          <h2 className="text-[17px] font-bold text-navy">{t('analysis.reviewTitle')}</h2>
          <p className="mt-1 text-[13px] text-slate-500">{t('analysis.reviewSubtitle')}</p>
        </div>
        <div className="space-y-3">
          {assessment.questions.map((question) => (
            <QuestionReviewCard
              key={question.id}
              question={question}
              answer={answerMap.get(question.id)}
              feedback={feedback[question.id]}
            />
          ))}
        </div>
      </section>
    </div>
  )
}
