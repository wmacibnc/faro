import bcrypt from 'bcryptjs';
import { AuthRepository } from './auth.repository';
import { RegisterInput, LoginInput } from './auth.dto';

export class AuthService {
  private repository = new AuthRepository();

  async register(input: RegisterInput) {
    const existingUser = await this.repository.findByEmail(input.email);
    if (existingUser) {
      throw new Error('Email already registered');
    }

    const hashedPassword = await bcrypt.hash(input.password, 10);
    
    const user = await this.repository.create({
      email: input.email,
      password: hashedPassword,
      name: input.name,
    });

    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  async login(input: LoginInput) {
    const user = await this.repository.findByEmail(input.email);
    if (!user) {
      throw new Error('Invalid credentials');
    }

    const isValidPassword = await bcrypt.compare(input.password, user.password);
    if (!isValidPassword) {
      throw new Error('Invalid credentials');
    }

    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  async getMe(userId: string) {
    const user = await this.repository.findById(userId);
    if (!user) {
      throw new Error('User not found');
    }

    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }
}