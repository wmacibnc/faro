import { FastifyRequest, FastifyReply } from 'fastify';
import { FamilyService } from './family.service';
import { CreateFamilyDTO, JoinFamilyDTO } from './family.dto';

const familyService = new FamilyService();

export class FamilyController {
  async create(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = CreateFamilyDTO.parse(request.body);
      const family = await familyService.createFamily(body, userId);
      return reply.status(201).send(family);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async list(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const families = await familyService.getFamilies(userId);
      return reply.status(200).send(families);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async invite(request: FastifyRequest, reply: FastifyReply) {
    try {
      const { familyId } = request.params as any;
      const code = await familyService.generateInviteCode(familyId);
      return reply.status(200).send(code);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async join(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = JoinFamilyDTO.parse(request.body);
      const result = await familyService.joinFamily(body, userId);
      return reply.status(200).send(result);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }
}