import { ExecutionContext, UnauthorizedException, createParamDecorator } from '@nestjs/common';
import { JwtPayload } from './auth.types';
import { AuthenticatedRequest } from './jwt-auth.guard';

export const CurrentUser = createParamDecorator((_data: unknown, ctx: ExecutionContext): JwtPayload => {
  const request = ctx.switchToHttp().getRequest<AuthenticatedRequest>();
  if (!request.user) {
    throw new UnauthorizedException();
  }
  return request.user;
});
