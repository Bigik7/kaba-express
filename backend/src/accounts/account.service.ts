import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { JwtPayload } from '../auth/auth.types';
import { normalizeTogoPhone } from '../auth/phone';
import {
  ACCOUNT_REPOSITORY,
  AccountRepository,
  ClientProfile,
  CourierAvailability,
  CourierProfileView,
  CreateCourierInput,
  CreateZoneAdminInput,
  ProfilePatch,
  UpdateCourierInput,
  UpdateZoneAdminInput,
  ZoneAdminView,
} from './account.types';

@Injectable()
export class AccountService {
  constructor(@Inject(ACCOUNT_REPOSITORY) private readonly accounts: AccountRepository) {}

  async getMine(user: JwtPayload): Promise<ClientProfile> {
    const profile = await this.accounts.getProfile(user.sub);
    if (!profile) throw new NotFoundException('Profil introuvable');
    return profile;
  }

  async updateMine(user: JwtPayload, patch: ProfilePatch): Promise<ClientProfile> {
    if (user.role !== 'client' && user.role !== 'courier' && user.role !== 'zone_admin' && user.role !== 'super_admin') {
      throw new ForbiddenException('Profil non modifiable');
    }
    const updated = await this.accounts.updateProfile(user.sub, sanitizeProfile(patch));
    if (!updated) throw new NotFoundException('Profil introuvable');
    return updated;
  }

  async getMyCourier(user: JwtPayload): Promise<CourierProfileView> {
    if (user.role !== 'courier') {
      throw new ForbiddenException('Réservé aux livreurs');
    }
    const courier = await this.accounts.getCourier(user.sub);
    if (!courier) throw new NotFoundException('Profil livreur introuvable');
    return courier;
  }

  async updateMyCourier(user: JwtPayload, availability: CourierAvailability): Promise<CourierProfileView> {
    if (user.role !== 'courier') {
      throw new ForbiddenException('Réservé aux livreurs');
    }
    const courier = await this.accounts.updateCourierSelf(user.sub, availability);
    if (!courier) throw new NotFoundException('Profil livreur introuvable');
    return courier;
  }

  async listZoneAdmins(actor: JwtPayload): Promise<ZoneAdminView[]> {
    this.assertSuperAdmin(actor);
    return this.accounts.listZoneAdmins();
  }

  async createZoneAdmin(actor: JwtPayload, input: CreateZoneAdminInput): Promise<ZoneAdminView> {
    this.assertSuperAdmin(actor);
    const phone = normalizeTogoPhone(input.phone);
    if (!input.fullName?.trim() || !input.zoneId) {
      throw new BadRequestException('Nom, téléphone et zone sont requis');
    }
    try {
      return await this.accounts.createZoneAdmin({ ...input, phone, fullName: input.fullName.trim() });
    } catch (error) {
      throw mapAccountError(error);
    }
  }

  async updateZoneAdmin(actor: JwtPayload, userId: string, patch: UpdateZoneAdminInput): Promise<ZoneAdminView> {
    this.assertSuperAdmin(actor);
    const updated = await this.accounts.updateZoneAdmin(userId, patch);
    if (!updated) throw new NotFoundException('Admin de zone introuvable');
    return updated;
  }

  async listCouriers(actor: JwtPayload, zoneId?: string): Promise<CourierProfileView[]> {
    const scope = this.resolveZoneScope(actor, zoneId);
    return this.accounts.listCouriers(scope);
  }

  async createCourier(actor: JwtPayload, input: CreateCourierInput): Promise<CourierProfileView> {
    const phone = normalizeTogoPhone(input.phone);
    this.resolveZoneScope(actor, input.zoneId);
    if (!input.fullName?.trim()) throw new BadRequestException('Le nom est requis');
    if (input.employmentType !== 'employee' && input.employmentType !== 'freelance') {
      throw new BadRequestException('Type de livreur invalide');
    }
    try {
      return await this.accounts.createCourier({ ...input, phone, fullName: input.fullName.trim() });
    } catch (error) {
      throw mapAccountError(error);
    }
  }

  async updateCourier(actor: JwtPayload, userId: string, patch: UpdateCourierInput): Promise<CourierProfileView> {
    const current = await this.accounts.getCourier(userId);
    if (!current) throw new NotFoundException('Livreur introuvable');
    this.resolveZoneScope(actor, current.homeZoneId ?? undefined);
    if (patch.zoneId) this.resolveZoneScope(actor, patch.zoneId);
    const updated = await this.accounts.updateCourier(userId, patch);
    if (!updated) throw new NotFoundException('Livreur introuvable');
    return updated;
  }

  private assertSuperAdmin(actor: JwtPayload): void {
    if (actor.role !== 'super_admin') {
      throw new ForbiddenException('Réservé au Super Admin');
    }
  }

  /** Super Admin : zone optionnelle. Admin de zone : uniquement sa zone. */
  private resolveZoneScope(actor: JwtPayload, zoneId?: string): string | undefined {
    if (actor.role === 'super_admin') {
      return zoneId;
    }
    if (actor.role !== 'zone_admin') {
      throw new ForbiddenException('Réservé aux admins de zone');
    }
    if (!zoneId) {
      return actor.zoneIds[0];
    }
    if (!actor.zoneIds.includes(zoneId)) {
      throw new ForbiddenException('Accès limité à votre zone');
    }
    return zoneId;
  }
}

function sanitizeProfile(patch: ProfilePatch): ProfilePatch {
  if (patch.locale && patch.locale !== 'fr') {
    throw new BadRequestException('Seule la langue française est disponible pour le moment');
  }
  if (patch.accountKind && patch.accountKind !== 'individual' && patch.accountKind !== 'business') {
    throw new BadRequestException('Type de compte invalide');
  }
  return patch;
}

function mapAccountError(error: unknown): Error {
  const message = error instanceof Error ? error.message : '';
  if (message === 'PHONE_TAKEN') {
    return new ConflictException('Ce numéro est déjà utilisé');
  }
  if (message === 'ZONE_UNKNOWN') {
    return new BadRequestException('Zone inconnue');
  }
  return error instanceof Error ? error : new BadRequestException('Opération impossible');
}
