import { Module, OnModuleDestroy, Inject } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Pool } from 'pg';
import { ACCOUNT_REPOSITORY } from '../accounts/account.types';
import { InMemoryDirectory } from '../accounts/memory-directory';
import { USER_REPOSITORY } from '../auth/auth.types';
import { InMemoryOtpStore, OTP_OPTIONS, OTP_STORE, OtpOptions } from '../auth/otp.service';
import { InMemoryOtpRateLimiter, OTP_LIMITER } from '../auth/otp-rate-limit';
import { OTP_SENDER, createOtpSender, resolveOtpProvider } from '../auth/otp-sender';
import { InMemoryRefreshTokenStore, REFRESH_STORE } from '../auth/refresh-token.store';
import { DEV_OTP_CODE } from '../zones/lome-zones';
import { InMemoryZoneRepository, PgZoneRepository, ZONE_REPOSITORY } from '../zones/zone.repository';
import { PgAccountRepository } from './pg-account.repository';
import { PgUserRepository } from './pg-user.repository';

export const PG_POOL = Symbol('PG_POOL');
const DIRECTORY = Symbol('DIRECTORY');

@Module({
  providers: [
    {
      provide: PG_POOL,
      inject: [ConfigService],
      useFactory: (config: ConfigService): Pool | null => {
        const url = config.get<string>('DATABASE_URL');
        if (!url) {
          return null;
        }
        return new Pool({ connectionString: url });
      },
    },
    {
      provide: DIRECTORY,
      inject: [PG_POOL],
      useFactory: (pool: Pool | null) => (pool ? null : new InMemoryDirectory()),
    },
    {
      provide: USER_REPOSITORY,
      inject: [PG_POOL, DIRECTORY],
      useFactory: (pool: Pool | null, directory: InMemoryDirectory | null) =>
        pool ? new PgUserRepository(pool) : directory,
    },
    {
      provide: ACCOUNT_REPOSITORY,
      inject: [PG_POOL, DIRECTORY],
      useFactory: (pool: Pool | null, directory: InMemoryDirectory | null) =>
        pool ? new PgAccountRepository(pool) : directory,
    },
    {
      provide: REFRESH_STORE,
      useClass: InMemoryRefreshTokenStore,
    },
    {
      provide: OTP_SENDER,
      inject: [ConfigService],
      useFactory: (config: ConfigService) =>
        createOtpSender({
          NODE_ENV: config.get<string>('NODE_ENV'),
          OTP_PROVIDER: config.get<string>('OTP_PROVIDER'),
          SMS_API_URL: config.get<string>('SMS_API_URL'),
          SMS_API_KEY: config.get<string>('SMS_API_KEY'),
          WHATSAPP_API_URL: config.get<string>('WHATSAPP_API_URL'),
          WHATSAPP_API_TOKEN: config.get<string>('WHATSAPP_API_TOKEN'),
        }),
    },
    {
      provide: OTP_LIMITER,
      useClass: InMemoryOtpRateLimiter,
    },
    {
      provide: ZONE_REPOSITORY,
      inject: [PG_POOL],
      useFactory: (pool: Pool | null) => (pool ? new PgZoneRepository(pool) : new InMemoryZoneRepository()),
    },
    {
      provide: OTP_STORE,
      useClass: InMemoryOtpStore,
    },
    {
      provide: OTP_OPTIONS,
      inject: [ConfigService],
      useFactory: (config: ConfigService): OtpOptions => {
        const provider = resolveOtpProvider({
          NODE_ENV: config.get<string>('NODE_ENV'),
          OTP_PROVIDER: config.get<string>('OTP_PROVIDER') ?? config.get<string>('OTP_MODE'),
        });
        return {
          mock: provider === 'mock',
          provider,
          mockCode: DEV_OTP_CODE,
          ttlMs: 5 * 60 * 1000,
          maxAttempts: 5,
          pepper: config.get<string>('OTP_PEPPER') ?? 'dev-pepper',
        };
      },
    },
  ],
  exports: [
    USER_REPOSITORY,
    ACCOUNT_REPOSITORY,
    ZONE_REPOSITORY,
    OTP_STORE,
    OTP_OPTIONS,
    OTP_SENDER,
    OTP_LIMITER,
    REFRESH_STORE,
    PG_POOL,
  ],
})
export class DatabaseModule implements OnModuleDestroy {
  constructor(@Inject(PG_POOL) private readonly pool: Pool | null) {}

  async onModuleDestroy(): Promise<void> {
    await this.pool?.end();
  }
}
