import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { AppModule } from '../src/app.module';
import { HealthController } from '../src/health/health.controller';

describe('santé', () => {
  it('répond ok', () => {
    expect(new HealthController().health()).toEqual({
      status: 'ok',
      service: 'kaba-express-api',
    });
  });

  it('assemble le module Nest sans base de données', async () => {
    delete process.env.DATABASE_URL;
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    const app: INestApplication = moduleRef.createNestApplication();
    app.setGlobalPrefix('api');
    await app.init();
    await app.close();
  });
});
