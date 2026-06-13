import { z } from 'zod';

export const CreatePetDTO = z.object({
  name: z.string().min(2).max(50),
  photoUrl: z.string().url().optional(),
  breed: z.string().optional(),
  color: z.string().optional(),
  notes: z.string().optional(),
});

export const CreatePetAlertDTO = z.object({
  petId: z.string(),
  latitude: z.number(),
  longitude: z.number(),
  message: z.string().optional(),
});

export const CreatePetSightingDTO = z.object({
  petId: z.string(),
  latitude: z.number(),
  longitude: z.number(),
  photoUrl: z.string().url().optional(),
  notes: z.string().optional(),
});

export type CreatePetInput = z.infer<typeof CreatePetDTO>;
export type CreatePetAlertInput = z.infer<typeof CreatePetAlertDTO>;
export type CreatePetSightingInput = z.infer<typeof CreatePetSightingDTO>;