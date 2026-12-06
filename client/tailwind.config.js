/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        navy: { DEFAULT: '#4B5A3C', 50: '#F0F1EC' },
        brand: { blue: '#FF8F3A' },
        olive: { DEFAULT: '#4B5A3C', deep: '#35402A' },
        orange: { DEFAULT: '#FF8F3A', deep: '#E97825' },
        beige: { DEFAULT: '#E3D8C5', border: '#D4C7B0' },
        ink: '#1F241B',
        surface: '#FFFFFF',
        canvas: '#E3D8C5',
        success: '#4B5A3C',
        warning: '#A66B1E',
        danger: '#B45345',
        slate: {
          50: '#FBF9F5', 100: '#F3EEE5', 200: '#D4C7B0', 300: '#C6B99F',
          350: '#B6AA94', 400: '#8A8D7C', 500: '#68705F', 600: '#4E5647',
          700: '#353F2E', 800: '#293222', 900: '#1F241B'
        },
      },
      fontFamily: {
        sans: ['Inter', 'Noto Sans Arabic', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        display: ['Plus Jakarta Sans', 'Noto Kufi Arabic', 'Inter', 'sans-serif'],
        arabic: ['Noto Sans Arabic', 'Tajawal', 'sans-serif'],
      },
      boxShadow: {
        card: '0 1px 2px rgba(31, 36, 27, 0.035), 0 8px 24px rgba(31, 36, 27, 0.045)',
      },
      borderRadius: { '2xl': '1.25rem' },
    },
  },
  plugins: [],
}
