import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { AuthenticatedRequest } from '../../auth/jwt-auth.guard';

/**
 * Cloisonnement serveur (RG d'accès) :
 * - Super Admin : toutes les zones.
 * - Admin de zone : uniquement les zone_id présents dans le jeton.
 * Un identifiant de zone absent de la requête laisse passer ; le service filtre ensuite.
 */
@Injectable()
export class ZoneAdminGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const user = request.user;
    if (!user) {
      throw new UnauthorizedException();
    }
    if (user.role === 'super_admin') {
      return true;
    }
    if (user.role !== 'zone_admin') {
      throw new ForbiddenException('Réservé aux admins de zone');
    }
    const zoneId = extractZoneId(request);
    if (zoneId && !user.zoneIds.includes(zoneId)) {
      throw new ForbiddenException('Accès limité à votre zone');
    }
    return true;
  }
}

export function extractZoneId(request: AuthenticatedRequest): string | null {
  const fromParams = request.params.zoneId ?? request.params.id;
  if (fromParams) {
    return fromParams;
  }
  const fromQuery = request.query.zoneId;
  if (fromQuery) {
    return fromQuery;
  }
  const bodyZone = request.body?.zoneId;
  return typeof bodyZone === 'string' ? bodyZone : null;
}
