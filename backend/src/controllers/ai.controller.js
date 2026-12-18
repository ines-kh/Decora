import { AppError } from '../middleware/error.js';
import { analysisRepository } from '../repositories/analysis.repository.js';
import { catalogRepository } from '../repositories/catalog.repository.js';
import { chatRepository } from '../repositories/chat.repository.js';
import { aiService, extractDocumentText } from '../services/ai.service.js';
import { cloudinaryService } from '../services/cloudinary.service.js';

const toDataUrl = (file) => `data:${file.mimetype};base64,${file.buffer.toString('base64')}`;

export const aiController = {
  /**
   * POST /api/ai/chat  (multipart)
   * champs : message, sessionId (optionnel), file (optionnel : image / PDF / texte)
   */
  async chat(req, res) {
    const uid = req.user.uid;
    const message = (req.body.message ?? '').trim();
    if (!message && !req.file) throw new AppError(400, 'Écris un message ou joins un fichier.');
    const question = message || (req.file?.mimetype.startsWith('image/')
      ? 'Que penses-tu de cette image ? Donne-moi des conseils déco.'
      : 'Résume ce document et donne-moi les points utiles pour ma décoration.');

    // Session existante (vérifiée) ou nouvelle session
    let sessionId = req.body.sessionId ? Number(req.body.sessionId) : null;
    if (sessionId) {
      if (!(await chatRepository.findSession(uid, sessionId))) throw new AppError(404, 'Conversation introuvable.');
    } else {
      sessionId = await chatRepository.createSession(uid, aiService.makeTitle(question));
    }

    const history = await chatRepository.listMessages(sessionId, 20);

    // Pièce jointe
    let attachment = null;
    let attachmentUrl = null;
    if (req.file) {
      if (req.file.mimetype.startsWith('image/')) {
        attachment = { kind: 'image', dataUrl: toDataUrl(req.file) };
      } else {
        attachment = { kind: 'document', name: req.file.originalname, text: await extractDocumentText(req.file) };
      }
      attachmentUrl = await cloudinaryService.uploadBuffer(req.file);
    }

    const reply = await aiService.chat(history, question, attachment);

    await chatRepository.addMessage(sessionId, {
      role: 'user',
      content: question,
      attachmentUrl: attachmentUrl ?? (req.file ? req.file.originalname : null),
      attachmentType: req.file?.mimetype ?? null,
    });
    const replyId = await chatRepository.addMessage(sessionId, { role: 'model', content: reply });

    res.json({ sessionId, reply, replyId, attachmentUrl });
  },

  /** POST /api/ai/analyze-room (multipart : image, note) */
  async analyzeRoom(req, res) {
    if (!req.file || !req.file.mimetype.startsWith('image/')) {
      throw new AppError(400, 'Envoie une photo de ta pièce (JPG ou PNG).');
    }
    const catalog = await catalogRepository.summaryForAssistant();
    const result = await aiService.analyzeRoom(toDataUrl(req.file), catalog, req.body.note ?? '');

    // On complète les suggestions avec les vraies fiches du catalogue MySQL.
    const suggestions = [];
    for (const s of result.meubles_suggeres ?? []) {
      const item = await catalogRepository.findById(Number(s.catalog_id));
      if (item) suggestions.push({ ...item, reason: s.raison ?? '' });
    }

    const imageUrl = (await cloudinaryService.uploadBuffer(req.file, 'decora/analyses')) ?? '';
    const id = await analysisRepository.create(req.user.uid, { imageUrl, style: result.style, result });

    res.json({ id, imageUrl, result, suggestions });
  },

  async listAnalyses(req, res) {
    res.json(await analysisRepository.listByUser(req.user.uid));
  },

  async deleteAnalysis(req, res) {
    const ok = await analysisRepository.delete(req.user.uid, Number(req.params.id));
    if (!ok) throw new AppError(404, 'Analyse introuvable.');
    res.status(204).end();
  },

  /** POST /api/ai/transcribe (multipart : audio) */
  async transcribe(req, res) {
    if (!req.file) throw new AppError(400, 'Aucun fichier audio reçu.');
    const text = await aiService.transcribe(req.file);
    res.json({ text });
  },
};
