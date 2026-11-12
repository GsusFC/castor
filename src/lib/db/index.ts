import { drizzle } from 'drizzle-orm/node-postgres'
import { Pool } from 'pg'
import * as schema from './schema'
import { env } from '@/lib/env'
import { dbLogger } from '@/lib/logger'

const pool = new Pool({
  connectionString: env.DATABASE_URL ?? 'postgresql://localhost:5432/castor',
  max: 2,
  connectionTimeoutMillis: 5000,
})

pool.on('error', (error) => dbLogger.error({ error: error.name }, 'Idle database connection failed'))

export const db = drizzle(pool, { schema })

export * from './schema'
