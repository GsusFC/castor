# Caster - Farcaster Scheduler

Herramienta interna para programar y gestionar casts en múltiples cuentas de Farcaster.

## Stack

- **Framework**: Next.js 15 con App Router
- **Database**: PostgreSQL (Neon para producción)
- **ORM**: Drizzle
- **UI**: Tailwind CSS + Lucide Icons
- **API**: Neynar SDK v2

## Requisitos

- Node.js 20+
- pnpm (recomendado) o npm

## Setup

```bash
# Instalar dependencias
pnpm install

# Copiar variables de entorno
cp .env.example .env

# Editar .env con tus credenciales
# - NEYNAR_API_KEY: Obtener en https://neynar.com

# Configurar DATABASE_URL hacia una base PostgreSQL existente
pnpm db:migrate

# Iniciar desarrollo
pnpm dev
```

## Estructura

```
src/
├── app/                    # Next.js App Router
│   ├── (dashboard)/        # Rutas del dashboard
│   └── page.tsx            # Landing page
├── components/             # Componentes React
├── lib/
│   ├── db/                 # Drizzle schema y cliente
│   └── farcaster/          # Cliente Neynar
```

## Comandos

```bash
pnpm dev          # Desarrollo con Turbopack
pnpm build        # Build de producción
pnpm db:studio    # Abrir Drizzle Studio
pnpm db:migrate   # Aplicar migraciones de PostgreSQL
```

## Cuentas

La app soporta múltiples cuentas:
- **Personales**: Perfiles individuales
- **Empresas**: Cuentas de marca/empresa

Cada cuenta requiere un signer de Neynar para publicar.

## Migrar una copia de Turso

Aplica `npm run db:migrate` a una base PostgreSQL vacía. Para Neon, usa la URL
directa en `DRIZZLE_DB_URL` y la URL con pool en `DATABASE_URL` para la app y
las funciones de Netlify.

Con Python 3.12+ y `psql`, configura `PGHOST`, `PGPORT`, `PGDATABASE`,
`PGUSER` y, cuando corresponda, `PGSSLMODE` y `PGPASSFILE`. Importa la copia
con `python3 scripts/import-castor-sqlite.py /ruta/castor.db`. Conserva junto
al archivo su WAL si Turso lo exportó. El importador verifica la integridad
y los recuentos en una transacción, y requiere tablas de destino vacías.

Antes del corte, detén las escrituras y el publicador en el origen, toma la
exportación final y verifica las publicaciones pendientes o en curso contra
sus destinos. Tras el cambio, comprueba `/api/health` y el cron antes de dar
por concluida la migración.

Para E2E, crea una base de pruebas `castor_e2e` y ejecuta
`PLAYWRIGHT_E2E_DB_URL=postgresql://localhost:5432/castor_e2e npm run test:e2e`.
