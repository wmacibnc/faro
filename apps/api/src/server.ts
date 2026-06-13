import Fastify from 'fastify';
import cors from '@fastify/cors';
import jwt from '@fastify/jwt';
import cookie from '@fastify/cookie';
import dotenv from 'dotenv';
import { authRoutes } from './modules/auth/auth.routes';
import { familyRoutes } from './modules/family/family.routes';
import { checkinRoutes } from './modules/checkin/checkin.routes';
import { petRoutes } from './modules/pet/pet.routes';
import { alertRoutes } from './modules/alert/alert.routes';

dotenv.config();

const server = Fastify({
  logger: true,
});

async function start() {
  await server.register(cors, {
    origin: true,
    credentials: true,
  });

  await server.register(jwt, {
    secret: process.env.JWT_SECRET || 'faro-secret',
  });

  await server.register(cookie, {
    secret: process.env.COOKIE_SECRET || 'cookie-secret',
  });

  server.decorate('authenticate', async function (request: any, reply: any) {
    try {
      await request.jwtVerify();
    } catch (err) {
      reply.status(401).send({ error: 'Unauthorized' });
    }
  });

  // Registrar todas as rotas
  await server.register(authRoutes, { prefix: '/api/auth' });
  await server.register(familyRoutes, { prefix: '/api/families' });
  await server.register(checkinRoutes, { prefix: '/api/checkin' });
  await server.register(petRoutes, { prefix: '/api/pets' });
  await server.register(alertRoutes, { prefix: '/api/alerts' });

  server.get('/api/health', async () => {
    return { status: 'ok', timestamp: new Date().toISOString() };
  });

  try {
    await server.listen({ 
      port: process.env.PORT ? parseInt(process.env.PORT) : 3000,
      host: '0.0.0.0'
    });
    console.log('🚀 Server running on http://localhost:3000');
  } catch (err) {
    server.log.error(err);
    process.exit(1);
  }
}

start();
