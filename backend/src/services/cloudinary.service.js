import { v2 as cloudinary } from 'cloudinary';
import { env } from '../config/env.js';
import { AppError } from '../middleware/error.js';

const configured = Boolean(env.cloudinary.cloudName && env.cloudinary.apiKey && env.cloudinary.apiSecret);

if (configured) {
  cloudinary.config({
    cloud_name: env.cloudinary.cloudName,
    api_key: env.cloudinary.apiKey,
    api_secret: env.cloudinary.apiSecret,
    secure: true,
  });
}

export const cloudinaryService = {
  isConfigured: configured,

  /** Envoie un fichier reçu en mémoire (multer) et retourne son URL https. */
  async uploadBuffer(file, folder = 'decora/assistant') {
    if (!configured) return null; // l'image reste utilisable par l'IA, sans être archivée
    const resourceType = file.mimetype.startsWith('image/') ? 'image' : 'raw';
    const result = await new Promise((resolve, reject) => {
      const stream = cloudinary.uploader.upload_stream({ folder, resource_type: resourceType }, (err, res) =>
        err ? reject(err) : resolve(res),
      );
      stream.end(file.buffer);
    }).catch((e) => {
      console.error('[Cloudinary]', e.message);
      throw new AppError(502, "L'envoi du fichier a échoué.");
    });
    return result.secure_url;
  },

  /** Signature pour un envoi direct et sécurisé depuis l'application. */
  sign(folder = 'decora') {
    if (!configured) throw new AppError(503, 'Cloudinary non configuré sur le serveur.');
    const timestamp = Math.round(Date.now() / 1000);
    const signature = cloudinary.utils.api_sign_request({ timestamp, folder }, env.cloudinary.apiSecret);
    return { timestamp, signature, folder, apiKey: env.cloudinary.apiKey, cloudName: env.cloudinary.cloudName };
  },
};
