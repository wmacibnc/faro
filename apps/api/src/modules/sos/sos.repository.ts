import prisma from '../../lib/prisma';

export class SOSRepository {
  async create(userId: string, data: {
    latitude: number;
    longitude: number;
    battery: number;
  }) {
    return prisma.sOSAlert.create({
      data: {
        userId,
        ...data,
      },
    });
  }

  async getHistory(userId: string) {
    return prisma.sOSAlert.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
  }

  async getFamilyMembers(userId: string) {
    const memberships = await prisma.familyMember.findMany({
      where: { userId },
      include: {
        family: {
          include: {
            members: {
              where: {
                userId: { not: userId }
              },
              include: {
                user: true
              }
            }
          }
        }
      }
    });

    return memberships.flatMap(m => m.family.members.map(member => member.user));
  }
}