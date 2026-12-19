import { createHash, randomInt, timingSafeEqual } from 'crypto';
import { HttpException, HttpStatus, Inject, Injectable } from '@nestjs/common';
import { InMemoryOtpRateLimiter, OTP_LIMITER, OtpRateLimiter } from './otp-rate-limit';
import { MockOtpSender, OTP_SENDER, OtpChannel, OtpSender } from './otp-sender';

export interface OtpChallenge {
  phone: string;
  codeHash: string;
  expiresAt: number;
  attempts: number;
}

export interface OtpStore {
  save(challenge: OtpChallenge): Promise<void>;
  get(phone: string): Promise<OtpChallenge | null>;
  delete(phone: string): Promise<void>;
}

export interface OtpOptions {
  mock: boolean;
  mockCode: string;
  ttlMs: number;
  maxAttempts: number;
  pepper: string;
  provider?: 'mock' | 'sms' | 'whatsapp';
}

export const OTP_STORE = Symbol('OTP_STORE');
export const OTP_OPTIONS = Symbol('OTP_OPTIONS');

export class InMemoryOtpStore implements OtpStore {
  private readonly challenges = new Map<string, OtpChallenge>();

  async save(challenge: OtpChallenge): Promise<void> {
    this.challenges.set(challenge.phone, challenge);
  }

  async get(phone: string): Promise<OtpChallenge | null> {
    return this.challenges.get(phone) ?? null;
  }

  async delete(phone: string): Promise<void> {
    this.challenges.delete(phone);
  }
}

export function isMockOtp(env: NodeJS.ProcessEnv = process.env): boolean {
  if (env.NODE_ENV === 'production') {
    return false;
  }
  return (env.OTP_MODE ?? 'mock') === 'mock';
}

@Injectable()
export class OtpService {
  constructor(
    @Inject(OTP_STORE) private readonly store: OtpStore,
    @Inject(OTP_OPTIONS) private readonly options: OtpOptions,
    @Inject(OTP_SENDER) private readonly sender: OtpSender = new MockOtpSender(),
    @Inject(OTP_LIMITER) private readonly limiter: OtpRateLimiter = new InMemoryOtpRateLimiter(),
  ) {}

  async request(phone: string, channel: OtpChannel = 'sms'): Promise<{ expiresInSeconds: number; devCode?: string }> {
    const decision = this.limiter.consume(phone);
    if (!decision.allowed) {
      throw new HttpException(
        `Trop de demandes de code pour ce numéro. Réessayez dans ${decision.retryAfterSeconds} secondes.`,
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    const code = this.options.mock ? this.options.mockCode : randomCode();
    if (!/^\d{6}$/.test(code)) {
      throw new Error('Le code OTP doit comporter 6 chiffres');
    }
    await this.store.save({
      phone,
      codeHash: hashOtp(phone, code, this.options.pepper),
      expiresAt: Date.now() + this.options.ttlMs,
      attempts: 0,
    });
    try {
      await this.sender.send({ phone, code, channel });
    } catch (error) {
      await this.store.delete(phone);
      throw error;
    }
    return {
      expiresInSeconds: Math.round(this.options.ttlMs / 1000),
      ...(this.options.mock ? { devCode: code } : {}),
    };
  }

  async verify(phone: string, code: string): Promise<boolean> {
    const challenge = await this.store.get(phone);
    if (!challenge) {
      return false;
    }
    if (Date.now() > challenge.expiresAt) {
      await this.store.delete(phone);
      return false;
    }
    if (challenge.attempts >= this.options.maxAttempts) {
      await this.store.delete(phone);
      return false;
    }
    const candidate = hashOtp(phone, code, this.options.pepper);
    const ok = safeEqual(candidate, challenge.codeHash);
    if (!ok) {
      challenge.attempts += 1;
      if (challenge.attempts >= this.options.maxAttempts) {
        await this.store.delete(phone);
      } else {
        await this.store.save(challenge);
      }
      return false;
    }
    await this.store.delete(phone);
    return true;
  }
}

function randomCode(): string {
  return randomInt(0, 1_000_000).toString().padStart(6, '0');
}

function hashOtp(phone: string, code: string, pepper: string): string {
  return createHash('sha256').update(`${pepper}:${phone}:${code}`).digest('hex');
}

function safeEqual(left: string, right: string): boolean {
  const a = Buffer.from(left);
  const b = Buffer.from(right);
  if (a.length !== b.length) {
    return false;
  }
  return timingSafeEqual(a, b);
}
