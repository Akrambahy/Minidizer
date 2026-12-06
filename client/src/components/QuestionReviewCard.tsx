import { useTranslation } from 'react-i18next'
import { CheckCircle2, XCircle } from 'lucide-react'
import { Question, StudentAnswer, QuestionFeedback } from '../types'
import DifficultyBadge from './DifficultyBadge'

interface Props {
  question: Question
  answer: StudentAnswer | undefined
  feedback: QuestionFeedback | undefined
}

export default function QuestionReviewCard({ question, answer, feedback }: Props) {
  const { t } = useTranslation()
  const isCorrect = answer?.selectedOptionId === question.correctOptionId
  const selectedOption = question.options.find((o) => o.id === answer?.selectedOptionId)
  const correctOption = question.options.find((o) => o.id === question.correctOptionId)

  return (
    <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-card">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <span className="text-[12px] font-semibold text-slate-400">Q{question.number}</span>
          <DifficultyBadge difficulty={question.difficulty} />
          <span className="rounded-full bg-canvas px-2 py-0.5 text-[11px] font-medium text-slate-500">
            {question.topic}
          </span>
        </div>
        {isCorrect ? (
          <span className="flex items-center gap-1 text-[12px] font-medium text-success">
            <CheckCircle2 size={14} /> {t('analysis.correct')}
          </span>
        ) : (
          <span className="flex items-center gap-1 text-[12px] font-medium text-danger">
            <XCircle size={14} /> {t('analysis.incorrect')}
          </span>
        )}
      </div>

      <p className="mt-3 text-[14px] font-medium text-navy">{question.prompt}</p>

      <div className="mt-3 grid gap-2 sm:grid-cols-2">
        <div className="rounded-lg bg-canvas px-3 py-2">
          <p className="text-[11px] font-medium uppercase tracking-wide text-slate-400">{t('analysis.studentAnswer')}</p>
          <p className={`mt-0.5 text-[13px] ${isCorrect ? 'text-success' : 'text-danger'}`}>
            {selectedOption?.text ?? t('analysis.noAnswerSelected')}
          </p>
        </div>
        <div className="rounded-lg bg-canvas px-3 py-2">
          <p className="text-[11px] font-medium uppercase tracking-wide text-slate-400">{t('analysis.correctAnswer')}</p>
          <p className="mt-0.5 text-[13px] text-navy">{correctOption?.text}</p>
        </div>
      </div>

      {answer?.explanation && (
        <div className="mt-2 rounded-lg bg-canvas px-3 py-2">
          <p className="text-[11px] font-medium uppercase tracking-wide text-slate-400">{t('analysis.studentExplanation')}</p>
          <p className="mt-0.5 text-[13px] text-slate-600">{answer.explanation}</p>
        </div>
      )}

      {feedback && (
        <div className="mt-3 space-y-2 border-t border-slate-100 pt-3">
          <p className="text-[13px] text-slate-600">
            <span className="font-medium text-navy">{t('analysis.understood')}</span>
            {feedback.understoodCorrectly}
          </p>
          <p className="text-[13px] text-slate-600">
            <span className="font-medium text-navy">{t('analysis.missed')}</span>
            {feedback.misunderstood}
          </p>
          <p className="text-[13px] text-slate-600">
            <span className="font-medium text-navy">{t('analysis.correction')}</span>
            {feedback.suggestedCorrection}
          </p>
          <div className="rounded-lg border border-slate-100 bg-slate-50 px-3 py-2.5">
            <div className="mb-1 flex flex-wrap items-center justify-between gap-2">
              <span className="text-[11px] font-semibold text-slate-500">{t('analysis.reasoningReview')}</span>
              <span className={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${feedback.explanationQuality === 'strong' ? 'bg-success/10 text-success' : feedback.explanationQuality === 'adequate' ? 'bg-warning/10 text-warning' : 'bg-danger/10 text-danger'}`}>
                {t(`analysis.explanationLevels.${feedback.explanationQuality}`)}
              </span>
            </div>
            <p className="text-[13px] leading-relaxed text-slate-600">{feedback.explanationEvaluation}</p>
          </div>
        </div>
      )}
    </div>
  )
}
