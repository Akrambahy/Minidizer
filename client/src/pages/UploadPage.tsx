import { useCallback, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { Sparkles, FileSearch, AlertCircle, BookOpen, BrainCircuit, TrendingUp } from 'lucide-react'
import FileUploadZone from '../components/FileUploadZone'
import LoadingState from '../components/LoadingState'
import { useAppState } from '../context/AppContext'
import { generateAssessment } from '../services/aiService'
import { SupportedLanguage } from '../i18n'
import { extractTextFromFile } from '../services/fileTextExtractor'

export default function UploadPage() {
  const navigate = useNavigate()
  const { t, i18n } = useTranslation()
  const { setAssessment, setSourceFileName } = useAppState()
  const [file, setFile] = useState<File | null>(null)
  const [previewText, setPreviewText] = useState('')
  const [extractedContent, setExtractedContent] = useState('')
  const [isGenerating, setIsGenerating] = useState(false)
  const [isExtracting, setIsExtracting] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const handleFileSelected = useCallback(async (selected: File) => {
    setFile(selected)
    setIsExtracting(true)
    setError(null)
    setPreviewText('')
    setExtractedContent('')
    try {
      const content = await extractTextFromFile(selected)
      if (content.length < 80) throw new Error('Not enough readable text was found. The file may be scanned or image-only.')
      setExtractedContent(content)
      setPreviewText(content.slice(0, 1200))
    } catch (e) {
      setFile(null)
      setError(e instanceof Error ? e.message : 'Could not read the uploaded file.')
    } finally {
      setIsExtracting(false)
    }
  }, [])

  const handleClear = useCallback(() => {
    setFile(null)
    setPreviewText('')
    setExtractedContent('')
    setError(null)
  }, [])

  const handleGenerate = useCallback(async () => {
    if (!file || !extractedContent.trim()) return
    setIsGenerating(true)
    setError(null)
    try {
      const language = (i18n.language as SupportedLanguage) === 'ar' ? 'ar' : 'en'
      const assessment = await generateAssessment(extractedContent, file.name, language)
      setAssessment(assessment)
      setSourceFileName(file.name)
      navigate(`/assessment/${assessment.id}`)
    } catch (e) {
      setError(i18n.language.startsWith('ar') ? t('upload.errorGeneric') : e instanceof Error ? e.message : t('upload.errorGeneric'))
    } finally {
      setIsGenerating(false)
    }
  }, [file, extractedContent, setAssessment, setSourceFileName, navigate, i18n.language, t])

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:px-6 sm:py-12 lg:px-8">
      <div className="mb-8 grid gap-8 lg:grid-cols-[1.2fr_.8fr] lg:items-end">
        <div>
          <div className="mb-4 inline-flex items-center gap-2 rounded-full border border-[#D4C7B0] bg-[#FAF7F2] px-3 py-1.5 text-[11px] font-bold uppercase tracking-[.12em] text-[#4B5A3C]">
            <span className="h-2 w-2 rounded-full bg-[#FF8F3A]" /> MINIDIZER · {t('upload.stepLabel')}
          </div>
          <h1 className="max-w-2xl text-[30px] font-extrabold leading-tight tracking-tight text-[#35402A] sm:text-[38px]">{t('upload.title')}</h1>
          <p className="mt-3 max-w-2xl text-[14px] leading-7 text-[#4E5647] sm:text-[15px]">{t('upload.subtitle')}</p>
        </div>
        <div className="hidden items-center justify-end gap-3 lg:flex">
          <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#4B5A3C] text-white"><BookOpen size={21} /></div>
          <div className="flex h-12 w-12 items-center justify-center rounded-2xl border border-[#D4C7B0] bg-[#FAF7F2] text-[#4B5A3C]"><BrainCircuit size={21} /></div>
          <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#FF8F3A] text-[#1F241B]"><TrendingUp size={21} /></div>
        </div>
      </div>

      {isGenerating ? (
        <LoadingState title={t('upload.generating')} subtitle={t('upload.generatingSubtitle')} />
      ) : (
        <div className="grid gap-5 lg:grid-cols-[minmax(0,1fr)_300px]">
          <section className="rounded-2xl border border-[#D4C7B0] bg-white p-5 shadow-card sm:p-7">
            <div className="mb-5 flex items-start justify-between gap-4">
              <div>
                <h2 className="text-[17px] font-bold text-[#35402A]">{t('upload.dropzoneTitle')}</h2>
                <p className="mt-1 text-[13px] text-[#68705F]">{t('upload.dropzoneSubtitle')}</p>
              </div>
              <span className="rounded-lg bg-[#F3EEE5] px-2.5 py-1 text-[10px] font-bold tracking-wide text-[#4B5A3C]">PDF · DOCX · TXT</span>
            </div>
            <FileUploadZone file={file} onFileSelected={handleFileSelected} onClear={handleClear} />

            {isExtracting && <p className="mt-4 text-[12px] font-medium text-[#A66B1E]">{i18n.language.startsWith('ar') ? 'جارٍ استخراج النص من الملف…' : 'Extracting text from your file…'}</p>}

            {file && extractedContent && (
              <div className="mt-5 rounded-xl border border-[#D4C7B0] bg-[#FAF7F2] p-4">
                <div className="mb-2 flex items-center gap-2">
                  <FileSearch size={15} className="text-[#4B5A3C]" />
                  <p className="text-[12px] font-bold text-[#4B5A3C]">{t('upload.contentPreview')}</p>
                  <span className="ms-auto text-[10px] font-medium text-[#8A8D7C]">{extractedContent.length.toLocaleString()} {i18n.language.startsWith('ar') ? 'حرف' : 'characters'}</span>
                </div>
                <p className="max-h-36 overflow-y-auto whitespace-pre-wrap text-[12px] leading-6 text-[#4E5647]">{previewText}</p>
              </div>
            )}

            {error && (
              <div role="alert" className="mt-4 flex items-start gap-2 rounded-xl border border-[#B45345]/20 bg-[#B45345]/5 px-4 py-3 text-[12px] text-[#9B4035]">
                <AlertCircle size={16} className="mt-0.5 shrink-0" />{error}
              </div>
            )}

            <div className="mt-6 flex flex-col gap-3 border-t border-[#EEE7DB] pt-5 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-[11px] leading-5 text-[#8A8D7C]">{i18n.language.startsWith('ar') ? 'سيتم إنشاء الأسئلة اعتمادًا على النص المستخرج من ملفك.' : 'Questions are generated from the text extracted from your file.'}</p>
              <button disabled={!file || isExtracting || !extractedContent} onClick={handleGenerate} className="brand-button focus-ring w-full px-5 py-3 text-[13px] disabled:cursor-not-allowed disabled:opacity-40 sm:w-auto">
                <Sparkles size={16} />{t('upload.generateButton')}
              </button>
            </div>
          </section>

          <aside className="h-fit rounded-2xl border border-[#D4C7B0] bg-[#4B5A3C] p-5 text-white sm:p-6">
            <p className="text-[10px] font-bold uppercase tracking-[.16em] text-[#FFB477]">{i18n.language.startsWith('ar') ? 'كيف تعمل المنصة' : 'How it works'}</p>
            <h2 className="mt-2 text-[19px] font-bold leading-snug">Analyze. Understand. Evolve.</h2>
            <div className="mt-6 space-y-5">
              {[
                { n: '01', title: i18n.language.startsWith('ar') ? 'ارفع المحتوى' : 'Upload material', desc: i18n.language.startsWith('ar') ? 'استخرج النص من ملفك التعليمي.' : 'We extract readable text from your document.' },
                { n: '02', title: i18n.language.startsWith('ar') ? 'أنشئ التقييم' : 'Generate assessment', desc: i18n.language.startsWith('ar') ? 'حوّل المفاهيم إلى أسئلة مرتبطة بالمصدر.' : 'Turn its concepts into source-based questions.' },
                { n: '03', title: i18n.language.startsWith('ar') ? 'افهم مستوى التعلّم' : 'Understand learning', desc: i18n.language.startsWith('ar') ? 'اكتشف نقاط القوة والفجوات المعرفية.' : 'Reveal strengths and knowledge gaps.' },
              ].map((item) => (
                <div key={item.n} className="flex gap-3">
                  <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-white/10 text-[11px] font-bold text-[#FFB477]">{item.n}</span>
                  <div><p className="text-[13px] font-semibold">{item.title}</p><p className="mt-1 text-[11px] leading-5 text-white/65">{item.desc}</p></div>
                </div>
              ))}
            </div>
            <div className="mt-7 border-t border-white/15 pt-4 text-[10px] font-medium tracking-wide text-white/55">MINIDIZER · AI-POWERED EDUCATIONAL ANALYZER</div>
          </aside>
        </div>
      )}
    </div>
  )
}
