import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { OAuth2Client } from 'google-auth-library';
import type { UserRecord, UserRepository } from '../../domain/repositories/UserRepository.js';

export class AuthError extends Error { constructor(message: string, public status = 400) { super(message); } }
export class AuthUseCases {
  constructor(private readonly repo: UserRepository) {}
  private result(user: UserRecord) {
    const secret = process.env.JWT_SECRET;
    if (!secret || secret.length < 32) throw new Error('JWT_SECRET must be at least 32 characters');
    const token = jwt.sign({ sub: String(user.id) }, secret, { expiresIn: '7d', algorithm: 'HS256' });
    return { token, user: { id: user.id, name: user.name, email: user.email, emergencyPhone: user.emergencyPhone, needsEmergencyPhone: !user.emergencyPhone } };
  }
  async register(data: { name: string; email: string; password: string; emergencyPhone: string }) {
    if (await this.repo.findByEmail(data.email)) throw new AuthError('Email already registered', 409);
    const passwordHash = await bcrypt.hash(data.password, 12);
    const user = await this.repo.create({ name: data.name, email: data.email, passwordHash, emergencyPhone: data.emergencyPhone });
    return this.result(user);
  }
  async login(data: { email: string; password: string }) {
    const user = await this.repo.findByEmail(data.email);
    if (!user?.passwordHash || !(await bcrypt.compare(data.password, user.passwordHash))) throw new AuthError('Invalid email or password', 401);
    return this.result(user);
  }
  async googleLogin(idToken: string) {
    const clientId = process.env.GOOGLE_CLIENT_ID;
    if (!clientId) throw new Error('GOOGLE_CLIENT_ID is missing');
    const ticket = await new OAuth2Client(clientId).verifyIdToken({ idToken, audience: clientId });
    const payload = ticket.getPayload();
    if (!payload?.sub || !payload.email || !payload.email_verified) throw new AuthError('Invalid Google account', 401);
    const email = payload.email.trim().toLowerCase();
    let user = await this.repo.findByGoogleId(payload.sub);
    if (!user) {
      user = await this.repo.findByEmail(email);
      if (user) {
        // Do not silently link a Google identity to an existing password account.
        throw new AuthError('Account exists. Sign in with your password to link Google securely later.', 409);
      }
      user = await this.repo.create({ name: payload.name?.trim() || email.split('@')[0], email, googleId: payload.sub });
    }
    return this.result(user);
  }
  async saveEmergencyPhone(userId: number, emergencyPhone: string) {
    return this.result(await this.repo.update(userId, { emergencyPhone }));
  }
}
