import { FastifyRequest, FastifyReply } from 'fastify';
import { PetService } from './pet.service';
import { CreatePetDTO, CreatePetAlertDTO, CreatePetSightingDTO } from './pet.dto';

const petService = new PetService();

export class PetController {
  async create(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = CreatePetDTO.parse(request.body);
      const pet = await petService.createPet(userId, body);
      return reply.status(201).send(pet);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async list(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const pets = await petService.getPets(userId);
      return reply.status(200).send(pets);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async createAlert(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = CreatePetAlertDTO.parse(request.body);
      const alert = await petService.createAlert(userId, body);
      return reply.status(201).send(alert);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async getAlerts(request: FastifyRequest, reply: FastifyReply) {
    try {
      const query = request.query as any;
      const lat = query.lat ? parseFloat(query.lat) : undefined;
      const lng = query.lng ? parseFloat(query.lng) : undefined;
      const alerts = await petService.getAlerts(lat, lng);
      return reply.status(200).send(alerts);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async createSighting(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const body = CreatePetSightingDTO.parse(request.body);
      const sighting = await petService.createSighting(userId, body);
      return reply.status(201).send(sighting);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }

  async getSightings(request: FastifyRequest, reply: FastifyReply) {
    try {
      const { petId } = request.params as any;
      const sightings = await petService.getSightings(petId);
      return reply.status(200).send(sightings);
    } catch (error: any) {
      return reply.status(400).send({ error: error.message });
    }
  }
}