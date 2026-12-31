import { userRepository } from '../repositories/user.repository.js';

export const userController = {
  /** Appelé par l'app après la connexion ou la modification du profil. */
  async sync(req, res) {
    const { displayName, photoUrl, role } = req.body;
    await userRepository.upsert({
      uid: req.user.uid,
      email: req.user.email,
      displayName: displayName ?? req.user.name,
      photoUrl: photoUrl ?? req.user.picture,
    });
    // Le rôle est choisi à l'inscription dans Firebase ; l'app le déclare ici pour les routes réservées au vendeur.
    if (role) await userRepository.setRole(req.user.uid, role);
    res.json(await userRepository.findById(req.user.uid));
  },

  async stats(req, res) {
    res.json(await userRepository.stats(req.user.uid));
  },
};
