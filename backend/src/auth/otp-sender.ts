import { Injectable, ServiceUnavailableException } from '@nestjs/common';

export type OtpChannel = 'sms' | 'whatsapp';
export type OtpProviderName = 'mock' | 'sms' | 'whatsapp';

export interface OtpSendRequest {
  phone: string;
  code: string;
  channel: OtpChannel;
}

export interface OtpSender {
  readonly name: OtpProviderName;
  send(request: OtpSendRequest): Promise<void>;
}

export const OTP_SENDER = Symbol('OTP_SENDER');

@Injectable()
export class MockOtpSender implements OtpSender {
  readonly name = 'mock' as const;
  readonly sent: OtpSendRequest[] = [];

  async send(request: OtpSendRequest): Promise<void> {
    this.sent.push(request);
  }
}

/** Prêt à brancher un agrégateur SMS (SMS_API_URL + SMS_API_KEY). */
export class SmsOtpSender implements OtpSender {
  readonly name = 'sms' as const;

  constructor(
    private readonly apiUrl: string | undefined,
    private readonly apiKey: string | undefined,
    private readonly fetchImpl: typeof fetch = fetch,
  ) {}

  async send(request: OtpSendRequest): Promise<void> {
    if (!this.apiUrl || !this.apiKey) {
      throw new ServiceUnavailableException(
        'Le fournisseur SMS n’est pas configuré. Renseignez SMS_API_URL et SMS_API_KEY.',
      );
    }
    const response = await this.fetchImpl(this.apiUrl, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${this.apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        to: request.phone,
        body: `Kaba Express : votre code est ${request.code}. Il expire dans 5 minutes.`,
      }),
    });
    if (!response.ok) {
      throw new ServiceUnavailableException('L’envoi du SMS a échoué. Réessayez dans un instant.');
    }
  }
}

/** Prêt à brancher l’API WhatsApp Business (WHATSAPP_API_URL + WHATSAPP_API_TOKEN). */
export class WhatsAppOtpSender implements OtpSender {
  readonly name = 'whatsapp' as const;

  constructor(
    private readonly apiUrl: string | undefined,
    private readonly apiToken: string | undefined,
    private readonly fetchImpl: typeof fetch = fetch,
  ) {}

  async send(request: OtpSendRequest): Promise<void> {
    if (!this.apiUrl || !this.apiToken) {
      throw new ServiceUnavailableException(
        'Le fournisseur WhatsApp n’est pas configuré. Renseignez WHATSAPP_API_URL et WHATSAPP_API_TOKEN.',
      );
    }
    const response = await this.fetchImpl(this.apiUrl, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${this.apiToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        to: request.phone,
        type: 'text',
        text: { body: `Kaba Express : votre code est ${request.code}. Il expire dans 5 minutes.` },
      }),
    });
    if (!response.ok) {
      throw new ServiceUnavailableException('L’envoi WhatsApp a échoué. Réessayez dans un instant.');
    }
  }
}

export function resolveOtpProvider(env: NodeJS.ProcessEnv): OtpProviderName {
  const explicit = env.OTP_PROVIDER;
  if (explicit === 'mock' || explicit === 'sms' || explicit === 'whatsapp') {
    return explicit;
  }
  if (env.NODE_ENV === 'production') {
    return 'sms';
  }
  return 'mock';
}

export function createOtpSender(env: NodeJS.ProcessEnv): OtpSender {
  const provider = resolveOtpProvider(env);
  if (provider === 'sms') {
    return new SmsOtpSender(env.SMS_API_URL, env.SMS_API_KEY);
  }
  if (provider === 'whatsapp') {
    return new WhatsAppOtpSender(env.WHATSAPP_API_URL, env.WHATSAPP_API_TOKEN);
  }
  return new MockOtpSender();
}
