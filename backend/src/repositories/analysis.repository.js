import { query } from '../config/db.js';

export const analysisRepository = {
  async create(uid, { imageUrl, style, result }) {
    const res = await query(
      'INSERT INTO room_analyses (user_id, image_url, style, result_json) VALUES (?, ?, ?, ?)',
      [uid, imageUrl, style ?? null, JSON.stringify(result)],
    );
    return res.insertId;
  },

  async listByUser(uid) {
    const rows = await query(
      'SELECT id, image_url, style, result_json, created_at FROM room_analyses WHERE user_id = ? ORDER BY id DESC',
      [uid],
    );
    return rows.map((r) => ({
      ...r,
      result_json: typeof r.result_json === 'string' ? JSON.parse(r.result_json) : r.result_json,
    }));
  },

  async delete(uid, id) {
    const res = await query('DELETE FROM room_analyses WHERE id = ? AND user_id = ?', [id, uid]);
    return res.affectedRows > 0;
  },
};
