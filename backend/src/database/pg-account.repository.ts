import { randomUUID } from 'crypto';
import { Pool } from 'pg';
import {
  AccountRepository,
  ClientProfile,
  CourierAvailability,
  CourierProfileView,
  CreateCourierInput,
  CreateZoneAdminInput,
  NotificationPreferences,
  ProfilePatch,
  UpdateCourierInput,
  UpdateZoneAdminInput,
  ZoneAdminView,
  defaultPreferences,
} from '../accounts/account.types';
import { UserRole } from '../auth/auth.types';

export class PgAccountRepository implements AccountRepository {
  constructor(private readonly pool: Pool) {}

  async getProfile(userId: string): Promise<ClientProfile | null> {
    const result = await this.pool.query<ProfileRow>(
      `SELECT id, phone, full_name, email, role, locale, account_kind, legal_name, address, landmark, preferences
       FROM users WHERE id = $1`,
      [userId],
    );
    const row = result.rows[0];
    if (!row) return null;
    const zones = await this.zoneIds(userId);
    return mapProfile(row, zones);
  }

  async updateProfile(userId: string, patch: ProfilePatch): Promise<ClientProfile | null> {
    const current = await this.getProfile(userId);
    if (!current) return null;
    const next = {
      ...current,
      ...patch,
      preferences: { ...current.preferences, ...patch.preferences },
    };
    await this.pool.query(
      `UPDATE users SET full_name = $2, email = $3, locale = $4, account_kind = $5,
         legal_name = $6, address = $7, landmark = $8, preferences = $9::jsonb
       WHERE id = $1`,
      [
        userId,
        next.fullName,
        next.email,
        next.locale,
        next.accountKind,
        next.legalName,
        next.address,
        next.landmark,
        JSON.stringify(next.preferences),
      ],
    );
    return this.getProfile(userId);
  }

  async getCourier(userId: string): Promise<CourierProfileView | null> {
    const result = await this.pool.query<CourierRow>(courierSql('c.user_id = $1'), [userId]);
    const row = result.rows[0];
    return row ? mapCourier(row) : null;
  }

  async updateCourierSelf(userId: string, availability: CourierAvailability): Promise<CourierProfileView | null> {
    await this.pool.query(`UPDATE couriers SET availability = $2 WHERE user_id = $1`, [userId, availability]);
    return this.getCourier(userId);
  }

  async listZoneAdmins(): Promise<ZoneAdminView[]> {
    const result = await this.pool.query<ZoneAdminRow>(
      `SELECT u.id, u.phone, u.full_name, z.id AS zone_id, z.code AS zone_code, z.name AS zone_name, za.is_primary
       FROM zone_admins za
       JOIN users u ON u.id = za.user_id
       JOIN zones z ON z.id = za.zone_id
       ORDER BY z.code`,
    );
    return result.rows.map((row) => ({
      id: row.id,
      phone: row.phone,
      fullName: row.full_name,
      zoneId: row.zone_id,
      zoneCode: row.zone_code,
      zoneName: row.zone_name,
      isPrimary: row.is_primary,
    }));
  }

  async createZoneAdmin(input: CreateZoneAdminInput): Promise<ZoneAdminView> {
    const id = randomUUID();
    await this.pool.query(
      `INSERT INTO users (id, phone, full_name, role, status, locale) VALUES ($1, $2, $3, 'zone_admin', 'active', 'fr')`,
      [id, input.phone, input.fullName],
    );
    await this.pool.query(
      `INSERT INTO zone_admins (zone_id, user_id, is_primary) VALUES ($1, $2, $3)`,
      [input.zoneId, id, input.isPrimary ?? true],
    );
    const list = await this.listZoneAdmins();
    const created = list.find((item) => item.id === id);
    if (!created) throw new Error('ZONE_UNKNOWN');
    return created;
  }

  async updateZoneAdmin(userId: string, patch: UpdateZoneAdminInput): Promise<ZoneAdminView | null> {
    if (patch.fullName != null) {
      await this.pool.query(`UPDATE users SET full_name = $2 WHERE id = $1`, [userId, patch.fullName]);
    }
    if (patch.zoneId) {
      await this.pool.query(`UPDATE zone_admins SET zone_id = $2 WHERE user_id = $1`, [userId, patch.zoneId]);
    }
    if (patch.isPrimary != null) {
      await this.pool.query(`UPDATE zone_admins SET is_primary = $2 WHERE user_id = $1`, [userId, patch.isPrimary]);
    }
    const list = await this.listZoneAdmins();
    return list.find((item) => item.id === userId) ?? null;
  }

  async listCouriers(zoneId?: string): Promise<CourierProfileView[]> {
    const sql = zoneId ? courierSql('c.home_zone_id = $1') : courierSql('TRUE');
    const result = await this.pool.query<CourierRow>(sql, zoneId ? [zoneId] : []);
    return result.rows.map(mapCourier);
  }

  async createCourier(input: CreateCourierInput): Promise<CourierProfileView> {
    const id = randomUUID();
    await this.pool.query(
      `INSERT INTO users (id, phone, full_name, role, status, locale) VALUES ($1, $2, $3, 'courier', 'active', 'fr')`,
      [id, input.phone, input.fullName],
    );
    await this.pool.query(
      `INSERT INTO couriers (user_id, employment_type, employee_no, contract_type, home_zone_id, current_zone_id, kyc_status, availability, personal_vehicle)
       VALUES ($1, $2, $3, $4, $5, $5, 'approved', 'off_duty', $6)`,
      [
        id,
        input.employmentType,
        input.employeeNo ?? null,
        input.contractType ?? (input.employmentType === 'employee' ? 'CDI' : null),
        input.zoneId,
        input.employmentType === 'freelance',
      ],
    );
    const created = await this.getCourier(id);
    if (!created) throw new Error('ZONE_UNKNOWN');
    return created;
  }

  async updateCourier(userId: string, patch: UpdateCourierInput): Promise<CourierProfileView | null> {
    if (patch.fullName != null) {
      await this.pool.query(`UPDATE users SET full_name = $2 WHERE id = $1`, [userId, patch.fullName]);
    }
    const sets: string[] = [];
    const values: unknown[] = [userId];
    const add = (column: string, value: unknown) => {
      values.push(value);
      sets.push(`${column} = $${values.length}`);
    };
    if (patch.zoneId) {
      add('home_zone_id', patch.zoneId);
      add('current_zone_id', patch.zoneId);
    }
    if (patch.employmentType) add('employment_type', patch.employmentType);
    if (patch.availability) add('availability', patch.availability);
    if (patch.employeeNo !== undefined) add('employee_no', patch.employeeNo);
    if (patch.contractType !== undefined) add('contract_type', patch.contractType);
    if (sets.length > 0) {
      await this.pool.query(`UPDATE couriers SET ${sets.join(', ')} WHERE user_id = $1`, values);
    }
    return this.getCourier(userId);
  }

  private async zoneIds(userId: string): Promise<string[]> {
    const result = await this.pool.query<{ zone_id: string }>(
      `SELECT zone_id FROM zone_admins WHERE user_id = $1
       UNION
       SELECT home_zone_id FROM couriers WHERE user_id = $1 AND home_zone_id IS NOT NULL`,
      [userId],
    );
    return result.rows.map((row) => row.zone_id);
  }
}

function courierSql(where: string): string {
  return `SELECT u.id, u.phone, u.full_name, c.employment_type, c.employee_no, c.contract_type, c.availability,
            c.home_zone_id, z.code AS zone_code, z.name AS zone_name, c.personal_vehicle, v.plate, v.model
     FROM couriers c
     JOIN users u ON u.id = c.user_id
     LEFT JOIN zones z ON z.id = c.home_zone_id
     LEFT JOIN vehicle_assignments va ON va.courier_id = c.user_id AND va.end_at IS NULL
     LEFT JOIN vehicles v ON v.id = va.vehicle_id
     WHERE ${where}`;
}

interface ProfileRow {
  id: string;
  phone: string;
  full_name: string | null;
  email: string | null;
  role: UserRole;
  locale: string;
  account_kind: 'individual' | 'business';
  legal_name: string | null;
  address: string | null;
  landmark: string | null;
  preferences: NotificationPreferences | null;
}

interface CourierRow {
  id: string;
  phone: string;
  full_name: string | null;
  employment_type: 'employee' | 'freelance';
  employee_no: string | null;
  contract_type: string | null;
  availability: CourierAvailability;
  home_zone_id: string | null;
  zone_code: string | null;
  zone_name: string | null;
  personal_vehicle: boolean;
  plate: string | null;
  model: string | null;
}

interface ZoneAdminRow {
  id: string;
  phone: string;
  full_name: string | null;
  zone_id: string;
  zone_code: string;
  zone_name: string;
  is_primary: boolean;
}

function mapProfile(row: ProfileRow, zoneIds: string[]): ClientProfile {
  return {
    id: row.id,
    phone: row.phone,
    fullName: row.full_name,
    email: row.email,
    role: row.role,
    zoneIds,
    locale: row.locale,
    accountKind: row.account_kind,
    legalName: row.legal_name,
    address: row.address,
    landmark: row.landmark,
    preferences: row.preferences ?? defaultPreferences(),
  };
}

function mapCourier(row: CourierRow): CourierProfileView {
  return {
    id: row.id,
    phone: row.phone,
    fullName: row.full_name,
    employmentType: row.employment_type,
    employeeNo: row.employee_no,
    contractType: row.contract_type,
    availability: row.availability,
    homeZoneId: row.home_zone_id,
    homeZoneCode: row.zone_code,
    homeZoneName: row.zone_name,
    plate: row.plate,
    vehicleModel: row.model,
    personalVehicle: row.personal_vehicle,
  };
}
