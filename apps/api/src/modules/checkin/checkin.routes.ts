import { FastifyInstance } from 'fastify';
import prisma from '../../lib/prisma';

export async function checkinRoutes(app: FastifyInstance) {
  // Criar check-in
  app.post('/', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    try {
      const userId = request.user.sub;
      const { status } = request.body;

      if (!['good', 'normal', 'help'].includes(status)) {
        return reply.status(400).send({ error: 'Status inválido' });
      }

      // Verificar se já fez check-in hoje
      const today = new Date();
      today.setHours(0, 0, 0, 0);
      
      const existingCheckin = await prisma.checkin.findFirst({
        where: {
          userId,
          createdAt: { gte: today },
        },
      });

      if (existingCheckin) {
        return reply.status(400).send({ error: 'Check-in já realizado hoje' });
      }

      const checkin = await prisma.checkin.create({
        data: { userId, status },
      });

      return reply.status(201).send(checkin);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  });

  // Verificar check-in de hoje
  app.get('/today', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    try {
      const userId = request.user.sub;
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      const checkin = await prisma.checkin.findFirst({
        where: {
          userId,
          createdAt: { gte: today },
        },
        orderBy: { createdAt: 'desc' },
      });

      return reply.status(200).send(checkin);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  });

  // Histórico
  app.get('/history', { preHandler: [app.authenticate] }, async (request: any, reply) => {
    try {
      const userId = request.user.sub;
      const date = new Date();
      date.setDate(date.getDate() - 30);

      const checkins = await prisma.checkin.findMany({
        where: {
          userId,
          createdAt: { gte: date },
        },
        orderBy: { createdAt: 'desc' },
      });

      return reply.status(200).send(checkins);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  });
}
