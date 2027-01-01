
import { DatabaseSync } from 'node:sqlite'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const currentFile = fileURLToPath(import.meta.url)
const currentDirectory = path.dirname(currentFile)

const databasePath = path.resolve(
  currentDirectory,
  '../../database/nexus.db'
)

export const database = new DatabaseSync(databasePath)

database.exec('PRAGMA foreign_keys = ON')

console.log('NEXUS Database connected successfully!')
