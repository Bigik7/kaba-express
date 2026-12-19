import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { SuperAdminGuard } from '../src/common/guards/super-admin.guard';
import { ZoneAdminGuard } from '../src/common/guards/zone-admin.guard';
import { canTakeJobInDropoffZone, defaultPolicyFor } from '../src/common/inter-zone';
import { AuthenticatedRequest } from '../src/auth/jwt-auth.guard';
import { JwtPayload } from '../src/auth/auth.types';
import { LOME_ZONES, zoneByCode } from '../src/zones/lome-zones';
import { InMemoryZoneRepository } from '../src/zones/zone.repository';
import { ZonesService } from '../src/zones/zones.service';

function user(partial: Partial<JwtPayload> & Pick<JwtPayload, 'role'>): JwtPayload {
  return {
    sub: 'user-1',
    phone: '+22890000000',
    zoneIds: [],
    ...partial,
  };
}

function context(request: Partial<AuthenticatedRequest>): ExecutionContext {
  const full: AuthenticatedRequest = {
    headers: {},
    params: {},
    query: {},
    body: {},
    ...request,
  };
  return {
    switchToHttp: () => ({ getRequest: () => full }),
  } as ExecutionContext;
}

describe('zones du Grand Lomé', () => {
  const service = new ZonesService(new InMemoryZoneRepository());
  const superAdmin = user({ role: 'super_admin' });
  const tokAdmin = user({ role: 'zone_admin', zoneIds: [zoneByCode('LOM-TOK').id] });

  it('détecte la zone qui contient un point (hubs)', async () => {
    for (const zone of LOME_ZONES) {
      const found = await service.findContaining(zone.hub.lat, zone.hub.lng);
      expect(found?.code).toBe(zone.code);
    }
    await expect(service.findContaining(6.1, 1.05)).resolves.toBeNull();
  });

  it('cloisonne la liste pour un admin de zone', async () => {
    const visible = await service.list(tokAdmin);
    expect(visible.map((zone) => zone.code)).toEqual(['LOM-TOK']);
    const all = await service.list(superAdmin);
    expect(all).toHaveLength(5);
  });

  it('interdit à un admin de zone de lire une autre zone', async () => {
    await expect(service.get(tokAdmin, zoneByCode('LOM-CEN').id)).rejects.toBeInstanceOf(ForbiddenException);
    await expect(service.get(tokAdmin, zoneByCode('LOM-TOK').id)).resolves.toMatchObject({ code: 'LOM-TOK' });
  });

  it('réserve la création au Super Admin', async () => {
    await expect(
      service.create(tokAdmin, {
        code: 'LOM-TEST',
        name: 'Test',
        hubName: 'Hub',
        hubLat: 6.2,
        hubLng: 1.2,
        polygon: [
          { lng: 1, lat: 6 },
          { lng: 1.1, lat: 6 },
          { lng: 1.1, lat: 6.1 },
          { lng: 1, lat: 6 },
        ],
      }),
    ).rejects.toBeInstanceOf(ForbiddenException);

    const created = await service.create(superAdmin, {
      code: 'LOM-TEST',
      name: 'Zone test',
      hubName: 'Hub test',
      hubLat: 6.2,
      hubLng: 1.2,
      polygon: [
        { lng: 1, lat: 6 },
        { lng: 1.1, lat: 6 },
        { lng: 1.1, lat: 6.1 },
        { lng: 1, lat: 6 },
      ],
    });
    expect(created.code).toBe('LOM-TEST');
  });
});

describe('gardes RBAC', () => {
  const superGuard = new SuperAdminGuard();
  const zoneGuard = new ZoneAdminGuard();
  const tokId = zoneByCode('LOM-TOK').id;

  it('SuperAdminGuard refuse un admin de zone', () => {
    const ctx = context({ user: user({ role: 'zone_admin', zoneIds: [tokId] }) });
    expect(() => superGuard.canActivate(ctx)).toThrow(ForbiddenException);
    const ok = context({ user: user({ role: 'super_admin' }) });
    expect(superGuard.canActivate(ok)).toBe(true);
  });

  it('ZoneAdminGuard bloque un accès cross-zone', () => {
    const other = zoneByCode('LOM-ADI').id;
    const denied = context({
      user: user({ role: 'zone_admin', zoneIds: [tokId] }),
      params: { id: other },
    });
    expect(() => zoneGuard.canActivate(denied)).toThrow(/votre zone/);

    const allowed = context({
      user: user({ role: 'zone_admin', zoneIds: [tokId] }),
      params: { id: tokId },
    });
    expect(zoneGuard.canActivate(allowed)).toBe(true);

    const client = context({
      user: user({ role: 'client' }),
      params: { id: tokId },
    });
    expect(() => zoneGuard.canActivate(client)).toThrow(ForbiddenException);

    const boss = context({
      user: user({ role: 'super_admin' }),
      params: { id: other },
    });
    expect(zoneGuard.canActivate(boss)).toBe(true);
  });
});

describe('politique inter-zones (RG-17)', () => {
  it('renvoie les salariés vers leur zone d’attache', () => {
    const policy = defaultPolicyFor('employee');
    expect(canTakeJobInDropoffZone(policy, 'employee', 0, 0)).toBe(false);
  });

  it('autorise les freelances dans la limite de 2 courses et 45 minutes', () => {
    const policy = defaultPolicyFor('freelance');
    expect(canTakeJobInDropoffZone(policy, 'freelance', 0, 10)).toBe(true);
    expect(canTakeJobInDropoffZone(policy, 'freelance', 1, 44)).toBe(true);
    expect(canTakeJobInDropoffZone(policy, 'freelance', 2, 10)).toBe(false);
    expect(canTakeJobInDropoffZone(policy, 'freelance', 0, 45)).toBe(false);
    expect(canTakeJobInDropoffZone(policy, 'employee', 0, 0)).toBe(false);
  });
});
