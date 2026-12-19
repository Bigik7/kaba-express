import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { JwtPayload } from '../auth/auth.types';
import { CurrentUser } from '../auth/current-user.decorator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { SuperAdminGuard } from '../common/guards/super-admin.guard';
import { ZoneAdminGuard } from '../common/guards/zone-admin.guard';
import {
  CourierAvailability,
  CreateCourierInput,
  CreateZoneAdminInput,
  ProfilePatch,
  UpdateCourierInput,
  UpdateZoneAdminInput,
} from './account.types';
import { AccountService } from './account.service';

@Controller('me')
@UseGuards(JwtAuthGuard)
export class MeController {
  constructor(private readonly accounts: AccountService) {}

  @Get()
  get(@CurrentUser() user: JwtPayload) {
    return this.accounts.getMine(user);
  }

  @Patch()
  patch(@CurrentUser() user: JwtPayload, @Body() body: ProfilePatch) {
    return this.accounts.updateMine(user, body ?? {});
  }
}

@Controller('couriers')
@UseGuards(JwtAuthGuard)
export class CouriersMeController {
  constructor(private readonly accounts: AccountService) {}

  @Get('me')
  get(@CurrentUser() user: JwtPayload) {
    return this.accounts.getMyCourier(user);
  }

  @Patch('me')
  patch(@CurrentUser() user: JwtPayload, @Body() body: { availability?: CourierAvailability }) {
    return this.accounts.updateMyCourier(user, body.availability ?? 'off_duty');
  }
}

@Controller('admin')
@UseGuards(JwtAuthGuard)
export class AdminAccountsController {
  constructor(private readonly accounts: AccountService) {}

  @Get('zone-admins')
  @UseGuards(SuperAdminGuard)
  listZoneAdmins(@CurrentUser() user: JwtPayload) {
    return this.accounts.listZoneAdmins(user);
  }

  @Post('zone-admins')
  @UseGuards(SuperAdminGuard)
  createZoneAdmin(@CurrentUser() user: JwtPayload, @Body() body: CreateZoneAdminInput) {
    return this.accounts.createZoneAdmin(user, body);
  }

  @Patch('zone-admins/:userId')
  @UseGuards(SuperAdminGuard)
  updateZoneAdmin(
    @CurrentUser() user: JwtPayload,
    @Param('userId') userId: string,
    @Body() body: UpdateZoneAdminInput,
  ) {
    return this.accounts.updateZoneAdmin(user, userId, body ?? {});
  }

  @Get('couriers')
  @UseGuards(ZoneAdminGuard)
  listCouriers(@CurrentUser() user: JwtPayload, @Query('zoneId') zoneId?: string) {
    return this.accounts.listCouriers(user, zoneId);
  }

  @Post('couriers')
  @UseGuards(ZoneAdminGuard)
  createCourier(@CurrentUser() user: JwtPayload, @Body() body: CreateCourierInput) {
    return this.accounts.createCourier(user, body);
  }

  @Patch('couriers/:userId')
  @UseGuards(ZoneAdminGuard)
  updateCourier(
    @CurrentUser() user: JwtPayload,
    @Param('userId') userId: string,
    @Body() body: UpdateCourierInput,
  ) {
    return this.accounts.updateCourier(user, userId, body ?? {});
  }
}
