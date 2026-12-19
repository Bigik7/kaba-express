export interface RateLimitDecision {
  allowed: boolean;
  retryAfterSeconds: number;
}

export interface OtpRateLimiter {
  consume(phone: string, now?: number): RateLimitDecision;
}

export const OTP_LIMITER = Symbol('OTP_LIMITER');

export class InMemoryOtpRateLimiter implements OtpRateLimiter {
  private readonly hits = new Map<string, number[]>();

  constructor(
    private readonly maxHits = 5,
    private readonly windowMs = 15 * 60 * 1000,
  ) {}

  consume(phone: string, now = Date.now()): RateLimitDecision {
    const start = now - this.windowMs;
    const recent = (this.hits.get(phone) ?? []).filter((stamp) => stamp > start);
    if (recent.length >= this.maxHits) {
      const oldest = recent[0] ?? now;
      this.hits.set(phone, recent);
      return {
        allowed: false,
        retryAfterSeconds: Math.max(1, Math.ceil((oldest + this.windowMs - now) / 1000)),
      };
    }
    recent.push(now);
    this.hits.set(phone, recent);
    return { allowed: true, retryAfterSeconds: 0 };
  }
}
