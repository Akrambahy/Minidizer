# EduAnalyzer — AI Educational Analyzer

An MVP EdTech SaaS app that turns uploaded educational content into an
AI-generated assessment, then analyzes a student's answers to score
understanding, surface knowledge gaps, and recommend next steps.

```
eduanalyzer/
  client/   React + TypeScript + Vite frontend (Tailwind, React Router, Recharts)
  server/   ASP.NET Core 8 Web API backend (the two AI services live here)
```

## Run it

You need the **.NET 8 SDK** and **Node.js 18+**.

**1. Start the backend** (from `server/`):

```bash
cd server
dotnet restore
dotnet run
```

This starts the API on `http://localhost:5265` (see
`Properties/launchSettings.json`) and serves a Swagger UI at `/swagger` in
development.

**2. Start the frontend** (from `client/`, in a second terminal):

```bash
cd client
npm install
npm run dev
```

Open the printed local URL (usually `http://localhost:5173`). Vite proxies
`/api/*` requests to the backend automatically in dev (see
`client/vite.config.ts`), so no extra configuration is needed.

## How it works

1. **`/upload`** — drag in a PDF/DOCX/TXT file. "Generate Assessment" calls
   `POST /api/assessments/generate` on the backend.
2. **`/assessment/:id`** — answer each MCQ and explain your reasoning.
   Answers persist in React context + `sessionStorage` as you navigate
   between questions.
3. **`/analysis/:id`** — submitting calls `POST /api/assessments/analyze`.
   .NET calculates objective MCQ accuracy and the derived indicators; Gemini
   evaluates written explanations, provides per-question feedback, and drafts
   topic-specific recommendations. The six-axis radar is an indicative profile
   derived from the assessment evidence, not a standardized psychometric test.

The backend is stateless: the client holds the assessment and the student's
answers, and sends both back to `/analyze` in one request. No database is
needed for the MVP.

## Language support (English / Arabic)

The UI ships with a language switcher in the navbar (`client/src/components/
LanguageSwitcher.tsx`), backed by `i18next` / `react-i18next`:

- Switching language updates every label in the interface (`client/src/i18n/
  locales/en.json` and `ar.json`), flips the page to `dir="rtl"`, and swaps
  in an Arabic-optimized font (Tajawal) — see `client/src/i18n/index.ts` and
  `client/src/index.css`.
- The choice also travels with each "Generate Assessment" request as a
  `language` field, so the **backend generates the assessment's actual
  content** (title, topics, questions, options) in that language too. The
  Gemini prompts explicitly request Arabic or English output based on this field.
- The language choice is remembered in `localStorage` across visits.

To add another language: add a new `locales/<lang>.json` file, add the code
to `SUPPORTED_LANGUAGES` in `client/src/i18n/index.ts`, and add a matching
content builder in `SampleAssessmentData.cs` (plus template strings in
`AnalysisLocalizer.cs` if you want localized analysis narrative too).

## Gemini API setup

The existing service interfaces and HTTP endpoints are preserved. The backend now registers `GeminiQuestionGeneratorService` and `GeminiLearningAnalyzerService` behind the existing `IQuestionGeneratorService` and `ILearningAnalyzerService` interfaces. Gemini is called through the REST API using `HttpClient`.

Create an API key in Google AI Studio, then configure it as a .NET user secret from `server/`:

```bash
dotnet user-secrets init
dotnet user-secrets set "Gemini:ApiKey" "YOUR_GEMINI_API_KEY"
```

Alternatively, set the environment variable `Gemini__ApiKey`. Do not put the API key in `appsettings.json`, frontend code, or source control. The model defaults to `gemini-3.5-flash-lite` and can be changed using `Gemini:Model`.

The upload page extracts text from PDF, DOCX, and TXT files in the browser, then sends the extracted text through the existing `POST /api/assessments/generate` JSON request. PDF files that contain only scanned images need OCR; this MVP extractor reads embedded PDF text and does not perform OCR. The backend rejects empty or very short extracted content.

Both Gemini services request JSON output. The learning analyzer uses a JSON response schema for its narrative response, validates/normalizes the returned feedback, and calculates numerical scores in .NET instead of asking the model to grade itself. Arabic assessments receive Arabic analysis text; English assessments receive English analysis text. Prompt instructions require feedback to be grounded in the supplied questions and student responses. These checks reduce unsupported output but do not mathematically guarantee that every generated statement is correct; review generated assessments before using them for high-stakes evaluation.

## Project structure

```
server/
  Controllers/   AssessmentsController — the two HTTP endpoints
  Services/      I*Service interfaces + Gemini REST client and implementations
                 (Mock implementations remain available but are not registered)
  Data/          Sample bilingual assessment content
  Models/        Shared request/response shapes (mirrors client/src/types)

client/
  src/components/  reusable UI (cards, charts, upload zone, states, language switcher)
  src/context/     AppContext — preserves assessment/answers/analysis across routes
  src/i18n/        i18next setup + en/ar translation resources
  src/pages/       UploadPage, AssessmentPage, AnalysisPage (one per route)
  src/services/    aiService.ts — HTTP client for the two backend endpoints
  src/types/       shared TypeScript types (mirrors server/Models)
```

## Verification

Run `dotnet build` from `server/` and `npm install && npm run build` from
`client/` after downloading. The editing environment used for this revision
does not have the .NET SDK, and dependency installation for the frontend
could not be completed there, so neither build is claimed as verified.
