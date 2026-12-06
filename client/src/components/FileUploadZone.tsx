import { useCallback, useRef, useState } from 'react'
import { useTranslation } from 'react-i18next'
import { UploadCloud, FileText, X } from 'lucide-react'

const ACCEPTED_TYPES = ['.pdf', '.docx', '.txt']
const ACCEPTED_MIME = [
  'application/pdf',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'text/plain',
]

interface FileUploadZoneProps {
  file: File | null
  onFileSelected: (file: File) => void
  onClear: () => void
}

function formatSize(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`
}

export default function FileUploadZone({ file, onFileSelected, onClear }: FileUploadZoneProps) {
  const { t } = useTranslation()
  const [isDragging, setIsDragging] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const inputRef = useRef<HTMLInputElement>(null)

  const validateAndSet = useCallback(
    (candidate: File) => {
      const ext = candidate.name.slice(candidate.name.lastIndexOf('.')).toLowerCase()
      const typeOk = ACCEPTED_TYPES.includes(ext) || ACCEPTED_MIME.includes(candidate.type)
      if (!typeOk) {
        setError(t('upload.unsupportedType'))
        return
      }
      setError(null)
      onFileSelected(candidate)
    },
    [onFileSelected, t],
  )

  const handleDrop = useCallback(
    (e: React.DragEvent) => {
      e.preventDefault()
      setIsDragging(false)
      const dropped = e.dataTransfer.files?.[0]
      if (dropped) validateAndSet(dropped)
    },
    [validateAndSet],
  )

  if (file) {
    return (
      <div className="flex items-center justify-between rounded-xl border border-slate-200 bg-white p-5 shadow-card">
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-brand-blue/10">
            <FileText size={18} className="text-brand-blue" strokeWidth={2} />
          </div>
          <div>
            <p className="text-[14px] font-medium text-navy">{file.name}</p>
            <p className="text-[12px] text-slate-400">
              {formatSize(file.size)} · {file.type || 'Unknown type'}
            </p>
          </div>
        </div>
        <button
          onClick={onClear}
          className="focus-ring flex h-8 w-8 items-center justify-center rounded-lg text-slate-400 transition hover:bg-slate-50 hover:text-slate-600"
          aria-label={t('upload.removeFile')}
        >
          <X size={16} />
        </button>
      </div>
    )
  }

  return (
    <div>
      <div
        onDragOver={(e) => {
          e.preventDefault()
          setIsDragging(true)
        }}
        onDragLeave={() => setIsDragging(false)}
        onDrop={handleDrop}
        onClick={() => inputRef.current?.click()}
        role="button"
        tabIndex={0}
        onKeyDown={(e) => {
          if (e.key === 'Enter' || e.key === ' ') inputRef.current?.click()
        }}
        className={`focus-ring flex cursor-pointer flex-col items-center justify-center rounded-xl border-2 border-dashed px-6 py-16 text-center transition ${
          isDragging ? 'border-brand-blue bg-brand-blue/5' : 'border-slate-300 bg-white hover:border-slate-400'
        }`}
      >
        <div className="flex h-12 w-12 items-center justify-center rounded-full bg-navy/5">
          <UploadCloud size={22} className="text-navy" strokeWidth={1.75} />
        </div>
        <p className="mt-4 text-[15px] font-medium text-navy">{t('upload.dropzoneTitle')}</p>
        <p className="mt-1 text-[13px] text-slate-400">{t('upload.dropzoneSubtitle')}</p>
        <input
          ref={inputRef}
          type="file"
          accept=".pdf,.docx,.txt"
          className="hidden"
          onChange={(e) => {
            const selected = e.target.files?.[0]
            if (selected) validateAndSet(selected)
          }}
        />
      </div>
      {error && <p className="mt-2 text-[13px] text-danger">{error}</p>}
    </div>
  )
}
