import { FastifyInstance } from 'fastify';
import prisma from '../../lib/prisma';

export async function alertRoutes(app: FastifyInstance) {
  // Listar todos os alertas (SOS + check-ins de ajuda + pets)
  app.get('/', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;

    // Buscar famílias
    const memberships = await prisma.familyMember.findMany({
      where: { userId },
      select: { familyId: true },
    });
    const familyIds = memberships.map(m => m.familyId);

    // Membros da família
    const familyMembers = await prisma.familyMember.findMany({
      where: { familyId: { in: familyIds } },
      select: { userId: true },
    });
    const familyUserIds = [...new Set([userId, ...familyMembers.map(m => m.userId)])];

    // Alertas SOS
    const sosAlerts = await prisma.sOSAlert.findMany({
      where: { userId: { in: familyUserIds } },
      include: { user: { select: { id: true, name: true } } },
      orderBy: { createdAt: 'desc' },
      take: 20,
    });

    // Check-ins com status "help"
    const helpCheckins = await prisma.checkin.findMany({
      where: {
        userId: { in: familyUserIds },
        status: 'help',
      },
      include: { user: { select: { id: true, name: true } } },
      orderBy: { createdAt: 'desc' },
      take: 20,
    });

    // Alertas de pets da família
    const familyPets = await prisma.pet.findMany({
      where: { ownerId: { in: familyUserIds } },
      select: { id: true },
    });
    const familyPetIds = familyPets.map(p => p.id);

    const petAlerts = await prisma.petAlert.findMany({
      where: {
        petId: { in: familyPetIds },
        active: true,
      },
      include: {
        pet: { include: { owner: { select: { id: true, name: true } } } },
      },
      orderBy: { createdAt: 'desc' },
    });

    // Combinar e formatar
    const allAlerts = [
      ...sosAlerts.map(a => ({
        id: a.id,
        type: 'sos',
        title: '🚨 SOS',
        message: `${a.user.name} enviou um SOS`,
        user: a.user,
        battery: a.battery,
        latitude: a.latitude,
        longitude: a.longitude,
        createdAt: a.createdAt,
      })),
      ...helpCheckins.map(c => ({
        id: c.id,
        type: 'checkin_help',
        title: '⚠️ Precisa de ajuda',
        message: `${c.user.name} marcou que precisa de ajuda`,
        user: c.user,
        createdAt: c.createdAt,
      })),
      ...petAlerts.map(a => ({
        id: a.id,
        type: 'pet_alert',
        title: '🐾 Pet desaparecido',
        message: `${a.pet.name} está desaparecido!`,
        user: a.pet.owner,
        pet: a.pet,
        alertId: a.id,
        active: a.active,
        createdAt: a.createdAt,
      })),
    ].sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

    return reply.send(allAlerts);
  });

  // Check-ins de hoje da família
  app.get('/family-checkins', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    // Famílias
    const memberships = await prisma.familyMember.findMany({
      where: { userId },
      select: { familyId: true },
    });
    const familyIds = memberships.map(m => m.familyId);

    // Membros
    const familyMembers = await prisma.familyMember.findMany({
      where: { familyId: { in: familyIds } },
      select: { userId: true },
    });
    const familyUserIds = familyMembers.map(m => m.userId);

    // Check-ins de hoje
    const checkins = await prisma.checkin.findMany({
      where: {
        userId: { in: familyUserIds },
        createdAt: { gte: today },
      },
      include: { user: { select: { id: true, name: true } } },
    });

    return reply.send(checkins);
  });
}
