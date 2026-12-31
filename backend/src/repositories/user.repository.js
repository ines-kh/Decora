import { query } from '../config/db.js';

export const userRepository = {
  /** Crée l'utilisateur ou met à jour ses infos (INSERT ... ON DUPLICATE KEY UPDATE). */
  async upsert({ uid, email, displayName, photoUrl }) {
    await query(
      `INSERT INTO users (id, email, display_name, photo_url, last_login_at)
       VALUES (?, ?, ?, ?, NOW())
       ON DUPLICATE KEY UPDATE email = VALUES(email), display_name = VALUES(display_name),
         photo_url = VALUES(photo_url), last_login_at = NOW()`,
      [uid, email, displayName ?? null, photoUrl ?? null],
    );
  },

  async findById(uid) {
    const rows = await query('SELECT id, email, display_name, photo_url, role, created_at FROM users WHERE id = ?', [uid]);
    return rows[0] ?? null;
  },

  /** Rôle du compte (« client » ou « seller »). Un compte inconnu est un client. */
  async findRole(uid) {
    const rows = await query('SELECT role FROM users WHERE id = ?', [uid]);
    return rows[0]?.role ?? 'client';
  },

  async setRole(uid, role) {
    await query('UPDATE users SET role = ? WHERE id = ?', [role, uid]);
  },

  /** Statistiques de l'utilisateur (sous-requêtes agrégées). */
  async stats(uid) {
    const rows = await query(
      `SELECT
         (SELECT COUNT(*) FROM chat_sessions WHERE user_id = ?) AS conversations,
         (SELECT COUNT(*) FROM chat_messages m JOIN chat_sessions s ON s.id = m.session_id
            WHERE s.user_id = ? AND m.role = 'user') AS questions,
         (SELECT COUNT(*) FROM room_analyses WHERE user_id = ?) AS analyses,
         (SELECT COALESCE(MAX(score), 0) FROM game_scores WHERE user_id = ?) AS best_score,
         (SELECT COUNT(*) FROM game_scores WHERE user_id = ?) AS games_played`,
      [uid, uid, uid, uid, uid],
    );
    return rows[0];
  },
};
