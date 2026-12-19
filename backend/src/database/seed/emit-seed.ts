import { writeFileSync } from 'fs';
import { join } from 'path';
import { renderSeedSql } from './render-seed';

const target = join(process.cwd(), 'src/database/seed/seed.sql');
writeFileSync(target, renderSeedSql(), 'utf8');
process.stdout.write(`Seed écrit : ${target}\n`);
