import { FastifyInstance } from 'fastify';
import prisma from '../../lib/prisma';

export async function petRoutes(app: FastifyInstance) {
  // Listar pets do usuário E da família
  app.get('/', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;

    // Buscar famílias do usuário
    const memberships = await prisma.familyMember.findMany({
      where: { userId },
      select: { familyId: true },
    });
    const familyIds = memberships.map(m => m.familyId);

    // Buscar IDs dos membros da família
    const familyMembers = await prisma.familyMember.findMany({
      where: { familyId: { in: familyIds } },
      select: { userId: true },
    });
    const familyUserIds = familyMembers.map(m => m.userId);

    // Buscar pets do usuário e da família
    const pets = await prisma.pet.findMany({
      where: {
        OR: [
          { ownerId: userId },
          { ownerId: { in: familyUserIds } },
        ],
      },
      include: {
        owner: { select: { id: true, name: true } },
      },
      orderBy: { createdAt: 'desc' },
    });

    return reply.send(pets);
  });

  // Criar pet
  app.post('/', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;
    const { name, breed, color, notes, familyId } = request.body;
    
    const pet = await prisma.pet.create({
      data: { name, breed, color, notes, ownerId: userId },
    });

    return reply.status(201).send(pet);
  });

  // Atualizar pet
  app.put('/:id', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const { id } = request.params;
    const userId = request.user.sub;
    const { name, breed, color, notes } = request.body;

    const pet = await prisma.pet.findFirst({ where: { id, ownerId: userId } });
    if (!pet) return reply.status(404).send({ error: 'Pet não encontrado' });

    const updated = await prisma.pet.update({
      where: { id },
      data: {
        ...(name !== undefined && { name }),
        ...(breed !== undefined && { breed }),
        ...(color !== undefined && { color }),
        ...(notes !== undefined && { notes }),
      },
    });
    return reply.send(updated);
  });

  // Deletar pet
  app.delete('/:id', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const { id } = request.params;
    const userId = request.user.sub;

    const pet = await prisma.pet.findFirst({ where: { id, ownerId: userId } });
    if (!pet) return reply.status(404).send({ error: 'Pet não encontrado' });

    await prisma.petAlert.deleteMany({ where: { petId: id } });
    await prisma.pet.delete({ where: { id } });
    return reply.send({ success: true });
  });

  // Criar alerta de pet perdido
  app.post('/alert', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;
    const { petId, latitude, longitude, message } = request.body;

    const pet = await prisma.pet.findFirst({ where: { id: petId, ownerId: userId } });
    if (!pet) return reply.status(404).send({ error: 'Pet não encontrado' });

    // Verificar se já existe alerta ativo para este pet
    const existingAlert = await prisma.petAlert.findFirst({
      where: { petId, active: true },
    });

    if (existingAlert) {
      return reply.status(400).send({ error: 'Já existe um alerta ativo para este pet. Cancele o anterior primeiro.' });
    }

    const alert = await prisma.petAlert.create({
      data: { petId, latitude, longitude, message },
    });
    return reply.status(201).send(alert);
  });

  // Listar alertas (todos, incluindo da família)
  app.get('/alerts', { preHandler: [app.authenticate] }, async (request: any, reply) => {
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

    // Pets da família
    const familyPets = await prisma.pet.findMany({
      where: { ownerId: { in: familyUserIds } },
      select: { id: true },
    });
    const familyPetIds = familyPets.map(p => p.id);

    const alerts = await prisma.petAlert.findMany({
      where: {
        petId: { in: familyPetIds },
      },
      include: {
        pet: { include: { owner: { select: { id: true, name: true } } } },
      },
      orderBy: { createdAt: 'desc' },
    });

    return reply.send(alerts);
  });

  // Cancelar alerta (POST em vez de PUT para evitar problema de body vazio)
  app.post('/alert/:id/cancel', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const { id } = request.params;
    
    try {
      await prisma.petAlert.update({
        where: { id },
        data: { active: false },
      });
      return reply.send({ success: true });
    } catch (e) {
      return reply.status(404).send({ error: 'Alerta não encontrado' });
    }
  });
}
