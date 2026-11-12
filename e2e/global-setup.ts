import { drizzle } from 'drizzle-orm/node-postgres'
import { migrate } from 'drizzle-orm/node-postgres/migrator'
import { Pool } from 'pg'
import { accountMembers, accounts, users } from '../src/lib/db/schema'

export default async function globalSetup() {
  const connectionString = process.env.PLAYWRIGHT_E2E_DB_URL
  if (!connectionString || new URL(connectionString).pathname !== '/castor_e2e') {
    throw new Error('Set PLAYWRIGHT_E2E_DB_URL to a dedicated PostgreSQL database named castor_e2e')
  }

  const pool = new Pool({ connectionString })
  const db = drizzle(pool)
  try {
    await migrate(db, { migrationsFolder: 'drizzle-postgres' })
    await db.transaction(async (tx) => {
      await tx.insert(users).values([
        { id: 'e2e-user-owner', fid: 111111, username: 'owner', displayName: 'Owner', role: 'admin' },
        { id: 'e2e-user-member', fid: 222222, username: 'member', displayName: 'Member', role: 'member' },
      ]).onConflictDoNothing({ target: users.id })
      await tx.insert(accounts).values({
        id: 'e2e-account-1',
        fid: 333333,
        username: 'e2eaccount',
        displayName: 'E2E Account',
        signerUuid: 'e2e-signer-uuid',
        signerStatus: 'approved',
        type: 'business',
        ownerId: 'e2e-user-owner',
      }).onConflictDoNothing({ target: accounts.id })
      const membership = {
        id: 'e2e-member-1',
        accountId: 'e2e-account-1',
        userId: 'e2e-user-member',
        role: 'member' as const,
        canEditContext: false,
      }
      await tx.insert(accountMembers).values(membership).onConflictDoUpdate({
        target: accountMembers.id,
        set: { canEditContext: false },
      })
    })
  } finally {
    await pool.end()
  }
}
