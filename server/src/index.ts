
import express from 'express'
import cors from 'cors'
import dotenv from 'dotenv'
import { database } from './database.js'

dotenv.config()

const app = express()
const PORT = process.env.PORT || 3000

// Middleware
app.use(cors())
app.use(express.json())

// Health Check
app.get('/health/database', (req, res) => {
  try {
    const result = database.prepare('SELECT 1 AS status').get()

    res.json({
      status: 'OK',
      database: result,
    })
  } catch (error) {
    res.status(500).json({
      status: 'ERROR',
      message: 'Database connection failed',
    })
  }
})
app.get('/health', (req, res) => {
  res.json({
    status: 'OK',
    message: 'NEXUS Backend is running!',
  })
})

// Start Server
app.listen(PORT, () => {
  console.log(`NEXUS Server running on http://localhost:${PORT}`)
})
