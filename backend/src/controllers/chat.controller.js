import { AppError } from '../middleware/error.js';
import { chatRepository } from '../repositories/chat.repository.js';

export const chatController = {
  async listSessions(req, res) {
    res.json(await chatRepository.listSessions(req.user.uid));
  },

  async messages(req, res) {
    const sessionId = Number(req.params.id);
    const session = await chatRepository.findSession(req.user.uid, sessionId);
    if (!session) throw new AppError(404, 'Conversation introuvable.');
    res.json({ session, messages: await chatRepository.listMessages(sessionId) });
  },

  async deleteSession(req, res) {
    const ok = await chatRepository.deleteSession(req.user.uid, Number(req.params.id));
    if (!ok) throw new AppError(404, 'Conversation introuvable.');
    res.status(204).end();
  },
};
