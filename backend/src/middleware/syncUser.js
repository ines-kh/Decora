import { userRepository } from '../repositories/user.repository.js';

const known = new Set();

/**
 * Garantit que l'utilisateur Firebase existe dans la table MySQL `users`
 * (nécessaire pour les clés étrangères). Une seule requête par utilisateur
 * et par démarrage du serveur.
 */
export async function syncUser(req, res, next) {
  const { uid, email, name, picture } = req.user;
  if (!known.has(uid)) {
    await userRepository.upsert({ uid, email, displayName: name, photoUrl: picture });
    known.add(uid);
  }
  next();
}
