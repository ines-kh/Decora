import { Router } from 'express';

import { checkDatabase } from '../config/db.js';
import { requireAuth } from '../middleware/auth.js';

const router = Router();

// ---------- Public ----------
router.get('/health', async (req, res) => {
  let database = 'ok';
  try {
    await checkDatabase();
  } catch {
    database = 'indisponible';
  }
  res.json({ status: 'ok', database, time: new Date().toISOString() });
});

// ---------- Protégé (token Firebase obligatoire) ----------
router.use(requireAuth);

router.get('/me', (req, res) => res.json(req.user));

export default router;
