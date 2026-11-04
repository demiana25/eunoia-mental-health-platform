import { z } from 'zod';
const email = z.email().max(255).transform(v => v.trim().toLowerCase());
const password = z.string().min(8).max(72).regex(/[A-Z]/, 'Must contain an uppercase letter').regex(/[a-z]/, 'Must contain a lowercase letter').regex(/[0-9]/, 'Must contain a number');
const phone = z.string().trim().regex(/^\+[1-9]\d{7,14}$/, 'Use international format, e.g. +201001234567');
export const registerSchema = z.object({ name: z.string().trim().min(2).max(100), email, password, emergencyPhone: phone }).strict();
export const loginSchema = z.object({ email, password: z.string().min(1) }).strict();
export const googleSchema = z.object({ idToken: z.string().min(1) }).strict();
export const phoneSchema = z.object({ emergencyPhone: phone }).strict();
