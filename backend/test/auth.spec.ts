import { HttpException, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InMemoryOtpRateLimiter } from '../src/auth/otp-rate-limit';
import { MockOtpSender, SmsOtpSender } from '../src/auth/otp-sender';
import { AuthService } from '../src/auth/auth.service';
import { InMemoryUserRepository } from '../src/auth/memory-user.repository';
import { InMemoryOtpStore, OtpOptions, OtpService } from '../src/auth/otp.service';
import { normalizeTogoPhone } from '../src/auth/phone';
import { zoneByCode } from '../src/zones/lome-zones';

function setup(mock = true) {
  const store = new InMemoryOtpStore();
  const options: OtpOptions = {
    mock,
    mockCode: '123456',
    ttlMs: 5 * 60 * 1000,
    maxAttempts: 5,
    pepper: 'test-pepper',
  };
  const otp = new OtpService(store, options);
  const users = new InMemoryUserRepository();
  const jwt = new JwtService({ secret: 'test-secret' });
  const auth = new AuthService(otp, jwt, users, options);
  return { auth, otp, store, jwt, users };
}

describe('téléphone togolais', () => {
  it('accepte 8 chiffres et le format +228', () => {
    expect(normalizeTogoPhone('90 12 34 56')).toBe('+22890123456');
    expect(normalizeTogoPhone('+228 90 12 34 56')).toBe('+22890123456');
  });

  it('refuse un numéro trop court', () => {
    expect(() => normalizeTogoPhone('123')).toThrow(/invalide/);
  });
});

describe('OTP', () => {
  it('délivre un code mock à 6 chiffres', async () => {
    const { auth } = setup(true);
    const issued = await auth.requestOtp('90123456', 'whatsapp');
    expect(issued.phone).toBe('+22890123456');
    expect(issued.channel).toBe('whatsapp');
    expect(issued.devCode).toBe('123456');
    expect(issued.devCode).toHaveLength(6);
  });

  it('ne divulgue pas le code hors mode mock', async () => {
    const { otp } = setup(false);
    const issued = await otp.request('+22890123456');
    expect(issued.devCode).toBeUndefined();
    expect(issued.expiresInSeconds).toBe(300);
  });

  it('connecte un admin de zone et pose sa zone dans le jeton', async () => {
    const { auth, jwt } = setup();
    await auth.requestOtp('+22890000012');
    const session = await auth.verifyOtp('+22890000012', '123456');
    expect(session.user.role).toBe('zone_admin');
    expect(session.user.zoneIds).toEqual([zoneByCode('LOM-TOK').id]);
    const payload = jwt.verify(session.accessToken);
    expect(payload.role).toBe('zone_admin');
    expect(payload.zoneIds).toEqual([zoneByCode('LOM-TOK').id]);
  });

  it('crée un client inconnu en mode mock', async () => {
    const { auth } = setup();
    await auth.requestOtp('90999001');
    const session = await auth.verifyOtp('90999001', '123456');
    expect(session.user.role).toBe('client');
  });

  it('refuse un mauvais code et verrouille après 5 essais', async () => {
    const { auth } = setup();
    await auth.requestOtp('+22890000001');
    for (let attempt = 0; attempt < 4; attempt += 1) {
      await expect(auth.verifyOtp('+22890000001', '000000')).rejects.toBeInstanceOf(UnauthorizedException);
    }
    await expect(auth.verifyOtp('+22890000001', '000000')).rejects.toBeInstanceOf(UnauthorizedException);
    await expect(auth.verifyOtp('+22890000001', '123456')).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('refuse un code expiré', async () => {
    const { otp, store } = setup();
    await store.save({
      phone: '+22890000001',
      codeHash: 'irrelevant',
      expiresAt: Date.now() - 1_000,
      attempts: 0,
    });
    await expect(otp.verify('+22890000001', '123456')).resolves.toBe(false);
  });

  it('limite le nombre de demandes par numéro', async () => {
    const store = new InMemoryOtpStore();
    const options: OtpOptions = {
      mock: true,
      mockCode: '123456',
      ttlMs: 60_000,
      maxAttempts: 5,
      pepper: 'test-pepper',
    };
    const otp = new OtpService(store, options, new MockOtpSender(), new InMemoryOtpRateLimiter(2, 60_000));
    await otp.request('+22890000001');
    await otp.request('+22890000001');
    await expect(otp.request('+22890000001')).rejects.toBeInstanceOf(HttpException);
  });

  it('refuse un SMS sans clé d’API', async () => {
    const sender = new SmsOtpSender(undefined, undefined);
    await expect(sender.send({ phone: '+22890000001', code: '123456', channel: 'sms' })).rejects.toThrow(
      /SMS_API_URL/,
    );
  });

  it('fait tourner et révoque le jeton de rafraîchissement', async () => {
    const { auth } = setup();
    await auth.requestOtp('+22890000001');
    const first = await auth.verifyOtp('+22890000001', '123456');
    expect(first.refreshToken).toEqual(expect.any(String));
    const rotated = await auth.refresh(first.refreshToken);
    expect(rotated.refreshToken).not.toBe(first.refreshToken);
    await expect(auth.refresh(first.refreshToken)).rejects.toBeInstanceOf(UnauthorizedException);
    await auth.logout(rotated.refreshToken);
    await expect(auth.refresh(rotated.refreshToken)).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
