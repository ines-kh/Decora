/** Erreur métier avec code HTTP et message lisible par l'utilisateur. */
export class AppError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

export function notFound(req, res) {
  res.status(404).json({ message: `Route introuvable : ${req.method} ${req.originalUrl}` });
}

// eslint-disable-next-line no-unused-vars
export function errorHandler(err, req, res, next) {
  if (err instanceof AppError) {
    return res.status(err.status).json({ message: err.message });
  }
  if (err.name === 'MulterError') {
    const msg = err.code === 'LIMIT_FILE_SIZE' ? 'Fichier trop volumineux (8 Mo maximum).' : 'Fichier invalide.';
    return res.status(400).json({ message: msg });
  }
  if (err.code === 'ECONNREFUSED' || err.code === 'ER_ACCESS_DENIED_ERROR' || err.code === 'ER_BAD_DB_ERROR') {
    console.error('[DB]', err.message);
    return res.status(503).json({ message: 'Base de données indisponible.' });
  }
  console.error(err);
  res.status(500).json({ message: 'Erreur interne du serveur.' });
}
