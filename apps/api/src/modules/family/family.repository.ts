import prisma from '../../lib/prisma';
import { Prisma } from '@prisma/client';

export class FamilyRepository {
  async create(data: Prisma.FamilyCreateInput) {
    return prisma.family.create({
      data,
      include: {
        members: {
          include: {
            user: {
              select: {
                id: true,
                name: true,
                email: true,
              }
            }
          }
        },
        owner: {
          select: {
            id: true,
            name: true,
            email: true,
          }
        }
      }
    });
  }

  async findById(id: string) {
    return prisma.family.findUnique({
      where: { id },
      include: {
        members: {
          include: {
            user: {
              select: {
                id: true,
                name: true,
                email: true,
              }
            }
          }
        },
        owner: {
          select: {
            id: true,
            name: true,
            email: true,
          }
        }
      }
    });
  }

  async findByUserId(userId: string) {
    const memberships = await prisma.familyMember.findMany({
      where: { userId },
      include: {
        family: {
          include: {
            members: {
              include: {
                user: {
                  select: {
                    id: true,
                    name: true,
                    email: true,
                  }
                }
              }
            },
            owner: {
              select: {
                id: true,
                name: true,
                email: true,
              }
            }
          }
        }
      }
    });

    return memberships.map(m => m.family);
  }

  async addMember(familyId: string, userId: string, role: string = 'member') {
    return prisma.familyMember.create({
      data: {
        familyId,
        userId,
        role,
      },
    });
  }

  async isMember(familyId: string, userId: string) {
    const member = await prisma.familyMember.findUnique({
      where: {
        familyId_userId: {
          familyId,
          userId,
        }
      }
    });
    return !!member;
  }
}