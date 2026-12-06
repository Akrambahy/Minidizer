import { Routes, Route, Navigate } from 'react-router-dom'
import { AppProvider } from './context/AppContext'
import Navbar from './components/Navbar'
import UploadPage from './pages/UploadPage'
import AssessmentPage from './pages/AssessmentPage'
import AnalysisPage from './pages/AnalysisPage'

export default function App() {
  return (
    <AppProvider>
      <div className="min-h-screen bg-canvas">
        <Navbar />
        <main>
          <Routes>
            <Route path="/" element={<Navigate to="/upload" replace />} />
            <Route path="/upload" element={<UploadPage />} />
            <Route path="/assessment/:id" element={<AssessmentPage />} />
            <Route path="/analysis/:id" element={<AnalysisPage />} />
            <Route path="*" element={<Navigate to="/upload" replace />} />
          </Routes>
        </main>
      </div>
    </AppProvider>
  )
}
