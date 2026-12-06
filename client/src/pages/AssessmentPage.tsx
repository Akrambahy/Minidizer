import { useCallback, useMemo, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { ChevronLeft, ChevronRight, CheckCircle2, FileQuestion, AlertCircle } from 'lucide-react'
import { useAppState } from '../context/AppContext'
import { StudentAnswer } from '../types'
import DifficultyBadge from '../components/DifficultyBadge'
import LoadingState from '../components/LoadingState'
import EmptyState from '../components/EmptyState'
import { analyzeAssessment } from '../services/aiService'

export default function AssessmentPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const { t, i18n } = useTranslation()
  const isRtl = i18n.dir() === 'rtl'
  const { assessment, answers, setAnswers, setAnalysis } = useAppState()

  const [currentIndex, setCurrentIndex] = useState(0)
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [submitError, setSubmitError] = useState<string | null>(null)

  const answerMap = useMemo(() => {
    const map = new Map<string, StudentAnswer>()
    answers.forEach((a) => map.set(a.questionId, a))
    return map
  }, [answers])

  const updateAnswer = useCallback(
    (questionId: string, patch: Partial<StudentAnswer>) => {
      const existing = answerMap.get(questionId) ?? { questionId, selectedOptionId: null, explanation: '' }
      const updated: StudentAnswer = { ...existing, ...patch }
      const next = answers.filter((a) => a.questionId !== questionId)
      next.push(updated)
      setAnswers(next)
    },
    [answerMap, answers, setAnswers],
  )

  if (!assessment || assessment.id !== id) {
    return (
      <div className="mx-auto max-w-2xl px-6 py-10">
        <EmptyState
          icon={FileQuestion}
          title={t('assessment.noAssessmentTitle')}
          description={t('assessment.noAssessmentDesc')}
          actionLabel={t('assessment.goToUpload')}
          onAction={() => navigate('/upload')}
        />
      </div>
    )
  }

  const total = assessment.questions.length
  const question = assessment.questions[currentIndex]
  const currentAnswer = answerMap.get(question.id)
  const answeredCount = answers.filter((a) => a.selectedOptionId).length
  const progressPct = Math.round((answeredCount / total) * 100)

  const handleSubmit = async () => {
    setIsSubmitting(true)
    setSubmitError(null)
    try {
      const result = await analyzeAssessment(assessment, answers)
      setAnalysis(result)
      navigate(`/analysis/${assessment.id}`)
    } catch (error) {
      setSubmitError(i18n.language.startsWith('ar') ? t('assessment.analysisError') : error instanceof Error ? error.message : t('assessment.analysisError'))
    } finally {
      setIsSubmitting(false)
    }
  }

  if (isSubmitting) {
    return (
      <div className="mx-auto max-w-2xl px-6 py-10">
        <LoadingState title={t('assessment.analyzing')} subtitle={t('assessment.analyzingSubtitle')} />
      </div>
    )
  }

  const BackIcon = isRtl ? ChevronRight : ChevronLeft
  const ForwardIcon = isRtl ? ChevronLeft : ChevronRight

  return (
    <div className="mx-auto max-w-2xl px-6 py-10">
      <div className="mb-6">
        <p className="text-[13px] font-medium text-[#A66B1E]">{t('assessment.stepLabel')}</p>
        <h1 className="mt-1 text-[22px] font-bold text-navy">{assessment.title}</h1>
        <p className="mt-1 text-[13px] text-slate-400">{t('assessment.topicLabel', { topic: question.topic })}</p>
      </div>

      <div className="mb-6">
        <div className="mb-1.5 flex items-center justify-between text-[12px] text-slate-500">
          <span>{t('assessment.questionOf', { current: currentIndex + 1, total })}</span>
          <span>{t('assessment.percentAnswered', { percent: progressPct })}</span>
        </div>
        <div className="h-2 w-full overflow-hidden rounded-full bg-slate-100">
          <div className="h-full rounded-full bg-brand-blue transition-all" style={{ width: `${progressPct}%` }} />
        </div>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="mb-3 flex items-center gap-2">
          <DifficultyBadge difficulty={question.difficulty} />
          <span className="rounded-full bg-canvas px-2 py-0.5 text-[11px] font-medium text-slate-500">
            {question.topic}
          </span>
        </div>

        <h2 className="text-[16px] font-semibold leading-snug text-navy">{question.prompt}</h2>

        <div className="mt-4 space-y-2">
          {question.options.map((opt) => {
            const selected = currentAnswer?.selectedOptionId === opt.id
            return (
              <button
                key={opt.id}
                onClick={() => updateAnswer(question.id, { selectedOptionId: opt.id })}
                className={`focus-ring flex w-full items-center gap-3 rounded-lg border px-4 py-3 text-left text-[14px] transition rtl:text-right ${
                  selected
                    ? 'border-brand-blue bg-brand-blue/5 text-navy'
                    : 'border-slate-200 text-slate-600 hover:border-slate-300 hover:bg-canvas'
                }`}
              >
                <span
                  className={`flex h-5 w-5 shrink-0 items-center justify-center rounded-full border-2 ${
                    selected ? 'border-brand-blue bg-brand-blue' : 'border-slate-300'
                  }`}
                >
                  {selected && <CheckCircle2 size={14} className="text-white" />}
                </span>
                {opt.text}
              </button>
            )
          })}
        </div>

        <div className="mt-5">
          <label className="text-[13px] font-medium text-slate-500">{t('assessment.explainReasoning')}</label>
          <textarea
            value={currentAnswer?.explanation ?? ''}
            onChange={(e) => updateAnswer(question.id, { explanation: e.target.value })}
            placeholder={t('assessment.explainPlaceholder')}
            rows={3}
            className="focus-ring mt-1.5 w-full rounded-lg border border-slate-200 px-3 py-2.5 text-[13px] text-slate-700 placeholder:text-slate-350 focus:border-brand-blue"
          />
        </div>
      </div>

      {submitError && (
        <div role="alert" className="mt-4 flex items-start gap-2 rounded-xl border border-danger/20 bg-danger/5 px-4 py-3 text-[13px] text-danger">
          <AlertCircle size={16} className="mt-0.5 shrink-0" />
          <span>{submitError}</span>
        </div>
      )}

      <div className="mt-5 flex items-center justify-between">
        <button
          onClick={() => setCurrentIndex((i) => Math.max(0, i - 1))}
          disabled={currentIndex === 0}
          className="focus-ring flex items-center gap-1 rounded-lg px-3 py-2 text-[13px] font-medium text-slate-500 transition hover:bg-canvas disabled:cursor-not-allowed disabled:opacity-40"
        >
          <BackIcon size={16} />
          {t('assessment.previous')}
        </button>

        {currentIndex < total - 1 ? (
          <button
            onClick={() => setCurrentIndex((i) => Math.min(total - 1, i + 1))}
            className="focus-ring flex items-center gap-1 rounded-lg bg-brand-blue px-4 py-2 text-[13px] font-bold text-[#1F241B] transition hover:bg-[#F27F2A]"
          >
            {t('assessment.next')}
            <ForwardIcon size={16} />
          </button>
        ) : (
          <button
            onClick={handleSubmit}
            disabled={answeredCount < total || isSubmitting}
            className="focus-ring rounded-lg bg-brand-blue px-5 py-2 text-[13px] font-bold text-[#1F241B] transition hover:bg-[#F27F2A] disabled:cursor-not-allowed disabled:bg-slate-200 disabled:text-slate-400"
          >
            {t('assessment.submit')}
          </button>
        )}
      </div>
    </div>
  )
}
