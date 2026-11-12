import { loadEnvConfig } from '@next/env'
import { defineConfig } from 'drizzle-kit'

loadEnvConfig(process.cwd())

export default defineConfig({
  schema: './src/lib/db/schema.ts',
  out: './drizzle-postgres',
  dialect: 'postgresql',
  dbCredentials: {
    url: process.env.DRIZZLE_DB_URL ?? process.env.DATABASE_URL ?? 'postgresql://localhost:5432/castor',
  },
})
