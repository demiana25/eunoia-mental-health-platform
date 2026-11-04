import type { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
export type AuthRequest = Request & { userId?: number };
export function requireAuth(req: AuthRequest, res: Response, next: NextFunction) {
  const token = /^Bearer (.+)$/i.exec(req.headers.authorization || '')?.[1];
  if (!token || !process.env.JWT_SECRET) { res.status(401).json({ message: 'Unauthorized' }); return; }
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET, { algorithms: ['HS256'] });
    if (typeof payload === 'string' || typeof payload.sub !== 'string' || !/^\d+$/.test(payload.sub)) throw Error();
    req.userId = Number(payload.sub); next();
  } catch { res.status(401).json({ message: 'Invalid or expired token' }); }
}
