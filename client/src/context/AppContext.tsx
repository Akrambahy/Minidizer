import React, { createContext, useContext, useState, useCallback } from 'react'
import { Assessment, StudentAnswer, AnalysisResult } from '../types'

interface AppState {
  assessment: Assessment | null
  answers: StudentAnswer[]
  analysis: AnalysisResult | null
  sourceFileName: string | null
  setAssessment: (a: Assessment) => void
  setAnswers: (a: StudentAnswer[]) => void
  setAnalysis: (a: AnalysisResult) => void
  setSourceFileName: (n: string) => void
  reset: () => void
}

const STORAGE_KEY = 'eduanalyzer:state:v1'

function loadPersisted(): Partial<AppState> {
  try {
    const raw = sessionStorage.getItem(STORAGE_KEY)
    if (!raw) return {}
    const parsed = JSON.parse(raw)
    return {
      assessment: parsed.assessment ?? null,
      answers: parsed.answers ?? [],
      analysis: parsed.analysis ?? null,
      sourceFileName: parsed.sourceFileName ?? null,
    }
  } catch {
    return {}
  }
}

function persist(data: Pick<AppState, 'assessment' | 'answers' | 'analysis' | 'sourceFileName'>) {
  try {
    sessionStorage.setItem(STORAGE_KEY, JSON.stringify(data))
  } catch {
    // ignore quota / privacy-mode failures — in-memory state still works
  }
}

const AppContext = createContext<AppState | null>(null)

export function AppProvider({ children }: { children: React.ReactNode }) {
  const initial = loadPersisted()
  const [assessment, setAssessmentState] = useState<Assessment | null>(initial.assessment ?? null)
  const [answers, setAnswersState] = useState<StudentAnswer[]>(initial.answers ?? [])
  const [analysis, setAnalysisState] = useState<AnalysisResult | null>(initial.analysis ?? null)
  const [sourceFileName, setSourceFileNameState] = useState<string | null>(initial.sourceFileName ?? null)

  const setAssessment = useCallback((a: Assessment) => {
    setAssessmentState(a)
    persist({ assessment: a, answers: [], analysis: null, sourceFileName })
    setAnswersState([])
    setAnalysisState(null)
  }, [sourceFileName])

  const setAnswers = useCallback(
    (a: StudentAnswer[]) => {
      setAnswersState(a)
      persist({ assessment, answers: a, analysis, sourceFileName })
    },
    [assessment, analysis, sourceFileName],
  )

  const setAnalysis = useCallback(
    (a: AnalysisResult) => {
      setAnalysisState(a)
      persist({ assessment, answers, analysis: a, sourceFileName })
    },
    [assessment, answers, sourceFileName],
  )

  const setSourceFileName = useCallback((n: string) => {
    setSourceFileNameState(n)
  }, [])

  const reset = useCallback(() => {
    setAssessmentState(null)
    setAnswersState([])
    setAnalysisState(null)
    setSourceFileNameState(null)
    try {
      sessionStorage.removeItem(STORAGE_KEY)
    } catch {
      // ignore
    }
  }, [])

  const value: AppState = {
    assessment,
    answers,
    analysis,
    sourceFileName,
    setAssessment,
    setAnswers,
    setAnalysis,
    setSourceFileName,
    reset,
  }

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>
}

export function useAppState(): AppState {
  const ctx = useContext(AppContext)
  if (!ctx) throw new Error('useAppState must be used within AppProvider')
  return ctx
}
