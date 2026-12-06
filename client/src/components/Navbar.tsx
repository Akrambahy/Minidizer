import { Link, useLocation } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import LanguageSwitcher from './LanguageSwitcher'

export default function Navbar() {
  const location = useLocation()
  const { t } = useTranslation()
  const steps = [
    { label: t('common.steps.upload'), match: '/upload', number: '01' },
    { label: t('common.steps.assessment'), match: '/assessment', number: '02' },
    { label: t('common.steps.analysis'), match: '/analysis', number: '03' },
  ]

  return (
    <header className="sticky top-0 z-30 border-b border-[#D4C7B0] bg-[#E3D8C5]/95 backdrop-blur-sm">
      <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-3 sm:px-6 lg:px-8">
        <Link to="/upload" className="group flex min-w-0 items-center gap-3" aria-label="MINIDIZER home">
          <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border border-[#D4C7B0] bg-[#FAF7F2] p-1.5">
            <img src="/minidizer-mark.png" alt="" className="h-full w-full object-contain" />
          </span>
          <span className="min-w-0 leading-tight">
            <span className="block text-[16px] font-extrabold tracking-[0.045em] text-[#4B5A3C]">MINIDIZER</span>
            <span className="mt-0.5 hidden text-[10px] font-medium tracking-wide text-[#68705F] sm:block">{t('common.appTagline')}</span>
          </span>
        </Link>

        <div className="flex items-center gap-3 sm:gap-5">
          <nav aria-label="Progress" className="hidden items-center gap-1 md:flex">
            {steps.map((step, index) => {
              const active = location.pathname.startsWith(step.match)
              const complete = index < steps.findIndex((item) => location.pathname.startsWith(item.match))
              return (
                <span key={step.match} className="flex items-center gap-1.5">
                  <span className={`inline-flex items-center gap-2 rounded-lg px-3 py-2 text-[12px] font-semibold transition ${active ? 'bg-[#4B5A3C] text-white' : complete ? 'text-[#4B5A3C]' : 'text-[#8A8D7C]'}`}>
                    <span className={`text-[10px] ${active ? 'text-[#FFB477]' : 'text-[#A66B1E]'}`}>{step.number}</span>
                    {step.label}
                  </span>
                  {index < steps.length - 1 && <span className="mx-0.5 h-px w-3 bg-[#C6B99F]" />}
                </span>
              )
            })}
          </nav>
          <LanguageSwitcher />
        </div>
      </div>
    </header>
  )
}
