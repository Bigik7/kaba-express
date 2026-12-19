import { randomUUID } from 'crypto';
import { AuthUser, UserRepository } from '../auth/auth.types';
import { LOME_ZONES, SEED_MOTO, SEED_USERS, zoneByCode } from '../zones/lome-zones';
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
} from './account.types';

interface StoredUser {
  id: string;
  phone: string;
  fullName: string | null;
  email: string | null;
  role: AuthUser['role'];
  zoneIds: string[];
  locale: string;
  accountKind: 'individual' | 'business';
  legalName: string | null;
  address: string | null;
  landmark: string | null;
  preferences: NotificationPreferences;
  employmentType?: 'employee' | 'freelance';
  employeeNo?: string | null;
  contractType?: string | null;
  availability?: CourierAvailability;
  plate?: string | null;
  vehicleModel?: string | null;
  personalVehicle?: boolean;
  primaryZone?: boolean;
}

export class InMemoryDirectory implements UserRepository, AccountRepository {
  private readonly users = new Map<string, StoredUser>();

  constructor() {
    for (const seed of SEED_USERS) {
      const zoneIds = seed.zoneCodes.map((code) => zoneByCode(code).id);
      const stored: StoredUser = {
        id: seed.id,
        phone: seed.phone,
        fullName: seed.fullName,
        email: null,
        role: seed.role,
        zoneIds,
        locale: 'fr',
        accountKind: 'individual',
        legalName: null,
        address: null,
        landmark: null,
        preferences: defaultPreferences(),
        employmentType: seed.employmentType,
        employeeNo: seed.employeeNo ?? null,
        contractType: seed.employmentType === 'employee' ? 'CDI' : null,
        availability: seed.role === 'courier' ? 'off_duty' : undefined,
        personalVehicle: seed.employmentType === 'freelance',
        primaryZone: seed.role === 'zone_admin',
      };
      if (seed.id === SEED_MOTO.courierId) {
        stored.plate = SEED_MOTO.plate;
        stored.vehicleModel = SEED_MOTO.model;
        stored.personalVehicle = false;
      }
      this.users.set(stored.phone, stored);
    }
  }

  async findByPhone(phone: string): Promise<AuthUser | null> {
    const user = this.users.get(phone);
    return user ? toAuth(user) : null;
  }

  async findById(id: string): Promise<AuthUser | null> {
    const user = this.byId(id);
    return user ? toAuth(user) : null;
  }

  async createClient(phone: string): Promise<AuthUser> {
    const existing = this.users.get(phone);
    if (existing) {
      return toAuth(existing);
    }
    const created = blank(randomUUID(), phone, 'client');
    this.users.set(phone, created);
    return toAuth(created);
  }

  async getProfile(userId: string): Promise<ClientProfile | null> {
    const user = this.byId(userId);
    return user ? toProfile(user) : null;
  }

  async updateProfile(userId: string, patch: ProfilePatch): Promise<ClientProfile | null> {
    const user = this.byId(userId);
    if (!user) return null;
    applyProfile(user, patch);
    return toProfile(user);
  }

  async getCourier(userId: string): Promise<CourierProfileView | null> {
    const user = this.byId(userId);
    if (!user || user.role !== 'courier') return null;
    return toCourier(user);
  }

  async updateCourierSelf(userId: string, availability: CourierAvailability): Promise<CourierProfileView | null> {
    const user = this.byId(userId);
    if (!user || user.role !== 'courier') return null;
    user.availability = availability;
    return toCourier(user);
  }

  async listZoneAdmins(): Promise<ZoneAdminView[]> {
    return [...this.users.values()].filter((user) => user.role === 'zone_admin').map(toZoneAdmin);
  }

  async createZoneAdmin(input: CreateZoneAdminInput): Promise<ZoneAdminView> {
    const zone = zoneById(input.zoneId);
    const existing = this.users.get(input.phone);
    if (existing && existing.role !== 'zone_admin' && existing.role !== 'client') {
      throw new Error('PHONE_TAKEN');
    }
    const user = existing ?? blank(randomUUID(), input.phone, 'zone_admin');
    user.role = 'zone_admin';
    user.fullName = input.fullName;
    user.zoneIds = [zone.id];
    user.primaryZone = input.isPrimary ?? true;
    this.users.set(user.phone, user);
    return toZoneAdmin(user);
  }

  async updateZoneAdmin(userId: string, patch: UpdateZoneAdminInput): Promise<ZoneAdminView | null> {
    const user = this.byId(userId);
    if (!user || user.role !== 'zone_admin') return null;
    if (patch.fullName != null) user.fullName = patch.fullName;
    if (patch.zoneId) user.zoneIds = [zoneById(patch.zoneId).id];
    if (patch.isPrimary != null) user.primaryZone = patch.isPrimary;
    return toZoneAdmin(user);
  }

  async listCouriers(zoneId?: string): Promise<CourierProfileView[]> {
    return [...this.users.values()]
      .filter((user) => user.role === 'courier' && (zoneId == null || user.zoneIds.includes(zoneId)))
      .map(toCourier);
  }

  async createCourier(input: CreateCourierInput): Promise<CourierProfileView> {
    const zone = zoneById(input.zoneId);
    if (this.users.has(input.phone)) {
      throw new Error('PHONE_TAKEN');
    }
    const user = blank(randomUUID(), input.phone, 'courier');
    user.fullName = input.fullName;
    user.zoneIds = [zone.id];
    user.employmentType = input.employmentType;
    user.employeeNo = input.employeeNo ?? null;
    user.contractType = input.contractType ?? (input.employmentType === 'employee' ? 'CDI' : null);
    user.availability = 'off_duty';
    user.plate = input.plate ?? null;
    user.vehicleModel = input.vehicleModel ?? null;
    user.personalVehicle = input.employmentType === 'freelance';
    this.users.set(user.phone, user);
    return toCourier(user);
  }

  async updateCourier(userId: string, patch: UpdateCourierInput): Promise<CourierProfileView | null> {
    const user = this.byId(userId);
    if (!user || user.role !== 'courier') return null;
    if (patch.fullName != null) user.fullName = patch.fullName;
    if (patch.zoneId) user.zoneIds = [zoneById(patch.zoneId).id];
    if (patch.employmentType) {
      user.employmentType = patch.employmentType;
      user.personalVehicle = patch.employmentType === 'freelance';
    }
    if (patch.availability) user.availability = patch.availability;
    if (patch.employeeNo !== undefined) user.employeeNo = patch.employeeNo;
    if (patch.contractType !== undefined) user.contractType = patch.contractType;
    if (patch.plate !== undefined) user.plate = patch.plate;
    if (patch.vehicleModel !== undefined) user.vehicleModel = patch.vehicleModel;
    return toCourier(user);
  }

  private byId(id: string): StoredUser | undefined {
    return [...this.users.values()].find((user) => user.id === id);
  }
}

function blank(id: string, phone: string, role: AuthUser['role']): StoredUser {
  return {
    id,
    phone,
    fullName: null,
    email: null,
    role,
    zoneIds: [],
    locale: 'fr',
    accountKind: 'individual',
    legalName: null,
    address: null,
    landmark: null,
    preferences: defaultPreferences(),
  };
}

function applyProfile(user: StoredUser, patch: ProfilePatch): void {
  if (patch.fullName !== undefined) user.fullName = patch.fullName;
  if (patch.email !== undefined) user.email = patch.email;
  if (patch.locale) user.locale = patch.locale;
  if (patch.accountKind) user.accountKind = patch.accountKind;
  if (patch.legalName !== undefined) user.legalName = patch.legalName;
  if (patch.address !== undefined) user.address = patch.address;
  if (patch.landmark !== undefined) user.landmark = patch.landmark;
  if (patch.preferences) user.preferences = { ...user.preferences, ...patch.preferences };
}

function toAuth(user: StoredUser): AuthUser {
  return {
    id: user.id,
    phone: user.phone,
    fullName: user.fullName,
    role: user.role,
    zoneIds: [...user.zoneIds],
  };
}

function toProfile(user: StoredUser): ClientProfile {
  return {
    ...toAuth(user),
    email: user.email,
    locale: user.locale,
    accountKind: user.accountKind,
    legalName: user.legalName,
    address: user.address,
    landmark: user.landmark,
    preferences: { ...user.preferences },
  };
}

function toCourier(user: StoredUser): CourierProfileView {
  const zoneId = user.zoneIds[0] ?? null;
  const zone = zoneId ? findZone(zoneId) : undefined;
  return {
    id: user.id,
    phone: user.phone,
    fullName: user.fullName,
    employmentType: user.employmentType ?? 'freelance',
    employeeNo: user.employeeNo ?? null,
    contractType: user.contractType ?? null,
    availability: user.availability ?? 'off_duty',
    homeZoneId: zoneId,
    homeZoneCode: zone?.code ?? null,
    homeZoneName: zone?.name ?? null,
    plate: user.plate ?? null,
    vehicleModel: user.vehicleModel ?? null,
    personalVehicle: user.personalVehicle ?? user.employmentType === 'freelance',
  };
}

function toZoneAdmin(user: StoredUser): ZoneAdminView {
  const zoneId = user.zoneIds[0] ?? '';
  const zone = findZone(zoneId);
  return {
    id: user.id,
    phone: user.phone,
    fullName: user.fullName,
    zoneId,
    zoneCode: zone?.code ?? '',
    zoneName: zone?.name ?? '',
    isPrimary: user.primaryZone ?? true,
  };
}

function findZone(id: string) {
  return LOME_ZONES.find((zone) => zone.id === id);
}

function zoneById(id: string) {
  const zone = findZone(id);
  if (!zone) {
    throw new Error('ZONE_UNKNOWN');
  }
  return zone;
}
