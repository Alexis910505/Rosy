import { Injectable } from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class UploadsService {
  private readonly uploadsDir = path.join(process.cwd(), 'uploads', 'logos');

  constructor() {
    // Crear directorio si no existe
    if (!fs.existsSync(this.uploadsDir)) {
      fs.mkdirSync(this.uploadsDir, { recursive: true });
    }
  }

  // Este método ya no es necesario con diskStorage, pero lo mantenemos por compatibilidad
  async saveLogo(file: Express.Multer.File): Promise<string> {
    const fileName = file.filename;
    return `/uploads/logos/${fileName}`;
  }

  async deleteLogo(logoUrl: string): Promise<void> {
    if (!logoUrl || !logoUrl.startsWith('/uploads/logos/')) {
      return;
    }

    const filePath = path.join(process.cwd(), logoUrl);
    if (fs.existsSync(filePath)) {
      fs.unlinkSync(filePath);
    }
  }
}

