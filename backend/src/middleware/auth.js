import { firebaseAuth } from '../config/firebase.js';

/**
 * Vérifie le jeton Firebase envoyé par l'application :
 *   Authorization: Bearer <idToken>
 * Si le jeton est valide, req.user contient { uid, email, name }.
 */
export async function requireAuth(req, res, next) {
  const header = req.headers.authorization ?? '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ message: 'Authentification requise.' });
  }
  try {
    const decoded = await firebaseAuth.verifyIdToken(token);
    if (!decoded.email_verified) {
      return res.status(403).json({ message: 'Email non vérifié.' });
    }
    req.user = { uid: decoded.uid, email: decoded.email, name: decoded.name ?? '', picture: decoded.picture ?? null };
    next();
  } catch {
    res.status(401).json({ message: 'Session expirée ou invalide. Reconnecte-toi.' });
  }
}
