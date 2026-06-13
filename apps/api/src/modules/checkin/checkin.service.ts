import { CheckinRepository } from './checkin.repository';
import { CreateCheckinInput } from './checkin.dto';

export class CheckinService {
  private repository = new CheckinRepository();

  async createCheckin(userId: string, input: CreateCheckinInput) {
    // Check if already checked in today
    const todayCheckin = await this.repository.getTodayCheckin(userId);
    if (todayCheckin) {
      throw new Error('Already checked in today');
    }

    const checkin = await this.repository.create(userId, input.status);
    
    // TODO: Send notification to family members
    // This will be implemented with FCM
    
    return checkin;
  }

  async getTodayStatus(userId: string) {
    return this.repository.getTodayCheckin(userId);
  }

  async getHistory(userId: string) {
    return this.repository.getHistory(userId);
  }
}