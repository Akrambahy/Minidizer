import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      // Forwards API calls to the ASP.NET Core backend during `npm run dev`
      // so the client can call relative `/api/...` paths in every environment.
      '/api': {
        target: 'https://minidizer.runasp.net',
        changeOrigin: true,
      },
    },
  },
})
