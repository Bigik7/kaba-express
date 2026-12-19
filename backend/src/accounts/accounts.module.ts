import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { DatabaseModule } from '../database/database.module';
import { SuperAdminGuard } from '../common/guards/super-admin.guard';
import { ZoneAdminGuard } from '../common/guards/zone-admin.guard';
import { AccountService } from './account.service';
import { AdminAccountsController, CouriersMeController, MeController } from './accounts.controller';

@Module({
  imports: [DatabaseModule, AuthModule],
  controllers: [MeController, CouriersMeController, AdminAccountsController],
  providers: [AccountService, SuperAdminGuard, ZoneAdminGuard],
})
export class AccountsModule {}
