import { z } from 'zod';

export const CreateCheckinDTO = z.object({
  status: z.enum(['good', 'normal', 'help']),
});

export type CreateCheckinInput = z.infer<typeof CreateCheckinDTO>;