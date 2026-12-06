export type Difficulty = 'easy' | 'medium' | 'hard'

export interface MCQOption {
  id: string
  text: string
}

export interface Question {
  id: string
  number: number
  topic: string
  difficulty: Difficulty
  prompt: string
  options: MCQOption[]
  correctOptionId: string
  expectedExplanation: string
}

export type UILanguage = 'en' | 'ar'

export interface Assessment {
  id: string
  title: string
  sourceFileName: string
  language: UILanguage
  topics: string[]
  questions: Question[]
  createdAt: string
}

export interface StudentAnswer {
  questionId: string
  selectedOptionId: string | null
  explanation: string
}

export interface SubmittedAssessment {
  assessmentId: string
  answers: StudentAnswer[]
  submittedAt: string
}

export interface RadarDimension {
  dimension: string
  score: number
}

export type Severity = 'low' | 'medium' | 'high'

export interface KnowledgeGap {
  topic: string
  status: 'strong' | 'partial' | 'weak'
  problem: string
  evidence: string
  severity: Severity
  suggestion: string
}

export interface Recommendation {
  priority: number
  title: string
  description: string
  relatedTopic: string
}

export interface QuestionFeedback {
  questionId: string
  understoodCorrectly: string
  misunderstood: string
  suggestedCorrection: string
  explanationEvaluation: string
  explanationQuality: 'strong' | 'adequate' | 'weak'
}

export interface AnalysisResult {
  assessmentId: string
  overallScore: number
  mcqAccuracy: number
  conceptualUnderstanding: number
  criticalThinking: number
  explanationQuality: number
  knowledgeRetention: number
  radar: RadarDimension[]
  knowledgeGaps: KnowledgeGap[]
  recommendations: Recommendation[]
  questionFeedback: Record<string, QuestionFeedback>
  analyzedAt: string
}
