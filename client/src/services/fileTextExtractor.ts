import * as pdfjsLib from 'pdfjs-dist/legacy/build/pdf.mjs'
import pdfWorkerUrl from 'pdfjs-dist/legacy/build/pdf.worker.min.mjs?url'
import mammoth from 'mammoth/mammoth.browser'

pdfjsLib.GlobalWorkerOptions.workerSrc = pdfWorkerUrl

/** Extracts the actual text from supported files in the browser before calling the existing API. */
export async function extractTextFromFile(file: File): Promise<string> {
  const lowerName = file.name.toLowerCase()

  if (lowerName.endsWith('.txt') || file.type === 'text/plain') {
    return (await file.text()).trim()
  }

  if (lowerName.endsWith('.pdf') || file.type === 'application/pdf') {
    const data = new Uint8Array(await file.arrayBuffer())
    const pdf = await pdfjsLib.getDocument({ data }).promise
    const pages: string[] = []

    for (let pageNumber = 1; pageNumber <= pdf.numPages; pageNumber += 1) {
      const page = await pdf.getPage(pageNumber)
      const text = await page.getTextContent()
      const pageText = text.items
        .map((item) => ('str' in item ? item.str : ''))
        .filter(Boolean)
        .join(' ')
      pages.push(pageText)
    }

    return pages.join('\n\n').trim()
  }

  if (lowerName.endsWith('.docx')) {
    const result = await mammoth.extractRawText({ arrayBuffer: await file.arrayBuffer() })
    return result.value.trim()
  }

  throw new Error('Unsupported file type. Please upload PDF, DOCX, or TXT.')
}
