export type UserRecord = { id: number; name: string; email: string; passwordHash: string | null; emergencyPhone: string | null; googleId: string | null };
export interface UserRepository {
  findByEmail(email: string): Promise<UserRecord | null>;
  findByGoogleId(googleId: string): Promise<UserRecord | null>;
  create(data: { name: string; email: string; passwordHash?: string; emergencyPhone?: string; googleId?: string }): Promise<UserRecord>;
  update(id: number, data: { googleId?: string; emergencyPhone?: string }): Promise<UserRecord>;
}
