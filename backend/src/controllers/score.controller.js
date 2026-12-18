import { scoreRepository } from '../repositories/score.repository.js';

export const scoreController = {
  async create(req, res) {
    const { level, score, durationS } = req.body;
    const id = await scoreRepository.create(req.user.uid, { level, score, durationS });
    res.status(201).json({ id });
  },

  async leaderboard(req, res) {
    const level = req.query.level ? Number(req.query.level) : null;
    res.json(await scoreRepository.leaderboard(level));
  },

  async mine(req, res) {
    res.json(await scoreRepository.bestByUser(req.user.uid));
  },
};
