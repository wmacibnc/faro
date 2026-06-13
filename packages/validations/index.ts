export const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export const validateEmail = (email: string): boolean => {
  return emailRegex.test(email);
};

export const validatePassword = (password: string): string | null => {
  if (password.length < 8) {
    return 'A senha deve ter pelo menos 8 caracteres';
  }
  if (!/[A-Z]/.test(password)) {
    return 'A senha deve conter pelo menos uma letra maiúscula';
  }
  if (!/[0-9]/.test(password)) {
    return 'A senha deve conter pelo menos um número';
  }
  return null;
};

export const validateName = (name: string): string | null => {
  if (name.length < 2) {
    return 'O nome deve ter pelo menos 2 caracteres';
  }
  if (name.length > 100) {
    return 'O nome deve ter no máximo 100 caracteres';
  }
  return null;
};