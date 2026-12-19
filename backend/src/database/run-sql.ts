import { readFileSync } from 'fs';
import { join } from 'path';
import { Pool } from 'pg';

async function main(): Promise<void> {
  const mode = process.argv[2];
  const url = process.env.DATABASE_URL;
  if (!url) {
    throw new Error('DATABASE_URL manquant');
  }
  if (mode !== 'migrate' && mode !== 'seed') {
    throw new Error('Usage : run-sql.ts migrate|seed');
  }

  const file =
    mode === 'seed' ? 'src/database/seed/seed.sql' : 'src/database/migrations/001_initial.sql';
  const sql = readFileSync(join(process.cwd(), file), 'utf8');
  const pool = new Pool({ connectionString: url });
  try {
    if (mode === 'migrate') {
      const existing = await pool.query<{ zones: string | null }>(
        `SELECT to_regclass('public.zones') AS zones`,
      );
      if (existing.rows[0]?.zones) {
        process.stdout.write('Schéma déjà présent, migration ignorée.\n');
        return;
      }
    }
    if (mode === 'seed') {
      const existing = await pool.query<{ found: boolean }>(
        `SELECT EXISTS(SELECT 1 FROM users WHERE phone = '+22890000001') AS found`,
      );
      if (existing.rows[0]?.found) {
        process.stdout.write('Seed déjà appliqué, ignoré.\n');
        return;
      }
    }
    await pool.query(sql);
    process.stdout.write(`${mode} terminé.\n`);
  } finally {
    await pool.end();
  }
}

void main().catch((error: unknown) => {
  const message = error instanceof Error ? error.message : String(error);
  process.stderr.write(`${message}\n`);
  process.exit(1);
});
