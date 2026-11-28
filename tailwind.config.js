/**
 * Tailwind configuration for the Dynamic BeamAI.NG Cognition Monitor.
 *
 * The build step runs automatically when the mod loads: BeamNG's UI pipeline
 * picks up the generated stylesheet from dist/output.css, so no manual build
 * is required for end users. Content globs cover every app template and
 * script, which keeps purging authoritative and cannot drop a class that is
 * referenced at runtime.
 *
 * @type {import('tailwindcss').Config}
 */
module.exports = {
  content: [
    './ui/**/*.html',
    './ui/**/*.js'
  ],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        noai: {
          50: '#eef2ff',
          100: '#e0e7ff',
          200: '#c7d2fe',
          300: '#a5b4fc',
          400: '#818cf8',
          500: '#6366f1',
          600: '#4f46e5',
          700: '#4338ca',
          800: '#3730a3',
          900: '#312e81',
          950: '#1e1b4b',
          violet: '#8b5cf6',
          emerald: '#34d399',
          amber: '#fbbf24'
        }
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        mono: ['JetBrains Mono', 'Consolas', 'monospace']
      },
      boxShadow: {
        glass: '0 24px 48px -12px rgba(99, 102, 241, 0.25)'
      },
      backdropBlur: {
        xs: '2px'
      }
    }
  },
  plugins: []
};
