import { Router } from 'express';
import multer from 'multer';
import { body, param, query } from 'express-validator';
import { ipKeyGenerator, rateLimit } from 'express-rate-limit';

import { checkDatabase } from '../config/db.js';
import { aiController } from '../controllers/ai.controller.js';
import { catalogController } from '../controllers/catalog.controller.js';
import { chatController } from '../controllers/chat.controller.js';
import { scoreController } from '../controllers/score.controller.js';
import { userController } from '../controllers/user.controller.js';
import { requireAuth } from '../middleware/auth.js';
import { AppError } from '../middleware/error.js';
import { syncUser } from '../middleware/syncUser.js';
import { upload } from '../middleware/upload.js';
import { validate } from '../middleware/validate.js';
import { cloudinaryService } from '../services/cloudinary.service.js';

const router = Router();

const idParam = param('id').isInt({ min: 1 }).withMessage('Identifiant invalide.');

const audioUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 15 * 1024 * 1024 },
  fileFilter: (req, file, cb) =>
    file.mimetype.startsWith('audio/') || file.mimetype === 'application/octet-stream'
      ? cb(null, true)
      : cb(new AppError(400, 'Fichier audio attendu.')),
});

// Limite les appels à l'IA (protège le quota de la clé API)
const aiLimiter = rateLimit({
  windowMs: 60_000,
  limit: 20,
  keyGenerator: (req) => req.user?.uid ?? ipKeyGenerator(req.ip),
  message: { message: 'Trop de demandes à l’assistant. Patiente une minute.' },
});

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
router.use(requireAuth, syncUser);

// Utilisateur
router.post(
  '/users/sync',
  body('displayName').optional({ values: 'null' }).isString().isLength({ max: 100 }),
  body('photoUrl').optional({ values: 'null' }).isURL().withMessage('URL de photo invalide.'),
  validate,
  userController.sync,
);
router.get('/users/me/stats', userController.stats);

// Catalogue
router.get(
  '/catalog',
  query('category').optional().isInt({ min: 1 }),
  query('maxPrice').optional().isFloat({ min: 0 }),
  query('q').optional().isString().isLength({ max: 60 }),
  validate,
  catalogController.list,
);
router.get('/catalog/categories', catalogController.categories);
router.get('/catalog/:id', idParam, validate, catalogController.detail);

// Assistant IA
router.post(
  '/ai/chat',
  aiLimiter,
  upload.single('file'),
  body('message').optional().isString().isLength({ max: 2000 }).withMessage('Message trop long (2000 caractères max).'),
  body('sessionId').optional().isInt({ min: 1 }),
  validate,
  aiController.chat,
);
router.post('/ai/analyze-room', aiLimiter, upload.single('image'), aiController.analyzeRoom);
router.post('/ai/layout', aiLimiter, aiController.layout);
router.post('/ai/transcribe', aiLimiter, audioUpload.single('audio'), aiController.transcribe);
router.get('/ai/analyses', aiController.listAnalyses);
router.delete('/ai/analyses/:id', idParam, validate, aiController.deleteAnalysis);

// Historique des conversations
router.get('/chat/sessions', chatController.listSessions);
router.get('/chat/sessions/:id', idParam, validate, chatController.messages);
router.delete('/chat/sessions/:id', idParam, validate, chatController.deleteSession);

// Scores du jeu
router.post(
  '/scores',
  body('level').isInt({ min: 1, max: 10 }).withMessage('Niveau invalide.'),
  body('score').isInt({ min: 0, max: 100000 }).withMessage('Score invalide.'),
  body('stars').optional().isInt({ min: 1, max: 3 }).withMessage('Étoiles invalides (1 à 3).'),
  body('durationS').optional().isInt({ min: 0, max: 3600 }),
  validate,
  scoreController.create,
);
router.get('/scores/leaderboard', query('level').optional().isInt({ min: 1, max: 10 }), validate, scoreController.leaderboard);
router.get('/scores/me', scoreController.mine);

// Cloudinary : signature pour un envoi sécurisé
router.get('/cloudinary/signature', (req, res) => {
  res.json(cloudinaryService.sign(`decora/${req.user.uid}`));
});

export default router;
