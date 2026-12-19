import { BadRequestException, Inject, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { AuthUser, JwtPayload, USER_REPOSITORY, UserRepository } from './auth.types';
import { normalizeTogoPhone } from './phone';
import { OTP_OPTIONS, OtpOptions, OtpService } from './otp.service';
import {
  InMemoryRefreshTokenStore,
  REFRESH_STORE,
  RefreshTokenStore,
  hashRefreshToken,
  newRefreshToken,
} from './refresh-token.store';

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  user: AuthUser;
}

const ACCESS_TTL_SECONDS = 15 * 60;
const REFRESH_TTL_MS = 30 * 24 * 60 * 60 * 1000;

@Injectable()
export class AuthService {
  constructor(
    private readonly otp: OtpService,
    private readonly jwt: JwtService,
    @Inject(USER_REPOSITORY) private readonly users: UserRepository,
    @Inject(OTP_OPTIONS) private readonly options: OtpOptions,
    @Inject(REFRESH_STORE) private readonly refreshTokens: RefreshTokenStore = new InMemoryRefreshTokenStore(),
  ) {}

  async requestOtp(rawPhone: string, channel?: string): Promise<{
    phone: string;
    channel: 'sms' | 'whatsapp';
    expiresInSeconds: number;
    devCode?: string;
  }> {
    const phone = normalizeTogoPhone(rawPhone);
    const normalizedChannel = normalizeChannel(channel);
    const provider = this.options.provider ?? (this.options.mock ? 'mock' : 'sms');
    if (provider !== 'mock' && normalizedChannel !== provider) {
      throw new BadRequestException('Ce canal n’est pas activé sur cet environnement.');
    }
    const issued = await this.otp.request(phone, normalizedChannel);
    return { phone, channel: normalizedChannel, ...issued };
  }

  async verifyOtp(rawPhone: string, code: string): Promise<AuthTokens> {
    const phone = normalizeTogoPhone(rawPhone);
    if (!/^\d{6}$/.test(code)) {
      throw new BadRequestException('Le code doit comporter 6 chiffres');
    }
    const ok = await this.otp.verify(phone, code);
    if (!ok) {
      throw new UnauthorizedException('Code incorrect ou expiré');
    }
    let user = await this.users.findByPhone(phone);
    if (!user && this.options.mock) {
      user = await this.users.createClient(phone);
    }
    if (!user) {
      throw new UnauthorizedException('Compte introuvable');
    }
    return this.issueSession(user);
  }

  async refresh(rawToken: string): Promise<AuthTokens> {
    if (!rawToken) {
      throw new UnauthorizedException('Jeton de rafraîchissement manquant');
    }
    const record = await this.refreshTokens.findByHash(hashRefreshToken(rawToken));
    if (!record) {
      throw new UnauthorizedException('Session expirée. Reconnectez-vous.');
    }
    if (record.revoked) {
      await this.refreshTokens.revokeFamily(record.familyId);
      throw new UnauthorizedException('Session révoquée. Reconnectez-vous.');
    }
    if (record.expiresAt < Date.now()) {
      await this.refreshTokens.revoke(record.id);
      throw new UnauthorizedException('Session expirée. Reconnectez-vous.');
    }
    const user = await this.users.findById(record.userId);
    if (!user) {
      throw new UnauthorizedException('Compte introuvable');
    }
    await this.refreshTokens.revoke(record.id);
    return this.issueSession(user, record.familyId);
  }

  async logout(rawToken: string): Promise<{ ok: true }> {
    if (!rawToken) {
      return { ok: true };
    }
    const record = await this.refreshTokens.findByHash(hashRefreshToken(rawToken));
    if (record) {
      await this.refreshTokens.revoke(record.id);
    }
    return { ok: true };
  }

  private async issueSession(user: AuthUser, familyId?: string): Promise<AuthTokens> {
    const payload: JwtPayload & { typ: 'access' } = {
      sub: user.id,
      phone: user.phone,
      role: user.role,
      zoneIds: user.zoneIds,
      typ: 'access',
    };
    const accessToken = await this.jwt.signAsync(payload, { expiresIn: ACCESS_TTL_SECONDS });
    const minted = newRefreshToken();
    await this.refreshTokens.save({
      id: minted.id,
      userId: user.id,
      tokenHash: hashRefreshToken(minted.token),
      familyId: familyId ?? minted.familyId,
      expiresAt: Date.now() + REFRESH_TTL_MS,
      revoked: false,
    });
    return {
      accessToken,
      refreshToken: minted.token,
      expiresIn: ACCESS_TTL_SECONDS,
      user,
    };
  }
}

function normalizeChannel(channel?: string): 'sms' | 'whatsapp' {
  if (channel == null || channel === '' || channel === 'sms') {
    return 'sms';
  }
  if (channel === 'whatsapp') {
    return 'whatsapp';
  }
  throw new BadRequestException('Canal inconnu. Utilisez sms ou whatsapp.');
}
