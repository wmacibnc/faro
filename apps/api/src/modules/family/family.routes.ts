import { FastifyInstance } from 'fastify';
import prisma from '../../lib/prisma';

export async function familyRoutes(app: FastifyInstance) {
  // Criar família
  app.post('/', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;
    const { name } = request.body;

    const family = await prisma.family.create({
      data: {
        name,
        ownerId: userId,
        members: { create: { userId, role: 'owner' } },
      },
      include: {
        members: { include: { user: { select: { id: true, name: true, email: true } } } },
        owner: { select: { id: true, name: true, email: true } },
      },
    });
    return reply.status(201).send(family);
  });

  // Atualizar família (nome)
  app.put('/:id', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const { id } = request.params;
    const userId = request.user.sub;
    const { name } = request.body;

    const family = await prisma.family.findFirst({
      where: { id, ownerId: userId },
    });
    if (!family) return reply.status(404).send({ error: 'Família não encontrada ou sem permissão' });

    const updated = await prisma.family.update({
      where: { id },
      data: { name },
      include: {
        members: { include: { user: { select: { id: true, name: true, email: true } } } },
        owner: { select: { id: true, name: true, email: true } },
      },
    });
    return reply.send(updated);
  });

  // Listar famílias do usuário
  app.get('/', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;
    const memberships = await prisma.familyMember.findMany({
      where: { userId },
      include: {
        family: {
          include: {
            members: { include: { user: { select: { id: true, name: true, email: true } } } },
            owner: { select: { id: true, name: true, email: true } },
          },
        },
      },
    });
    return reply.send(memberships.map((m) => m.family));
  });

  // Gerar código de convite
  app.post('/:id/invite', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const code = Math.random().toString(36).substring(2, 8).toUpperCase();
    return reply.send({ code });
  });

  // Entrar na família por código
  app.post('/join', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const userId = request.user.sub;
    const { code, familyId } = request.body;

    // Buscar a família (na prática, validaria o código)
    const family = familyId 
      ? await prisma.family.findUnique({ where: { id: familyId } })
      : await prisma.family.findFirst();

    if (!family) return reply.status(404).send({ error: 'Família não encontrada' });

    // Verificar se já é membro
    const existing = await prisma.familyMember.findUnique({
      where: { familyId_userId: { familyId: family.id, userId } },
    });

    if (existing) return reply.status(400).send({ error: 'Você já é membro desta família' });

    await prisma.familyMember.create({
      data: { familyId: family.id, userId, role: 'member' },
    });

    return reply.send({ success: true, familyId: family.id });
  });

  // Remover membro
  app.delete('/:familyId/members/:memberId', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const { familyId, memberId } = request.params;
    const userId = request.user.sub;

    // Verificar se é owner
    const family = await prisma.family.findFirst({
      where: { id: familyId, ownerId: userId },
    });
    if (!family) return reply.status(403).send({ error: 'Apenas o dono pode remover membros' });

    await prisma.familyMember.deleteMany({
      where: { familyId, id: memberId, role: { not: 'owner' } },
    });
    return reply.send({ success: true });
  });

  // Sair da família
  app.post('/:familyId/leave', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    const { familyId } = request.params;
    const userId = request.user.sub;

    await prisma.familyMember.deleteMany({
      where: { familyId, userId, role: { not: 'owner' } },
    });
    return reply.send({ success: true });
  });
}
