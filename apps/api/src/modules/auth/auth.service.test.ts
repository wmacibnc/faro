import { describe, it, expect, beforeEach, vi } from 'vitest';
import { AuthService } from './auth.service';
import { AuthRepository } from './auth.repository';
import bcrypt from 'bcryptjs';

vi.mock('./auth.repository');
vi.mock('bcryptjs');

describe('AuthService', () => {
  let authService: AuthService;
  let mockRepository: any;

  beforeEach(() => {
    mockRepository = {
      findByEmail: vi.fn(),
      findById: vi.fn(),
      create: vi.fn(),
    };
    vi.mocked(AuthRepository).mockImplementation(() => mockRepository);
    authService = new AuthService();
  });

  describe('register', () => {
    it('should register a new user', async () => {
      const input = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
      };

      mockRepository.findByEmail.mockResolvedValue(null);
      vi.mocked(bcrypt.hash).mockResolvedValue('hashed_password' as never);
      mockRepository.create.mockResolvedValue({
        id: '1',
        name: input.name,
        email: input.email,
        password: 'hashed_password',
        createdAt: new Date(),
        updatedAt: new Date(),
      });

      const user = await authService.register(input);

      expect(user).toHaveProperty('email', input.email);
      expect(user).not.toHaveProperty('password');
    });

    it('should throw if email already exists', async () => {
      const input = {
        name: 'Test User',
        email: 'existing@example.com',
        password: 'password123',
      };

      mockRepository.findByEmail.mockResolvedValue({ id: '1', ...input });

      await expect(authService.register(input)).rejects.toThrow(
        'Email already registered'
      );
    });
  });

  describe('login', () => {
    it('should login with valid credentials', async () => {
      const input = {
        email: 'test@example.com',
        password: 'password123',
      };

      mockRepository.findByEmail.mockResolvedValue({
        id: '1',
        name: 'Test',
        email: input.email,
        password: 'hashed_password',
      });
      vi.mocked(bcrypt.compare).mockResolvedValue(true as never);

      const user = await authService.login(input);

      expect(user).toHaveProperty('email', input.email);
      expect(user).not.toHaveProperty('password');
    });

    it('should throw with invalid credentials', async () => {
      const input = {
        email: 'test@example.com',
        password: 'wrongpassword',
      };

      mockRepository.findByEmail.mockResolvedValue({
        id: '1',
        name: 'Test',
        email: input.email,
        password: 'hashed_password',
      });
      vi.mocked(bcrypt.compare).mockResolvedValue(false as never);

      await expect(authService.login(input)).rejects.toThrow(
        'Invalid credentials'
      );
    });
  });
});