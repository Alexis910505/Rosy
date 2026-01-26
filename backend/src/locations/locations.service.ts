import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Location } from '../entities/location.entity';

@Injectable()
export class LocationsService {
  constructor(
    @InjectRepository(Location)
    private locationRepository: Repository<Location>,
  ) {}

  async create(createLocationDto: any, businessId: string) {
    const location = this.locationRepository.create({
      ...createLocationDto,
      business_id: businessId,
    });

    return this.locationRepository.save(location);
  }

  async findAll(businessId: string) {
    return this.locationRepository.find({
      where: { business_id: businessId },
      order: { name: 'ASC' },
    });
  }

  async findActive(businessId: string) {
    return this.locationRepository.find({
      where: { business_id: businessId, is_active: true },
      order: { name: 'ASC' },
    });
  }

  async findOne(id: string, businessId: string) {
    const location = await this.locationRepository.findOne({
      where: { id, business_id: businessId },
    });

    if (!location) {
      throw new NotFoundException('Location not found');
    }

    return location;
  }

  async update(id: string, updateData: any, businessId: string) {
    const location = await this.findOne(id, businessId);
    Object.assign(location, updateData);
    return this.locationRepository.save(location);
  }

  async remove(id: string, businessId: string) {
    const location = await this.findOne(id, businessId);
    await this.locationRepository.remove(location);
    return { message: 'Location deleted successfully' };
  }
}

