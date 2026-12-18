import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { env } from './env.js';

// La vérification des ID tokens n'a besoin que de l'identifiant du projet
// (les clés publiques de Google sont téléchargées automatiquement).
const app = initializeApp({ projectId: env.firebaseProjectId });

export const firebaseAuth = getAuth(app);
