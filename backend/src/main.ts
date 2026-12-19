import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap(): Promise<void> {
  if (process.env.NODE_ENV === 'production' && (process.env.OTP_MODE ?? 'mock') === 'mock') {
    throw new Error('OTP_MODE=mock est interdit lorsque NODE_ENV=production');
  }
  const app = await NestFactory.create(AppModule);
  app.setGlobalPrefix('api');
  app.enableCors();
  const port = Number(process.env.PORT ?? 3000);
  await app.listen(port);
}

void bootstrap();
