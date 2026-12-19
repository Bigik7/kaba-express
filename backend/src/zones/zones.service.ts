import {
  BadRequestException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { JwtPayload } from '../auth/auth.types';
import { NewZone, ZONE_REPOSITORY, ZoneRecord, ZoneRepository } from './zone.repository';

@Injectable()
export class ZonesService {
  constructor(@Inject(ZONE_REPOSITORY) private readonly zones: ZoneRepository) {}

  async list(user: JwtPayload): Promise<ZoneRecord[]> {
    const all = await this.zones.list();
    if (user.role === 'super_admin') {
      return all;
    }
    if (user.role === 'zone_admin') {
      return all.filter((zone) => user.zoneIds.includes(zone.id));
    }
    return all.filter((zone) => zone.status === 'active');
  }

  async get(user: JwtPayload, id: string): Promise<ZoneRecord> {
    const zone = await this.zones.findById(id);
    if (!zone) {
      throw new NotFoundException('Zone introuvable');
    }
    this.assertCanRead(user, zone.id);
    return zone;
  }

  async findContaining(lat: number, lng: number): Promise<ZoneRecord | null> {
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
      throw new BadRequestException('lat et lng sont requis');
    }
    return this.zones.findContaining(lat, lng);
  }

  async create(user: JwtPayload, input: NewZone): Promise<ZoneRecord> {
    this.assertSuperAdmin(user);
    this.assertPolygon(input.polygon);
    if (!input.code?.trim() || !input.name?.trim()) {
      throw new BadRequestException('code et name sont requis');
    }
    return this.zones.create(input);
  }

  async update(user: JwtPayload, id: string, patch: Partial<NewZone>): Promise<ZoneRecord> {
    this.assertSuperAdmin(user);
    if (patch.polygon) {
      this.assertPolygon(patch.polygon);
    }
    const updated = await this.zones.update(id, patch);
    if (!updated) {
      throw new NotFoundException('Zone introuvable');
    }
    return updated;
  }

  /** Squelette d'équipe : le garde a déjà cloisonné zone_id. */
  async teamSkeleton(zoneId: string): Promise<{ zoneId: string; couriers: [] }> {
    const zone = await this.zones.findById(zoneId);
    if (!zone) {
      throw new NotFoundException('Zone introuvable');
    }
    return { zoneId: zone.id, couriers: [] };
  }

  private assertCanRead(user: JwtPayload, zoneId: string): void {
    if (user.role === 'super_admin' || user.role === 'client' || user.role === 'courier') {
      return;
    }
    if (user.role === 'zone_admin' && user.zoneIds.includes(zoneId)) {
      return;
    }
    throw new ForbiddenException('Accès limité à votre zone');
  }

  private assertSuperAdmin(user: JwtPayload): void {
    if (user.role !== 'super_admin') {
      throw new ForbiddenException('Réservé au Super Admin');
    }
  }

  private assertPolygon(polygon: NewZone['polygon'] | undefined): void {
    if (!polygon || polygon.length < 4) {
      throw new BadRequestException('Le polygone doit contenir au moins 4 sommets (anneau fermé)');
    }
  }
}
