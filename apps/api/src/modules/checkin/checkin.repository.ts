import prisma from '../../lib/prisma';

export class CheckinRepository {
  async create(userId: string, status: string) {
    return prisma.checkin.create({
      data: {
        userId,
        status,
      },
    });
  }

  async getTodayCheckin(userId: string) {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    
    return prisma.checkin.findFirst({
      where: {
        userId,
        createdAt: {
          gte: today,
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }

  async getHistory(userId: string, days: number = 30) {
    const date = new Date();
    date.setDate(date.getDate() - days);

    return prisma.checkin.findMany({
      where: {
        userId,
        createdAt: {
          gte: date,
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }
}