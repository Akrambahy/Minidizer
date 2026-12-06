import { useTranslation } from 'react-i18next'
import { Languages } from 'lucide-react'
import { SUPPORTED_LANGUAGES, SupportedLanguage } from '../i18n'

const LABELS: Record<SupportedLanguage, string> = {
  en: 'English',
  ar: 'العربية',
}

export default function LanguageSwitcher() {
  const { i18n, t } = useTranslation()
  const current = (i18n.language as SupportedLanguage) in LABELS ? (i18n.language as SupportedLanguage) : 'en'

  return (
    <label className="focus-ring flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-2.5 py-1.5 text-[13px] font-medium text-slate-500 transition hover:bg-canvas">
      <Languages size={14} />
      <span className="sr-only">{t('common.language')}</span>
      <select
        value={current}
        onChange={(e) => i18n.changeLanguage(e.target.value)}
        className="cursor-pointer bg-transparent text-[13px] font-medium text-slate-600 focus:outline-none"
        aria-label={t('common.language')}
      >
        {SUPPORTED_LANGUAGES.map((lng) => (
          <option key={lng} value={lng}>
            {LABELS[lng]}
          </option>
        ))}
      </select>
    </label>
  )
}
