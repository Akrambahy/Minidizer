import { useTranslation } from 'react-i18next'
import { Difficulty } from '../types'

const classNames: Record<Difficulty, string> = {
  easy: 'bg-success/10 text-success',
  medium: 'bg-warning/10 text-warning',
  hard: 'bg-danger/10 text-danger',
}

export default function DifficultyBadge({ difficulty }: { difficulty: Difficulty }) {
  const { t } = useTranslation()
  return (
    <span className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${classNames[difficulty]}`}>
      {t(`common.difficulty.${difficulty}`)}
    </span>
  )
}
