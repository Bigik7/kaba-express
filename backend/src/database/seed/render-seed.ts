import {
  LOME_CITY_ID,
  LOME_ZONES,
  SEED_MOTO,
  SEED_USERS,
  UserSeed,
  ZoneSeed,
  pointWkt,
  ringToMultipolygonWkt,
  zoneByCode,
} from '../../zones/lome-zones';

function sqlString(value: string): string {
  return `'${value.replace(/'/g, "''")}'`;
}

function sqlArray(values: string[]): string {
  return `ARRAY[${values.map(sqlString).join(', ')}]::text[]`;
}

/** SQL de seed déterministe, aligné sur le catalogue TypeScript. */
export function renderSeedSql(): string {
  const lines: string[] = [];
  lines.push('-- Seed de développement — 5 zones du Grand Lomé.');
  lines.push('-- Généré par src/database/seed/render-seed.ts. Ne pas éditer à la main.');
  lines.push('BEGIN;');
  lines.push('');
  lines.push(
    `INSERT INTO cities (id, name, country) VALUES (${sqlString(LOME_CITY_ID)}, 'Lomé', 'TG') ON CONFLICT (id) DO NOTHING;`,
  );
  lines.push('');

  const zoneValues = LOME_ZONES.map((zone: ZoneSeed) => {
    return `(
  ${sqlString(zone.id)},
  ${sqlString(LOME_CITY_ID)},
  ${sqlString(zone.code)},
  ${sqlString(zone.name)},
  ST_GeogFromText(${sqlString(ringToMultipolygonWkt(zone.ring))}),
  'active',
  ${sqlString(zone.hubName)},
  ST_GeogFromText(${sqlString(pointWkt(zone.hub))}),
  DATE '2026-01-01',
  ${zone.priority},
  ${sqlArray(zone.neighborhoods)}
)`;
  }).join(',\n');

  lines.push(`INSERT INTO zones (
  id, city_id, code, name, area, status, hub_name, hub_location, valid_from, priority, neighborhoods
) VALUES
${zoneValues}
ON CONFLICT (id) DO NOTHING;`);
  lines.push('');

  const userValues = SEED_USERS.map((user: UserSeed) => {
    return `(${sqlString(user.id)}, ${sqlString(user.phone)}, ${sqlString(user.fullName)}, '${user.role}', 'active', 'fr')`;
  }).join(',\n');
  lines.push(`INSERT INTO users (id, phone, full_name, role, status, locale) VALUES
${userValues}
ON CONFLICT (id) DO NOTHING;`);
  lines.push('');

  const adminValues = SEED_USERS.filter((user: UserSeed) => user.role === 'zone_admin')
    .map((user: UserSeed) => {
      const zone = zoneByCode(user.zoneCodes[0] ?? '');
      return `(${sqlString(zone.id)}, ${sqlString(user.id)}, true, ${sqlString(SEED_USERS[0]?.id ?? '')}, now())`;
    })
    .join(',\n');
  lines.push(`INSERT INTO zone_admins (zone_id, user_id, is_primary, assigned_by, assigned_at) VALUES
${adminValues}
ON CONFLICT (zone_id, user_id) DO NOTHING;`);
  lines.push('');

  const courierRows = SEED_USERS.filter((user: UserSeed) => user.role === 'courier')
    .map((user: UserSeed) => {
      const zone = zoneByCode(user.zoneCodes[0] ?? '');
      const employment = user.employmentType ?? 'freelance';
      const employeeNo = user.employeeNo ? sqlString(user.employeeNo) : 'NULL';
      const salary = employment === 'employee' ? '85000' : 'NULL';
      const commission = employment === 'freelance' ? '75.00' : 'NULL';
      const contract = employment === 'employee' ? "'CDI'" : 'NULL';
      const personal = employment === 'freelance' ? 'true' : 'false';
      return `(${sqlString(user.id)}, '${employment}', ${employeeNo}, ${contract}, ${salary}, ${commission}, ${sqlString(zone.id)}, ${sqlString(zone.id)}, 'approved', 'off_duty', 4.80, ${personal})`;
    })
    .join(',\n');
  lines.push(`INSERT INTO couriers (
  user_id, employment_type, employee_no, contract_type, base_salary_xof, commission_rate,
  home_zone_id, current_zone_id, kyc_status, availability, rating_avg, personal_vehicle
) VALUES
${courierRows}
ON CONFLICT (user_id) DO NOTHING;`);
  lines.push('');

  const motoZone = zoneByCode(SEED_MOTO.zoneCode);
  lines.push(`INSERT INTO vehicles (
  id, plate, type, model, owner, odometer_km, status, zone_id
) VALUES (
  ${sqlString(SEED_MOTO.id)},
  ${sqlString(SEED_MOTO.plate)},
  'moto',
  ${sqlString(SEED_MOTO.model)},
  'company',
  ${SEED_MOTO.odometerKm},
  'active',
  ${sqlString(motoZone.id)}
) ON CONFLICT (id) DO NOTHING;`);
  lines.push('');
  lines.push(`INSERT INTO vehicle_assignments (
  id, vehicle_id, courier_id, start_at, km_start
) VALUES (
  ${sqlString(SEED_MOTO.assignmentId)},
  ${sqlString(SEED_MOTO.id)},
  ${sqlString(SEED_MOTO.courierId)},
  TIMESTAMPTZ '2026-12-01 07:00:00+00',
  ${SEED_MOTO.odometerKm}
) ON CONFLICT (id) DO NOTHING;`);
  lines.push('');

  const policies = LOME_ZONES.flatMap((zone: ZoneSeed, index: number) => {
    const employeeId = `55555555-5555-4555-8555-${String(index * 2 + 1).padStart(12, '0')}`;
    const freelanceId = `55555555-5555-4555-8555-${String(index * 2 + 2).padStart(12, '0')}`;
    return [
      `(${sqlString(employeeId)}, ${sqlString(zone.id)}, NULL, 'return_home', NULL, NULL, 'employee')`,
      `(${sqlString(freelanceId)}, ${sqlString(zone.id)}, NULL, 'take_in_dropoff_zone', 2, 45, 'freelance')`,
    ];
  }).join(',\n');
  lines.push(`INSERT INTO inter_zone_policies (
  id, from_zone_id, to_zone_id, after_dropoff_mode, max_jobs_outside, max_minutes_outside, applies_to
) VALUES
${policies}
ON CONFLICT (id) DO NOTHING;`);
  lines.push('');
  lines.push('COMMIT;');
  lines.push('');
  return lines.join('\n');
}
