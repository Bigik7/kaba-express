export type UserRole = 'client' | 'courier' | 'zone_admin' | 'super_admin';

export interface AuthUser {
  id: string;
  phone: string;
  fullName: string | null;
  role: UserRole;
  zoneIds: string[];
}

export interface JwtPayload {
  sub: string;
  phone: string;
  role: UserRole;
  zoneIds: string[];
}

export interface UserRepository {
  findByPhone(phone: string): Promise<AuthUser | null>;
  findById(id: string): Promise<AuthUser | null>;
  createClient(phone: string): Promise<AuthUser>;
}

export const USER_REPOSITORY = Symbol('USER_REPOSITORY');
