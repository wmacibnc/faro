import { FastifyRequest, FastifyReply } from 'fastify';
import { SOSService } from './sos.service';
import { CreateSOSDTO } from './sos.dto';

const sosService = new SOSService();

export class SOSController {
  async create(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = CreateSOSDTO.parse(request.body);
      const sos = await sosService.createSOS(userId, body);
      return reply.status(201).send(sos);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async history(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const history = await sosService.getHistory(userId);
      return reply.status(200).send(history);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }
}