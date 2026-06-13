import { FastifyRequest, FastifyReply } from 'fastify';
import { CheckinService } from './checkin.service';
import { CreateCheckinDTO } from './checkin.dto';

const checkinService = new CheckinService();

export class CheckinController {
  async create(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = CreateCheckinDTO.parse(request.body);
      const checkin = await checkinService.createCheckin(userId, body);
      return reply.status(201).send(checkin);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async today(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const checkin = await checkinService.getTodayStatus(userId);
      return reply.status(200).send(checkin);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async history(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const history = await checkinService.getHistory(userId);
      return reply.status(200).send(history);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }
}