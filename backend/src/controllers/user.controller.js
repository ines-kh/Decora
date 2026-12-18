import { userRepository } from '../repositories/user.repository.js';

export const userController = {
  /** Appelé par l'app après la connexion ou la modification du profil. */
  async sync(req, res) {
    const { displayName, photoUrl } = req.body;
    await userRepository.upsert({
      uid: req.user.uid,
      email: req.user.email,
      displayName: displayName ?? req.user.name,
      photoUrl: photoUrl ?? req.user.picture,
    });
    res.json(await userRepository.findById(req.user.uid));
  },

  async stats(req, res) {
    res.json(await userRepository.stats(req.user.uid));
  },
};
