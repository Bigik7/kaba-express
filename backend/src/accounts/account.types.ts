import { UserRole } from '../auth/auth.types';

export type AccountKind = 'individual' | 'business';
export type EmploymentType = 'employee' | 'freelance';
export type CourierAvailability = 'off_duty' | 'available' | 'on_mission' | 'pause';

export interface NotificationPreferences {
  sms: boolean;
  whatsapp: boolean;
  promos: boolean;
}

export interface ClientProfile {
  id: string;
  phone: string;
  fullName: string | null;
  email: string | null;
  role: UserRole;
  zoneIds: string[];
  locale: string;
  accountKind: AccountKind;
  legalName: string | null;
  address: string | null;
  landmark: string | null;
  preferences: NotificationPreferences;
}

export interface ProfilePatch {
  fullName?: string | null;
  email?: string | null;
  locale?: string;
  accountKind?: AccountKind;
  legalName?: string | null;
  address?: string | null;
  landmark?: string | null;
  preferences?: Partial<NotificationPreferences>;
}

export interface CourierProfileView {
  id: string;
  phone: string;
  fullName: string | null;
  employmentType: EmploymentType;
  employeeNo: string | null;
  contractType: string | null;
  availability: CourierAvailability;
  homeZoneId: string | null;
  homeZoneCode: string | null;
  homeZoneName: string | null;
  plate: string | null;
  vehicleModel: string | null;
  personalVehicle: boolean;
}

export interface ZoneAdminView {
  id: string;
  phone: string;
  fullName: string | null;
  zoneId: string;
  zoneCode: string;
  zoneName: string;
  isPrimary: boolean;
}

export interface CreateZoneAdminInput {
  phone: string;
  fullName: string;
  zoneId: string;
  isPrimary?: boolean;
}

export interface UpdateZoneAdminInput {
  fullName?: string;
  zoneId?: string;
  isPrimary?: boolean;
}

export interface CreateCourierInput {
  phone: string;
  fullName: string;
  zoneId: string;
  employmentType: EmploymentType;
  employeeNo?: string;
  contractType?: string;
  plate?: string;
  vehicleModel?: string;
}

export interface UpdateCourierInput {
  fullName?: string;
  zoneId?: string;
  employmentType?: EmploymentType;
  availability?: CourierAvailability;
  employeeNo?: string | null;
  contractType?: string | null;
  plate?: string | null;
  vehicleModel?: string | null;
}

export const ACCOUNT_REPOSITORY = Symbol('ACCOUNT_REPOSITORY');

export interface AccountRepository {
  getProfile(userId: string): Promise<ClientProfile | null>;
  updateProfile(userId: string, patch: ProfilePatch): Promise<ClientProfile | null>;
  getCourier(userId: string): Promise<CourierProfileView | null>;
  updateCourierSelf(userId: string, availability: CourierAvailability): Promise<CourierProfileView | null>;
  listZoneAdmins(): Promise<ZoneAdminView[]>;
  createZoneAdmin(input: CreateZoneAdminInput): Promise<ZoneAdminView>;
  updateZoneAdmin(userId: string, patch: UpdateZoneAdminInput): Promise<ZoneAdminView | null>;
  listCouriers(zoneId?: string): Promise<CourierProfileView[]>;
  createCourier(input: CreateCourierInput): Promise<CourierProfileView>;
  updateCourier(userId: string, patch: UpdateCourierInput): Promise<CourierProfileView | null>;
}

export const defaultPreferences = (): NotificationPreferences => ({
  sms: true,
  whatsapp: true,
  promos: false,
});
