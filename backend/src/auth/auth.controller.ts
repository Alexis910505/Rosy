import { Controller, Post, Body, UseGuards, Get, Param } from '@nestjs/common';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { Public } from '../common/decorators/public.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Public()
  @Get('business/count')
  async getBusinessCount() {
    return { count: await this.authService.getBusinessCount() };
  }

  @Public()
  @Get('businesses')
  async getAllBusinesses() {
    return this.authService.getAllBusinesses();
  }

  @Public()
  @Get('business/:code')
  async getBusinessByCode(@Param('code') code: string) {
    return this.authService.findBusinessByCode(code);
  }

  @Public()
  @Post('register')
  async register(@Body() registerDto: RegisterDto) {
    return this.authService.register(registerDto);
  }

  @Public()
  @Post('login')
  async login(@Body() loginDto: LoginDto) {
    return this.authService.login(loginDto);
  }

  @UseGuards(JwtAuthGuard)
  @Get('me')
  async getMe(@CurrentUser() user: any) {
    return this.authService.getUserWithBusiness(user.id);
  }

  @Public()
  @Post('staff/login')
  async loginStaff(
    @Body() body: { email: string; password: string; business_code?: string },
  ) {
    return this.authService.loginStaff(
      body.email,
      body.password,
      body.business_code,
    );
  }

  @Public()
  @Post('super-admin/create')
  async createSuperAdmin(
    @Body() body: { email: string; password: string; name: string },
  ) {
    return this.authService.createSuperAdmin(
      body.email,
      body.password,
      body.name,
    );
  }
}

