import { FamilyRepository } from './family.repository';
import { CreateFamilyInput, JoinFamilyInput } from './family.dto';

export class FamilyService {
  private repository = new FamilyRepository();

  async createFamily(input: CreateFamilyInput, ownerId: string) {
    const family = await this.repository.create({
      name: input.name,
      owner: {
        connect: { id: ownerId }
      },
      members: {
        create: {
          userId: ownerId,
          role: 'owner'
        }
      }
    });

    return family;
  }

  async getFamilies(userId: string) {
    return this.repository.findByUserId(userId);
  }

  async getFamilyById(familyId: string) {
    return this.repository.findById(familyId);
  }

  async generateInviteCode(familyId: string) {
    // Generate a 6-character code
    const code = Math.random().toString(36).substring(2, 8).toUpperCase();
    // In production, save this code with expiration
    return { code, familyId };
  }

  async joinFamily(input: JoinFamilyInput, userId: string) {
    // In production, validate the invite code against stored codes
    const family = await this.repository.findById(input.code);
    if (!family) {
      throw new Error('Invalid invite code');
    }

    const isMember = await this.repository.isMember(input.code, userId);
    if (isMember) {
      throw new Error('Already a member of this family');
    }

    await this.repository.addMember(input.code, userId);
    return { success: true, familyId: input.code };
  }
}