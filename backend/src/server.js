import { app } from './app.js';
import { checkDatabase } from './config/db.js';
import { env } from './config/env.js';

async function start() {
  try {
    await checkDatabase();
    console.log(`✔ MySQL connecté (${env.db.host}:${env.db.port}/${env.db.database})`);
  } catch (e) {
    console.warn(`⚠ MySQL indisponible : ${e.message}`);
  }
  if (!env.groq.apiKey) console.warn('⚠ GROQ_API_KEY manquante : l’assistant sera désactivé.');

  // 0.0.0.0 : accessible depuis le téléphone sur le même réseau Wi-Fi
  app.listen(env.port, '0.0.0.0', () => {
    console.log(`✔ Decora API démarrée sur http://localhost:${env.port}`);
  });
}

start();
