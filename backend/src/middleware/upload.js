import multer from 'multer';
import { AppError } from './error.js';

const ALLOWED = ['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'application/pdf', 'text/plain'];

/** Fichiers gardés en mémoire (envoyés ensuite à Gemini / Cloudinary). */
export const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 8 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    if (ALLOWED.includes(file.mimetype)) return cb(null, true);
    cb(new AppError(400, 'Type de fichier non supporté (images, PDF ou texte uniquement).'));
  },
});
