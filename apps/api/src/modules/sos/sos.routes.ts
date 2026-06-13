import { FastifyInstance } from 'fastify';
import { SOSController } from './sos.controller';

export async function sosRoutes(app: FastifyInstance) {
  const controller = new SOSController();

  app.post('/', { preHandler: [app.authenticate] }, controller.create.bind(controller));
  app.get('/history', { preHandler: [app.authenticate] }, controller.history.bind(controller));
}