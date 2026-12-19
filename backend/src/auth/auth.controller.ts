import { Body, Controller, Post } from '@nestjs/common';
import { AuthService } from './auth.service';

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('otp/request')
  request(@Body() body: { phone?: string; channel?: string }) {
    return this.auth.requestOtp(body.phone ?? '', body.channel);
  }

  @Post('otp/verify')
  verify(@Body() body: { phone?: string; code?: string }) {
    return this.auth.verifyOtp(body.phone ?? '', body.code ?? '');
  }

  @Post('refresh')
  refresh(@Body() body: { refreshToken?: string }) {
    return this.auth.refresh(body.refreshToken ?? '');
  }

  @Post('logout')
  logout(@Body() body: { refreshToken?: string }) {
    return this.auth.logout(body.refreshToken ?? '');
  }
}
