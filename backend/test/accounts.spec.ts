import { ForbiddenException } from '@nestjs/common';
import { InMemoryDirectory } from '../src/accounts/memory-directory';
import { AccountService } from '../src/accounts/account.service';
import { JwtPayload } from '../src/auth/auth.types';
import { zoneByCode } from '../src/zones/lome-zones';

function actor(role: JwtPayload['role'], zoneCode?: string): JwtPayload {
  return {
    sub: role === 'super_admin' ? '33333333-3333-4333-8333-333333333301' : '33333333-3333-4333-8333-333333333312',
    phone: '+22890000000',
    role,
    zoneIds: zoneCode ? [zoneByCode(zoneCode).id] : [],
  };
}

describe('comptes et profils', () => {
  const directory = new InMemoryDirectory();
  const accounts = new AccountService(directory);
  const superAdmin = actor('super_admin');
  const tokAdmin = actor('zone_admin', 'LOM-TOK');

  it('met à jour le profil client', async () => {
    const client = await directory.findByPhone('+22890200001');
    const updated = await accounts.updateMine(
      { sub: client!.id, phone: client!.phone, role: 'client', zoneIds: [] },
      { fullName: 'Mawuli Abalo', accountKind: 'business', legalName: 'Boutique Mawuli', locale: 'fr' },
    );
    expect(updated.legalName).toBe('Boutique Mawuli');
    expect(updated.preferences.whatsapp).toBe(true);
  });

  it('cloisonne les livreurs sur la zone de l’admin', async () => {
    const own = await accounts.listCouriers(tokAdmin);
    expect(own.map((courier) => courier.homeZoneCode)).toEqual(['LOM-TOK']);
    await expect(accounts.listCouriers(tokAdmin, zoneByCode('LOM-ADI').id)).rejects.toBeInstanceOf(
      ForbiddenException,
    );
    const all = await accounts.listCouriers(superAdmin);
    expect(all.length).toBeGreaterThan(1);
  });

  it('réserve la création d’admin de zone au Super Admin', async () => {
    await expect(
      accounts.createZoneAdmin(tokAdmin, {
        phone: '90000099',
        fullName: 'Test',
        zoneId: zoneByCode('LOM-TOK').id,
      }),
    ).rejects.toBeInstanceOf(ForbiddenException);
    const created = await accounts.createZoneAdmin(superAdmin, {
      phone: '90000099',
      fullName: 'Nouveau Admin',
      zoneId: zoneByCode('LOM-CEN').id,
    });
    expect(created.zoneCode).toBe('LOM-CEN');
    expect(created.phone).toBe('+22890000099');
  });

  it('expose le profil livreur et sa disponibilité', async () => {
    const courier = await directory.findByPhone('+22890100001');
    const view = await accounts.getMyCourier({
      sub: courier!.id,
      phone: courier!.phone,
      role: 'courier',
      zoneIds: courier!.zoneIds,
    });
    expect(view.plate).toBe('TG 4521 AB');
    expect(view.employmentType).toBe('employee');
    const updated = await accounts.updateMyCourier(
      { sub: courier!.id, phone: courier!.phone, role: 'courier', zoneIds: courier!.zoneIds },
      'available',
    );
    expect(updated.availability).toBe('available');
  });
});
