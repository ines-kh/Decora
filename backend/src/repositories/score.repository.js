import { query } from '../config/db.js';

export const scoreRepository = {
  async create(uid, { level, score, durationS }) {
    const res = await query(
      'INSERT INTO game_scores (user_id, level, score, duration_s) VALUES (?, ?, ?, ?)',
      [uid, level, score, durationS ?? null],
    );
    return res.insertId;
  },

  /** Classement : meilleur score par joueur (JOIN + GROUP BY). */
  async leaderboard(level, limit = 10) {
    const params = [];
    let filter = '';
    if (level) { filter = 'WHERE g.level = ?'; params.push(level); }
    return query(
      `SELECT u.id AS user_id, u.display_name, u.photo_url, MAX(g.score) AS best_score, COUNT(g.id) AS games
       FROM game_scores g JOIN users u ON u.id = g.user_id
       ${filter}
       GROUP BY u.id, u.display_name, u.photo_url
       ORDER BY best_score DESC
       LIMIT ${Number(limit)}`,
      params,
    );
  },

  async bestByUser(uid) {
    return query(
      'SELECT level, MAX(score) AS best_score FROM game_scores WHERE user_id = ? GROUP BY level ORDER BY level',
      [uid],
    );
  },
};
