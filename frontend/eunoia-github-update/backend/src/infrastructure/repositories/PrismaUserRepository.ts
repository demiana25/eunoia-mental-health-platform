import { prisma } from '../../config/prisma.js';
import type { UserRepository } from '../../domain/repositories/UserRepository.js';
export class PrismaUserRepository implements UserRepository {
  findByEmail(email: string) { return prisma.user.findUnique({ where: { email } }); }
  findByGoogleId(googleId: string) { return prisma.user.findFirst({ where: { googleId } }); }
  create(data: { name: string; email: string; passwordHash?: string; emergencyPhone?: string; googleId?: string }) { return prisma.user.create({ data }); }
  update(id: number, data: { googleId?: string; emergencyPhone?: string }) { return prisma.user.update({ where: { id }, data }); }
}
