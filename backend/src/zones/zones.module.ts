import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { DatabaseModule } from '../database/database.module';
import { SuperAdminGuard } from '../common/guards/super-admin.guard';
import { ZoneAdminGuard } from '../common/guards/zone-admin.guard';
import { ZonesController } from './zones.controller';
import { ZonesService } from './zones.service';

@Module({
  imports: [DatabaseModule, AuthModule],
  controllers: [ZonesController],
  providers: [ZonesService, SuperAdminGuard, ZoneAdminGuard],
})
export class ZonesModule {}
