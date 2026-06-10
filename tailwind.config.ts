import type { Config } from 'tailwindcss'

const config: Config = {
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx,mdx}',
    './src/components/**/*.{js,ts,jsx,tsx,mdx}',
    './src/app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      fontFamily: {
        kanit: ['Kanit', 'sans-serif'],
      },
      colors: {
        forest: {
          DEFAULT: '#0D1F1A',
          light: '#162e22',
          muted: '#1f3d2e',
        },
        gold: {
          DEFAULT: '#C9A84C',
          light: '#e0c068',
          pale: '#f2e8c8',
        },
        sage: {
          DEFAULT: '#4A7C59',
          light: '#5a9a6e',
          pale: '#e8f2eb',
        },
        parchment: '#F2EDE4',
      },
    },
  },
  plugins: [],
}
export default config
