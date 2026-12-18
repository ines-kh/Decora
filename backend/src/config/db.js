import mysql from 'mysql2/promise';
import { env } from './env.js';

/** Pool de connexions MySQL partagé par tous les repositories. */
export const pool = mysql.createPool({
  ...env.db,
  waitForConnections: true,
  connectionLimit: 10,
  charset: 'utf8mb4',
  decimalNumbers: true,
});

/** Exécute une requête préparée (protège contre les injections SQL). */
export async function query(sql, params = []) {
  const [rows] = await pool.execute(sql, params);
  return rows;
}

export async function checkDatabase() {
  await pool.query('SELECT 1');
}
