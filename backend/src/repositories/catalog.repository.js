import { query } from '../config/db.js';

const SELECT = `
  SELECT f.id, f.name, f.description, f.price, f.width_cm, f.depth_cm, f.height_cm, f.style,
         f.image_url, f.model_3d_url, f.stock, c.id AS category_id, c.name AS category, c.icon AS category_icon
  FROM furniture_catalog f
  JOIN categories c ON c.id = f.category_id`;

export const catalogRepository = {
  async findAll({ categoryId, style, q, maxPrice }) {
    const where = [];
    const params = [];
    if (categoryId) { where.push('f.category_id = ?'); params.push(categoryId); }
    if (style) { where.push('f.style = ?'); params.push(style); }
    if (maxPrice) { where.push('f.price <= ?'); params.push(maxPrice); }
    if (q) { where.push('(f.name LIKE ? OR f.description LIKE ?)'); params.push(`%${q}%`, `%${q}%`); }
    const sql = `${SELECT} ${where.length ? 'WHERE ' + where.join(' AND ') : ''} ORDER BY c.name, f.price`;
    return query(sql, params);
  },

  async findById(id) {
    const rows = await query(`${SELECT} WHERE f.id = ?`, [id]);
    return rows[0] ?? null;
  },

  /** Ajoute un meuble et renvoie sa fiche complète. */
  async create(d) {
    const rows = await query(
      `INSERT INTO furniture_catalog
         (category_id, name, description, price, width_cm, depth_cm, height_cm, style, image_url, stock)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [d.categoryId, d.name, d.description, d.price, d.widthCm, d.depthCm, d.heightCm, d.style, d.imageUrl, d.stock],
    );
    return this.findById(rows.insertId);
  },

  async update(id, d) {
    await query(
      `UPDATE furniture_catalog
       SET category_id = ?, name = ?, description = ?, price = ?, width_cm = ?, depth_cm = ?, height_cm = ?,
           style = ?, image_url = COALESCE(?, image_url), stock = ?
       WHERE id = ?`,
      [d.categoryId, d.name, d.description, d.price, d.widthCm, d.depthCm, d.heightCm, d.style, d.imageUrl, d.stock, id],
    );
    return this.findById(id);
  },

  async updateStock(id, stock) {
    await query('UPDATE furniture_catalog SET stock = ? WHERE id = ?', [stock, id]);
  },

  async remove(id) {
    await query('DELETE FROM furniture_catalog WHERE id = ?', [id]);
  },

  async findCategories() {
    return query(
      `SELECT c.id, c.name, c.icon, COUNT(f.id) AS items
       FROM categories c LEFT JOIN furniture_catalog f ON f.category_id = c.id
       GROUP BY c.id, c.name, c.icon ORDER BY c.name`,
    );
  },

  /** Catalogue résumé envoyé à l'assistant pour qu'il suggère de vrais produits. */
  async summaryForAssistant() {
    return query(
      `SELECT f.id, f.name, c.name AS category, f.style, f.price
       FROM furniture_catalog f JOIN categories c ON c.id = f.category_id`,
    );
  },
};
