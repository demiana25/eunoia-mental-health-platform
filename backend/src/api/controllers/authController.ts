import type { Request, Response, NextFunction } from 'express';
import { AuthUseCases } from '../../application/use-cases/AuthUseCases.js';
import { PrismaUserRepository } from '../../infrastructure/repositories/PrismaUserRepository.js';
import { registerSchema, loginSchema, googleSchema, phoneSchema } from '../../validators/authSchemas.js';
import type { AuthRequest } from '../../middlewares/auth.js';
const auth = new AuthUseCases(new PrismaUserRepository());
const handle = (fn: (req: Request) => Promise<unknown>, status = 200) => async (req: Request, res: Response, next: NextFunction) => {
  try { res.status(status).json(await fn(req)); } catch (err) { next(err); }
};
export const register = handle(req => auth.register(registerSchema.parse(req.body)), 201);
export const login = handle(req => auth.login(loginSchema.parse(req.body)));
export const googleLogin = handle(req => auth.googleLogin(googleSchema.parse(req.body).idToken));
export const saveEmergencyPhone = handle(req => auth.saveEmergencyPhone((req as AuthRequest).userId!, phoneSchema.parse(req.body).emergencyPhone));
