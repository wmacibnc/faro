import prisma from '../../lib/prisma';
import { Prisma } from '@prisma/client';

export class PetRepository {
  async create(data: Prisma.PetCreateInput) {
    return prisma.pet.create({ data });
  }

  async findByOwnerId(ownerId: string) {
    return prisma.pet.findMany({
      where: { ownerId },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findById(id: string) {
    return prisma.pet.findUnique({ where: { id } });
  }

  async createAlert(data: Prisma.PetAlertCreateInput) {
    return prisma.petAlert.create({ data });
  }

  async findAlerts() {
    return prisma.petAlert.findMany({
      where: { active: true },
      include: {
        pet: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findNearbyAlerts(lat: number, lng: number, radiusKm: number = 5) {
    // Simple proximity search (in production, use PostGIS)
    const alerts = await prisma.petAlert.findMany({
      where: { active: true },
      include: {
        pet: true,
      },
    });

    // Filter by approximate distance
    return alerts.filter(alert => {
      const distance = this.calculateDistance(
        lat, lng,
        alert.latitude, alert.longitude
      );
      return distance <= radiusKm;
    });
  }

  private calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // Earth's radius in km
    const dLat = this.toRad(lat2 - lat1);
    const dLon = this.toRad(lon2 - lon1);
    const a = 
      Math.sin(dLat/2) * Math.sin(dLat/2) +
      Math.cos(this.toRad(lat1)) * Math.cos(this.toRad(lat2)) * 
      Math.sin(dLon/2) * Math.sin(dLon/2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    return R * c;
  }

  private toRad(deg: number): number {
    return deg * (Math.PI/180);
  }

  async createSighting(data: Prisma.PetSightingCreateInput) {
    return prisma.petSighting.create({ data });
  }

  async findSightings(petId: string) {
    return prisma.petSighting.findMany({
      where: { petId },
      include: {
        user: {
          select: {
            id: true,
            name: true,
          }
        }
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async deactivateAlert(alertId: string) {
    return prisma.petAlert.update({
      where: { id: alertId },
      data: { active: false },
    });
  }
}