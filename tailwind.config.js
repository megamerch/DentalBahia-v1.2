/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Poppins', 'sans-serif'],
      },
      colors: {
        primary: {
          50: '#e6f7f7',
          100: '#ccefef',
          200: '#99dfdf',
          300: '#66cfcf',
          400: '#33bfbf',
          500: '#00afaf',
          600: '#00a0a0',
          700: '#008c8c',
          800: '#007878',
          900: '#006464',
        },
        secondary: {
          50: '#e6f0f9',
          100: '#cce1f3',
          200: '#99c3e7',
          300: '#66a5db',
          400: '#3387cf',
          500: '#0069c3',
          600: '#0060b2',
          700: '#00539b',
          800: '#004684',
          900: '#00396d',
        },
        accent: {
          50: '#f0f9f9',
          100: '#e1f3f3',
          200: '#c3e7e7',
          300: '#a5dbdb',
          400: '#87cfcf',
          500: '#69c3c3',
          600: '#5fb2b2',
          700: '#539b9b',
          800: '#478484',
          900: '#3b6d6d',
        },
      },
      animation: {
        'fade-in': 'fadeIn 0.5s ease-in-out',
        'slide-up': 'slideUp 0.5s ease-out',
      },
      keyframes: {
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        slideUp: {
          '0%': { transform: 'translateY(20px)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' },
        },
      },
    },
  },
  plugins: [],
};