import { query } from '../config/db.js';

export const chatRepository = {
  async createSession(uid, title) {
    const res = await query('INSERT INTO chat_sessions (user_id, title) VALUES (?, ?)', [uid, title]);
    return res.insertId;
  },

  /** Retourne la session seulement si elle appartient à l'utilisateur. */
  async findSession(uid, sessionId) {
    const rows = await query('SELECT * FROM chat_sessions WHERE id = ? AND user_id = ?', [sessionId, uid]);
    return rows[0] ?? null;
  },

  async listSessions(uid) {
    return query(
      `SELECT s.id, s.title, s.created_at, s.updated_at, COUNT(m.id) AS messages,
              (SELECT content FROM chat_messages WHERE session_id = s.id ORDER BY id DESC LIMIT 1) AS last_message
       FROM chat_sessions s LEFT JOIN chat_messages m ON m.session_id = s.id
       WHERE s.user_id = ?
       GROUP BY s.id ORDER BY s.updated_at DESC`,
      [uid],
    );
  },

  async listMessages(sessionId, limit = 100) {
    return query(
      `SELECT id, role, content, attachment_url, attachment_type, created_at
       FROM chat_messages WHERE session_id = ? ORDER BY id ASC LIMIT ${Number(limit)}`,
      [sessionId],
    );
  },

  async addMessage(sessionId, { role, content, attachmentUrl = null, attachmentType = null }) {
    const res = await query(
      'INSERT INTO chat_messages (session_id, role, content, attachment_url, attachment_type) VALUES (?, ?, ?, ?, ?)',
      [sessionId, role, content, attachmentUrl, attachmentType],
    );
    await query('UPDATE chat_sessions SET updated_at = NOW() WHERE id = ?', [sessionId]);
    return res.insertId;
  },

  async deleteSession(uid, sessionId) {
    const res = await query('DELETE FROM chat_sessions WHERE id = ? AND user_id = ?', [sessionId, uid]);
    return res.affectedRows > 0;
  },
};
