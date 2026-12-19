import { readFileSync } from 'fs';
import { join } from 'path';
import { renderSeedSql } from '../src/database/seed/render-seed';
import { LOME_ZONES } from '../src/zones/lome-zones';

const root = join(__dirname, '..');

describe('schéma PostgreSQL', () => {
  const sql = readFileSync(join(root, 'src/database/migrations/001_initial.sql'), 'utf8');

  const tables = [
    'cities',
    'zones',
    'zone_admins',
    'users',
    'couriers',
    'vehicles',
    'motorbikes',
    'orders',
    'inter_zone_policies',
    'courier_loans',
    'missions',
    'gps_positions',
    'payments',
    'pricing_rules',
  ];

  it.each(tables)('déclare %s', (table) => {
    expect(sql).toContain(table);
  });

  it('stocke les zones en MultiPolygon 4326 avec un index GiST et ST_Contains', () => {
    expect(sql).toContain('geography(MultiPolygon, 4326)');
    expect(sql).toContain('USING GIST (area)');
    expect(sql).toContain('ST_Contains');
    expect(sql).toContain('z.area::geometry');
    expect(sql).toContain('ST_SetSRID(ST_MakePoint(lng, lat), 4326)');
    expect(sql).toContain("'super_admin'");
    expect(sql).toContain("'zone_admin'");
    expect(sql).toContain("'employee'");
    expect(sql).toContain("'freelance'");
    expect(sql).toContain("'return_home'");
    expect(sql).toContain("'take_in_dropoff_zone'");
  });
});

describe('seed Grand Lomé', () => {
  const seed = readFileSync(join(root, 'src/database/seed/seed.sql'), 'utf8');

  it('reste synchronisé avec le catalogue TypeScript', () => {
    expect(seed).toBe(renderSeedSql());
  });

  it('contient les 5 zones, le Super Admin et les admins de zone', () => {
    for (const zone of LOME_ZONES) {
      expect(seed).toContain(zone.code);
      expect(seed).toContain(zone.name);
    }
    expect(seed).toContain('+22890000001');
    expect(seed).toContain('+22890000012');
    expect(seed).toContain('Hub Tokoin Casablanca');
    expect(seed).toContain('TG 4521 AB');
  });
});
