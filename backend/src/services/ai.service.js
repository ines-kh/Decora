import { PDFParse } from 'pdf-parse';
import { env } from '../config/env.js';
import { AppError } from '../middleware/error.js';

/**
 * Service d'intelligence artificielle basé sur l'API Groq (compatible OpenAI).
 *  - chat texte      : openai/gpt-oss-120b
 *  - analyse d'image : modèle vision (qwen)
 *  - voix -> texte   : whisper
 */

export const SYSTEM_PROMPT = `Tu es « Decora », un designer d'intérieur bienveillant intégré à une application mobile.
Règles :
- Réponds toujours en français, de façon claire et concise (10 lignes maximum sauf si on te demande plus).
- Donne des conseils concrets : disposition, couleurs, lumière, rangement, matières, budget en dinars (DT).
- Utilise des listes à puces quand c'est utile (format Markdown simple).
- Si la question n'a aucun rapport avec la décoration, l'aménagement ou la maison, ramène poliment la conversation sur ces sujets.`;

async function groqRequest(path, body, { isForm = false } = {}) {
  if (!env.groq.apiKey) throw new AppError(503, "L'assistant n'est pas configuré (clé GROQ_API_KEY manquante).");

  const res = await fetch(`${env.groq.baseUrl}${path}`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${env.groq.apiKey}`,
      ...(isForm ? {} : { 'Content-Type': 'application/json' }),
    },
    body: isForm ? body : JSON.stringify(body),
    signal: AbortSignal.timeout(60_000),
  }).catch(() => {
    throw new AppError(502, "Impossible de joindre le service d'IA. Réessaie.");
  });

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    console.error('[Groq]', res.status, data?.error?.message);
    if (res.status === 429) throw new AppError(429, "L'assistant est très sollicité, réessaie dans quelques secondes.");
    throw new AppError(502, "L'assistant n'a pas pu répondre. Réessaie.");
  }
  return data;
}

function cleanAnswer(text) {
  // Certains modèles ajoutent un bloc de réflexion <think>...</think> : on le retire.
  return (text ?? '').replace(/<think>[\s\S]*?<\/think>/g, '').trim();
}

/** Extrait le texte d'un PDF ou d'un fichier texte pour le donner au modèle. */
export async function extractDocumentText(file) {
  if (file.mimetype === 'text/plain') return file.buffer.toString('utf8').slice(0, 20_000);
  const parser = new PDFParse({ data: file.buffer });
  try {
    const result = await parser.getText();
    const text = (result.text ?? '').trim();
    if (!text) throw new AppError(400, 'Impossible de lire le texte de ce PDF (document scanné ?).');
    return text.slice(0, 20_000);
  } finally {
    await parser.destroy();
  }
}

export const aiService = {
  /**
   * Conversation : history = [{ role: 'user'|'model', content }]
   * attachment (optionnel) : { kind: 'image', dataUrl } ou { kind: 'document', name, text }
   */
  async chat(history, message, attachment = null) {
    const messages = [{ role: 'system', content: SYSTEM_PROMPT }];
    for (const m of history.slice(-12)) {
      messages.push({ role: m.role === 'model' ? 'assistant' : 'user', content: m.content });
    }

    let model = env.groq.chatModel;
    if (attachment?.kind === 'image') {
      model = env.groq.visionModel;
      messages.push({
        role: 'user',
        content: [
          { type: 'text', text: message },
          { type: 'image_url', image_url: { url: attachment.dataUrl } },
        ],
      });
    } else if (attachment?.kind === 'document') {
      messages.push({
        role: 'user',
        content: `Voici le contenu du document « ${attachment.name} » :\n"""\n${attachment.text}\n"""\n\nMa question : ${message}`,
      });
    } else {
      messages.push({ role: 'user', content: message });
    }

    const data = await groqRequest('/chat/completions', {
      model,
      messages,
      temperature: 0.7,
      max_tokens: 1200,
    });
    return cleanAnswer(data.choices?.[0]?.message?.content);
  },

  /** Analyse d'une photo de pièce : retourne un objet JSON structuré. */
  async analyzeRoom(imageDataUrl, catalog, note = '') {
    const catalogText = catalog.map((c) => `#${c.id} ${c.name} (${c.category}, ${c.style}, ${c.price} DT)`).join('\n');
    const prompt = `Analyse cette photo de pièce en tant que designer d'intérieur.
${note ? `Précision de l'utilisateur : ${note}\n` : ''}
Catalogue disponible :
${catalogText}

Réponds UNIQUEMENT avec un objet JSON valide (sans texte autour) de cette forme :
{
  "type_piece": "chambre|salon|bureau|cuisine|salle de bain|autre",
  "style": "style actuel détecté",
  "ambiance": "une phrase",
  "couleurs": ["#RRGGBB", "#RRGGBB", "#RRGGBB"],
  "points_forts": ["..."],
  "a_ameliorer": ["..."],
  "conseils": ["conseil concret 1", "conseil concret 2", "conseil concret 3"],
  "meubles_suggeres": [{ "catalog_id": 1, "raison": "..." }],
  "budget_estime_dt": 0
}
Choisis 1 à 3 "meubles_suggeres" UNIQUEMENT parmi les identifiants du catalogue. Tout en français.`;

    const data = await groqRequest('/chat/completions', {
      model: env.groq.visionModel,
      messages: [
        {
          role: 'user',
          content: [
            { type: 'text', text: prompt },
            { type: 'image_url', image_url: { url: imageDataUrl } },
          ],
        },
      ],
      temperature: 0.4,
      max_tokens: 1500,
    });

    const raw = cleanAnswer(data.choices?.[0]?.message?.content);
    const json = raw.slice(raw.indexOf('{'), raw.lastIndexOf('}') + 1);
    try {
      return JSON.parse(json);
    } catch {
      console.error('[Groq] JSON invalide :', raw.slice(0, 300));
      throw new AppError(502, "L'analyse n'a pas pu être lue. Réessaie avec une autre photo.");
    }
  },

  /** Propose une disposition des meubles dans une pièce (coordonnées en cm, origine au coin nord-ouest). */
  async suggestLayout({ room, items, openings }) {
    const itemsText = items.map((i) => `- id "${i.id}" : ${i.name} (${i.category}) ${i.width} x ${i.depth} cm`).join('\n');
    const openingsText = openings.length
      ? openings.map((o) => `- ${o.type} sur le mur ${o.wall}, centrée à ${o.center} cm`).join('\n')
      : '- aucune information';
    const prompt = `Tu es décorateur d'intérieur. Dispose ces meubles dans la pièce comme dans la réalité.

Pièce : ${room.type}, style ${room.style}, largeur ${room.width} cm (axe x, de 0 à ${room.width}) et longueur ${room.length} cm (axe z, de 0 à ${room.length}).
Murs : "nord" z=0, "sud" z=${room.length}, "ouest" x=0, "est" x=${room.width}.
Portes et fenêtres :
${openingsText}

Meubles (centre du meuble au sol) :
${itemsText}

Règles : le dos d'un lit, d'une armoire, d'un canapé, d'une étagère est contre un mur ; laisse 90 cm libres devant une porte ; ne cache pas une fenêtre avec un meuble haut ; les chaises sont face à la table ou au bureau ; garde des passages d'au moins 60 cm ; rien ne se chevauche (sauf un tapis sous un meuble) ; tout reste dans la pièce.
"rotation" : 0 = dos au mur nord, 90 = dos au mur ouest, 180 = dos au mur sud, 270 = dos au mur est.

Réponds UNIQUEMENT avec un objet JSON valide :
{
  "resume": "une phrase sur l'organisation choisie",
  "placements": [{ "id": "id du meuble", "x": 0, "z": 0, "rotation": 0, "raison": "courte raison" }],
  "conseils": ["conseil concret 1", "conseil concret 2", "conseil concret 3"]
}
Tout en français.`;

    const data = await groqRequest('/chat/completions', {
      model: env.groq.chatModel,
      messages: [{ role: 'user', content: prompt }],
      temperature: 0.3,
      max_tokens: 6000,
      reasoning_effort: 'low',
      response_format: { type: 'json_object' },
    });
    const raw = cleanAnswer(data.choices?.[0]?.message?.content);
    const json = raw.slice(raw.indexOf('{'), raw.lastIndexOf('}') + 1);
    try {
      return JSON.parse(json);
    } catch {
      console.error('[Groq] JSON invalide :', raw.slice(0, 300));
      throw new AppError(502, "L'idée d'agencement n'a pas pu être lue. Réessaie.");
    }
  },

  /** Transcription audio -> texte (whisper). */
  async transcribe(file) {
    const form = new FormData();
    form.append('file', new Blob([file.buffer], { type: file.mimetype }), file.originalname || 'audio.m4a');
    form.append('model', env.groq.audioModel);
    form.append('language', 'fr');
    const data = await groqRequest('/audio/transcriptions', form, { isForm: true });
    return (data.text ?? '').trim();
  },

  /** Titre court pour une nouvelle conversation. */
  makeTitle(message) {
    const t = message.replace(/\s+/g, ' ').trim();
    return t.length > 60 ? `${t.slice(0, 57)}…` : t || 'Nouvelle conversation';
  },
};
