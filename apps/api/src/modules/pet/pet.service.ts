import { PetRepository } from './pet.repository';
import { CreatePetInput, CreatePetAlertInput, CreatePetSightingInput } from './pet.dto';

export class PetService {
  private repository = new PetRepository();

  async createPet(ownerId: string, input: CreatePetInput) {
    return this.repository.create({
      ...input,
      owner: {
        connect: { id: ownerId }
      }
    });
  }

  async getPets(ownerId: string) {
    return this.repository.findByOwnerId(ownerId);
  }

  async createAlert(userId: string, input: CreatePetAlertInput) {
    const pet = await this.repository.findById(input.petId);
    if (!pet) {
      throw new Error('Pet not found');
    }

    if (pet.ownerId !== userId) {
      throw new Error('Not authorized');
    }

    return this.repository.createAlert({
      ...input,
      pet: {
        connect: { id: input.petId }
      }
    });
  }

  async getAlerts(lat?: number, lng?: number) {
    if (lat && lng) {
      return this.repository.findNearbyAlerts(lat, lng);
    }
    return this.repository.findAlerts();
  }

  async createSighting(userId: string, input: CreatePetSightingInput) {
    return this.repository.createSighting({
      ...input,
      pet: {
        connect: { id: input.petId }
      },
      user: {
        connect: { id: userId }
      }
    });
  }

  async getSightings(petId: string) {
    return this.repository.findSightings(petId);
  }
}