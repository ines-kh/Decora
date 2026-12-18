import 'dotenv/config';

/** Configuration centralisée (lue depuis le fichier .env). */
export const env = {
  port: Number(process.env.PORT ?? 3000),
  nodeEnv: process.env.NODE_ENV ?? 'development',
  db: {
    host: process.env.DB_HOST ?? 'localhost',
    port: Number(process.env.DB_PORT ?? 3306),
    user: process.env.DB_USER ?? 'root',
    password: process.env.DB_PASSWORD ?? '',
    database: process.env.DB_NAME ?? 'decora',
  },
  firebaseProjectId: process.env.FIREBASE_PROJECT_ID ?? 'decora-app-2612',
  groq: {
    apiKey: process.env.GROQ_API_KEY ?? '',
    baseUrl: 'https://api.groq.com/openai/v1',
    chatModel: process.env.GROQ_MODEL ?? 'openai/gpt-oss-120b',
    visionModel: process.env.GROQ_VISION_MODEL ?? 'qwen/qwen3.8-27b',
    audioModel: process.env.GROQ_AUDIO_MODEL ?? 'whisper-large-v3-turbo',
  },
  cloudinary: {
    cloudName: process.env.CLOUDINARY_CLOUD_NAME ?? '',
    apiKey: process.env.CLOUDINARY_API_KEY ?? '',
    apiSecret: process.env.CLOUDINARY_API_SECRET ?? '',
  },
};
