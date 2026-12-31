import { AppError } from '../middleware/error.js';
import { catalogRepository } from '../repositories/catalog.repository.js';

export const catalogController = {
  async list(req, res) {
    const { category, style, q, maxPrice } = req.query;
    const items = await catalogRepository.findAll({
      categoryId: category ? Number(category) : null,
      style: style || null,
      q: q?.trim() || null,
      maxPrice: maxPrice ? Number(maxPrice) : null,
    });
    res.json(items);
  },

  async categories(req, res) {
    res.json(await catalogRepository.findCategories());
  },

  async detail(req, res) {
    const item = await catalogRepository.findById(Number(req.params.id));
    if (!item) throw new AppError(404, 'Meuble introuvable.');
    res.json(item);
  },

  /** Données du formulaire vendeur, déjà validées par les routes. */
  _draft(body) {
    return {
      categoryId: Number(body.categoryId),
      name: body.name.trim(),
      description: (body.description ?? '').trim(),
      price: Number(body.price),
      widthCm: Number(body.widthCm),
      depthCm: Number(body.depthCm),
      heightCm: Number(body.heightCm),
      style: body.style ?? null,
      imageUrl: body.imageUrl ?? null,
      stock: Number(body.stock),
    };
  },

  async create(req, res) {
    const item = await catalogRepository.create(catalogController._draft(req.body));
    res.status(201).json(item);
  },

  async update(req, res) {
    const id = Number(req.params.id);
    if (!(await catalogRepository.findById(id))) throw new AppError(404, 'Meuble introuvable.');
    res.json(await catalogRepository.update(id, catalogController._draft(req.body)));
  },

  async updateStock(req, res) {
    const id = Number(req.params.id);
    if (!(await catalogRepository.findById(id))) throw new AppError(404, 'Meuble introuvable.');
    await catalogRepository.updateStock(id, Number(req.body.stock));
    res.json(await catalogRepository.findById(id));
  },

  async remove(req, res) {
    const id = Number(req.params.id);
    if (!(await catalogRepository.findById(id))) throw new AppError(404, 'Meuble introuvable.');
    await catalogRepository.remove(id);
    res.status(204).end();
  },
};
