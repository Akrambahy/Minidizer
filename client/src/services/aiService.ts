import { Assessment, AnalysisResult, StudentAnswer } from '../types'

/**
 * Thin client for the ASP.NET Core backend's two AI endpoints.
 *
 * The backend (server/Services/*) is where the actual AI Service 1
 * (Question Generator) and AI Service 2 (Learning Analyzer) live — this
 * module just calls them over HTTP. See the main README for how to swap
 * the backend's simulated services for a real provider.
 */

const API_BASE = (import.meta.env.VITE_API_BASE_URL ?? '').replace(/\/$/, '')

async function postJSON<T>(path: string, body: unknown): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })

  if (!res.ok) {
    let message = `Request to ${path} failed (${res.status})`
    try {
      const payload = await res.json()
      if (payload?.message) message = payload.message
    } catch {
      // response body wasn't JSON — keep the generic message
    }
    throw new Error(message)
  }

  return (await res.json()) as T
}

// ---- AI Service 1: Question Generator -------------------------------------

export async function generateAssessment(
  content: string,
  fileName: string,
  language: 'en' | 'ar',
): Promise<Assessment> {
  return postJSON<Assessment>('/api/assessments/generate', { content, fileName, language })
}

// ---- AI Service 2: Learning Analyzer ---------------------------------------

export async function analyzeAssessment(
  assessment: Assessment,
  answers: StudentAnswer[],
): Promise<AnalysisResult> {
  return postJSON<AnalysisResult>('/api/assessments/analyze', { assessment, answers })
}
