import { Router } from 'express';
import { register, login, googleLogin, saveEmergencyPhone } from '../controllers/authController.js';
import { requireAuth } from '../../middlewares/auth.js';
const router = Router();
router.post('/register', register);
router.post('/login', login);
router.post('/google', googleLogin);
router.patch('/emergency-phone', requireAuth, saveEmergencyPhone);
export default router;
