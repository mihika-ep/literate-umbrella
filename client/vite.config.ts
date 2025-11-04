import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// Flight Delay Prediction Frontend
// Configuration for Vite build tool with React and proxy to backend API
export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000,
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true
      }
    }
  }
})
