import { userRepository } from '../repositories/user.repository.js';

/** Réserve une route aux comptes vendeurs (le rôle est lu dans la table `users`). */
export async function requireSeller(req, res, next) {
  const role = await userRepository.findRole(req.user.uid);
  if (role !== 'seller') {
    return res.status(403).json({ message: 'Action réservée aux vendeurs.' });
  }
  next();
}
