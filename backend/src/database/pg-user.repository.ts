import { randomUUID } from 'crypto';
import { Pool } from 'pg';
import { AuthUser, UserRepository, UserRole } from '../auth/auth.types';

interface UserRow {
  id: string;
  phone: string;
  full_name: string | null;
  role: UserRole;
  zone_ids: string[] | null;
}

export class PgUserRepository implements UserRepository {
  constructor(private readonly pool: Pool) {}

  async findByPhone(phone: string): Promise<AuthUser | null> {
    const result = await this.pool.query<UserRow>(
      `SELECT u.id, u.phone, u.full_name, u.role,
              (
                SELECT COALESCE(array_agg(s.zone_id), '{}')
                FROM (
                  SELECT za.zone_id
                  FROM zone_admins za
                  WHERE za.user_id = u.id
                  UNION
                  SELECT c.home_zone_id
                  FROM couriers c
                  WHERE c.user_id = u.id AND c.home_zone_id IS NOT NULL
                ) s
              ) AS zone_ids
       FROM users u
       WHERE u.phone = $1 AND u.status = 'active'`,
      [phone],
    );
    const row = result.rows[0];
    return row ? mapUser(row) : null;
  }

  async findById(id: string): Promise<AuthUser | null> {
    const result = await this.pool.query<UserRow>(
      `SELECT u.id, u.phone, u.full_name, u.role,
              (
                SELECT COALESCE(array_agg(s.zone_id), '{}')
                FROM (
                  SELECT za.zone_id FROM zone_admins za WHERE za.user_id = u.id
                  UNION
                  SELECT c.home_zone_id FROM couriers c
                  WHERE c.user_id = u.id AND c.home_zone_id IS NOT NULL
                ) s
              ) AS zone_ids
       FROM users u
       WHERE u.id = $1 AND u.status = 'active'`,
      [id],
    );
    const row = result.rows[0];
    return row ? mapUser(row) : null;
  }

  async createClient(phone: string): Promise<AuthUser> {
    const existing = await this.findByPhone(phone);
    if (existing) {
      return existing;
    }
    const id = randomUUID();
    await this.pool.query(
      `INSERT INTO users (id, phone, role, status, locale) VALUES ($1, $2, 'client', 'active', 'fr')`,
      [id, phone],
    );
    return { id, phone, fullName: null, role: 'client', zoneIds: [] };
  }
}

function mapUser(row: UserRow): AuthUser {
  return {
    id: row.id,
    phone: row.phone,
    fullName: row.full_name,
    role: row.role,
    zoneIds: row.zone_ids ?? [],
  };
}
