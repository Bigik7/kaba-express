import { BadRequestException } from '@nestjs/common';

/** Normalise un numéro togolais vers E.164 +228XXXXXXXX. */
export function normalizeTogoPhone(input: string): string {
  const digits = input.replace(/\D/g, '');
  if (digits.startsWith('228') && digits.length === 11) {
    return `+${digits}`;
  }
  if (digits.length === 8) {
    return `+228${digits}`;
  }
  throw new BadRequestException('Numéro togolais invalide. Attendu : 8 chiffres, indicatif +228.');
}
