import { scoreRepository } from '../repositories/score.repository.js';

export const scoreController = {
  async create(req, res) {
    const { level, score, stars, durationS } = req.body;
    const id = await scoreRepository.create(req.user.uid, { level, score, stars, durationS });
    res.status(201).json({ id });
  },

  async leaderboard(req, res) {
    const level = req.query.level ? Number(req.query.level) : null;
    res.json(await scoreRepository.leaderboard(level));
  },

  async mine(req, res) {
    const [levels, totals] = await Promise.all([
      scoreRepository.bestByUser(req.user.uid),
      scoreRepository.totals(req.user.uid),
    ]);
    res.json({ levels, ...totals });
  },
};
