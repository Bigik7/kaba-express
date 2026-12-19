import { createHash, randomBytes, randomUUID } from 'crypto';

export interface RefreshRecord {
  id: string;
  userId: string;
  tokenHash: string;
  familyId: string;
  expiresAt: number;
  revoked: boolean;
}

export interface RefreshTokenStore {
  save(record: RefreshRecord): Promise<void>;
  findByHash(tokenHash: string): Promise<RefreshRecord | null>;
  revoke(id: string): Promise<void>;
  revokeFamily(familyId: string): Promise<void>;
}

export const REFRESH_STORE = Symbol('REFRESH_STORE');

export class InMemoryRefreshTokenStore implements RefreshTokenStore {
  private readonly records = new Map<string, RefreshRecord>();

  async save(record: RefreshRecord): Promise<void> {
    this.records.set(record.tokenHash, record);
  }

  async findByHash(tokenHash: string): Promise<RefreshRecord | null> {
    return this.records.get(tokenHash) ?? null;
  }

  async revoke(id: string): Promise<void> {
    for (const record of this.records.values()) {
      if (record.id === id) {
        record.revoked = true;
      }
    }
  }

  async revokeFamily(familyId: string): Promise<void> {
    for (const record of this.records.values()) {
      if (record.familyId === familyId) {
        record.revoked = true;
      }
    }
  }
}

export function hashRefreshToken(token: string): string {
  return createHash('sha256').update(token).digest('hex');
}

export function newRefreshToken(): { token: string; id: string; familyId: string } {
  return {
    token: randomBytes(32).toString('base64url'),
    id: randomUUID(),
    familyId: randomUUID(),
  };
}
