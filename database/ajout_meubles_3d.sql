-- Ajout de meubles 3D au catalogue (modèles libres, voir models3d/CREDITS.md)
-- À exécuter une fois sur une base déjà créée avec decora.sql :
--   mysql -u root decora < database/ajout_meubles_3d.sql

USE decora;

INSERT INTO categories (name, icon)
SELECT v.name, v.icon FROM (SELECT 'Table' AS name, '🪵' AS icon UNION ALL SELECT 'Armoire', '🚪') v
WHERE NOT EXISTS (SELECT 1 FROM categories c WHERE c.name = v.name);

SET @m = 'https://raw.githubusercontent.com/ines-kh/Decora/main/models3d';

INSERT INTO furniture_catalog
  (category_id, name, description, price, width_cm, depth_cm, height_cm, style, image_url, model_3d_url)
SELECT c.id, v.name, v.description, v.price, v.w, v.d, v.h, v.style, CONCAT(@m, '/', v.slug, '.jpg'), CONCAT(@m, '/', v.slug, '.glb')
FROM (
  SELECT 'Chaise'     AS cat, 'Fauteuil moderne'        AS name, 'Fauteuil confortable aux lignes douces, parfait pour un coin lecture.' AS description, 349 AS price, 80 AS w, 80 AS d, 85 AS h, 'Moderne'   AS style, 'fauteuil-moderne'        AS slug
  UNION ALL SELECT 'Chaise',     'Chaise en bois',          'Chaise en bois simple et solide, assise tressée.',                                89,  45, 45,  90, 'Rustique',   'chaise-en-bois'
  UNION ALL SELECT 'Table',      'Table basse victorienne', 'Table basse en bois sculpté au charme ancien.',                                  260, 100, 55,  45, 'Classique',  'table-basse-victorienne'
  UNION ALL SELECT 'Table',      'Table industrielle',      'Grande table en bois et métal pour un repas ou un bureau.',                      390, 140, 75,  75, 'Industriel', 'table-industrielle'
  UNION ALL SELECT 'Table',      'Table de nuit',           'Petite table de chevet avec rangement, à poser près du lit.',                     79,  45, 40,  55, 'Scandinave',  'table-de-nuit'
  UNION ALL SELECT 'Armoire',    'Armoire en bois',         'Armoire à deux portes avec penderie, style bois brut.',                          520, 100, 50, 190, 'Rustique',   'armoire-bois'
  UNION ALL SELECT 'Lampe',      'Lampe de bureau rétro',   'Lampe de bureau à abat-jour vert, ambiance vintage.',                             45,  20, 20,  40, 'Vintage',    'lampe-de-bureau'
  UNION ALL SELECT 'Décoration', 'Plantes en pot',          'Trois plantes d''intérieur en pot, pour apporter de la fraîcheur.',               59,  40, 40,  80, 'Naturel',    'plantes-en-pot'
) v
JOIN categories c ON c.name = v.cat
WHERE NOT EXISTS (SELECT 1 FROM furniture_catalog f WHERE f.name = v.name);
