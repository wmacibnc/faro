import { FastifyRequest, FastifyReply } from 'fastify';
import { AuthService } from './auth.service';
import { RegisterDTO, LoginDTO } from './auth.dto';

const authService = new AuthService();

export class AuthController {
  async register(request: FastifyRequest, reply: FastifyReply) {
    try {
      const body = RegisterDTO.parse(request.body);
      const user = await authService.register(body);
      
      const token = await reply.jwtSign(
        { sub: user.id, email: user.email },
        { expiresIn: '7d' }
      );

      return reply.status(201).send({ user, token });
    } catch (error: any) {
      if (error.name === 'ZodError') {
        return reply.status(400).send({ error: error.errors });
      }
      return reply.status(400).send({ error: error.message });
    }
  }

  async login(request: FastifyRequest, reply: FastifyReply) {
    try {
      const body = LoginDTO.parse(request.body);
      const user = await authService.login(body);
      
      const token = await reply.jwtSign(
        { sub: user.id, email: user.email },
        { expiresIn: '7d' }
      );

      return reply.status(200).send({ user, token });
    } catch (error: any) {
      return reply.status(401).send({ error: error.message });
    }
  }

  async me(request: FastifyRequest, reply: FastifyReply) {
    try {
      const userId = (request as any).user.sub;
      const user = await authService.getMe(userId);
      return reply.status(200).send({ user });
    } catch (error: any) {
      return reply.status(404).send({ error: error.message });
    }
  }
}