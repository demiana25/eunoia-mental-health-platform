import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import { ZodError } from 'zod';
import { Prisma } from '@prisma/client';
import authRoutes from './api/routes/authRoutes.js';
import { AuthError } from './application/use-cases/AuthUseCases.js';
const app = express();
app.disable('x-powered-by');
app.use(cors());
app.use(express.json({ limit: '32kb' }));
app.get('/', (_req, res) => res.json({ message: 'EUNOIA API running' }));
app.use('/api/auth', authRoutes);
app.use((err: unknown, _req: express.Request, res: express.Response, _next: express.NextFunction) => {
  if (err instanceof ZodError) { res.status(400).json({ message: 'Validation failed', errors: err.issues.map(i => ({ field: i.path.join('.'), message: i.message })) }); return; }
  if (err instanceof AuthError) { res.status(err.status).json({ message: err.message }); return; }
if (err instanceof Prisma.PrismaClientKnownRequestError && err.code === 'P2002') {
  console.log('P2002 ERROR DETAILS:', err.meta);
  console.log('P2002 MESSAGE:', err.message);

  res.status(409).json({
    message: 'Duplicate value',
    details: err.meta
  });
  return;
}
  console.error(err); res.status(500).json({ message: 'Internal server error' });
});
const port = Number(process.env.PORT || 3000);
app.listen(port, '0.0.0.0', () => console.log(`EUNOIA API running on port ${port}`));
