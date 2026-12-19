import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { JwtPayload } from '../auth/auth.types';
import { CurrentUser } from '../auth/current-user.decorator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { SuperAdminGuard } from '../common/guards/super-admin.guard';
import { ZoneAdminGuard } from '../common/guards/zone-admin.guard';
import { NewZone } from './zone.repository';
import { ZonesService } from './zones.service';

@Controller('zones')
@UseGuards(JwtAuthGuard)
export class ZonesController {
  constructor(private readonly zones: ZonesService) {}

  @Get()
  list(@CurrentUser() user: JwtPayload) {
    return this.zones.list(user);
  }

  @Get('contains')
  async contains(@Query('lat') lat?: string, @Query('lng') lng?: string) {
    const zone = await this.zones.findContaining(Number(lat), Number(lng));
    return { zone };
  }

  @Get(':id/team')
  @UseGuards(ZoneAdminGuard)
  team(@Param('id') id: string) {
    return this.zones.teamSkeleton(id);
  }

  @Get(':id')
  get(@CurrentUser() user: JwtPayload, @Param('id') id: string) {
    return this.zones.get(user, id);
  }

  @Post()
  @UseGuards(SuperAdminGuard)
  create(@CurrentUser() user: JwtPayload, @Body() body: NewZone) {
    return this.zones.create(user, body);
  }

  @Patch(':id')
  @UseGuards(SuperAdminGuard)
  update(@CurrentUser() user: JwtPayload, @Param('id') id: string, @Body() body: Partial<NewZone>) {
    return this.zones.update(user, id, body);
  }
}
