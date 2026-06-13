import { SOSRepository } from './sos.repository';
import { CreateSOSInput } from './sos.dto';

export class SOSService {
  private repository = new SOSRepository();

  async createSOS(userId: string, input: CreateSOSInput) {
    const sos = await this.repository.create(userId, input);
    
    // Get family members to notify
    const familyMembers = await this.repository.getFamilyMembers(userId);
    
    // TODO: Send push notifications to family members
    // This will be implemented with FCM
    
    return sos;
  }

  async getHistory(userId: string) {
    return this.repository.getHistory(userId);
  }
}