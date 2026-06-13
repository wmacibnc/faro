export interface UserDTO {
  id: string;
  name: string;
  email: string;
  createdAt: string;
}

export interface FamilyDTO {
  id: string;
  name: string;
  ownerId: string;
  owner?: UserDTO;
  members?: FamilyMemberDTO[];
  createdAt: string;
}

export interface FamilyMemberDTO {
  id: string;
  familyId: string;
  userId: string;
  role: 'owner' | 'admin' | 'member';
  user?: UserDTO;
}

export interface CheckinDTO {
  id: string;
  userId: string;
  status: 'good' | 'normal' | 'help';
  createdAt: string;
}

export interface SOSAlertDTO {
  id: string;
  userId: string;
  latitude: number;
  longitude: number;
  battery: number;
  createdAt: string;
}

export interface PetDTO {
  id: string;
  ownerId: string;
  name: string;
  photoUrl?: string;
  breed?: string;
  color?: string;
  notes?: string;
  createdAt: string;
}

export interface PetAlertDTO {
  id: string;
  petId: string;
  latitude: number;
  longitude: number;
  message?: string;
  active: boolean;
  createdAt: string;
  pet?: PetDTO;
}

export interface PetSightingDTO {
  id: string;
  petId: string;
  userId: string;
  latitude: number;
  longitude: number;
  photoUrl?: string;
  notes?: string;
  createdAt: string;
}