import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getHello(): string {
    return 'BeautyStyle API - Sistema de Reservas para Agencias de Belleza';
  }
}

