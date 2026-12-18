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
};
