import { z } from 'zod';

export const CreateFamilyDTO = z.object({
  name: z.string().min(2).max(100),
});

export const JoinFamilyDTO = z.object({
  code: z.string().length(6),
});

export type CreateFamilyInput = z.infer<typeof CreateFamilyDTO>;
export type JoinFamilyInput = z.infer<typeof JoinFamilyDTO>;