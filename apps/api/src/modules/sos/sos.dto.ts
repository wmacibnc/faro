import { z } from 'zod';

export const CreateSOSDTO = z.object({
  latitude: z.number(),
  longitude: z.number(),
  battery: z.number().min(0).max(100),
});

export type CreateSOSInput = z.infer<typeof CreateSOSDTO>;