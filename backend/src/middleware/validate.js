import { validationResult } from 'express-validator';

/** Renvoie 400 avec le premier message d'erreur si la validation échoue. */
export function validate(req, res, next) {
  const result = validationResult(req);
  if (!result.isEmpty()) {
    return res.status(400).json({ message: result.array()[0].msg, errors: result.array() });
  }
  next();
}
