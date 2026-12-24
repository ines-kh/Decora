-- =========================================================
--  Decora - Base de données MySQL / MariaDB
--  Données relationnelles gérées par le backend :
--  catalogue de meubles, historique de l'assistant, analyses
--  de pièces, scores du jeu.
--  (Les pièces et meubles de l'utilisateur sont dans Firestore.)
-- =========================================================

DROP DATABASE IF EXISTS decora;
CREATE DATABASE decora CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE decora;

-- Utilisateurs (miroir du compte Firebase : id = uid Firebase)
CREATE TABLE users (
  id            VARCHAR(128) PRIMARY KEY,
  email         VARCHAR(255) NOT NULL UNIQUE,
  display_name  VARCHAR(100),
  photo_url     VARCHAR(500),
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_login_at TIMESTAMP NULL
) ENGINE=InnoDB;

CREATE TABLE categories (
  id    INT AUTO_INCREMENT PRIMARY KEY,
  name  VARCHAR(50) NOT NULL UNIQUE,
  icon  VARCHAR(10)
) ENGINE=InnoDB;

-- Catalogue de meubles avec modèle 3D (.glb)
CREATE TABLE furniture_catalog (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  category_id   INT NOT NULL,
  name          VARCHAR(120) NOT NULL,
  description   TEXT,
  price         DECIMAL(10,2) NOT NULL CHECK (price > 0),
  width_cm      INT,
  depth_cm      INT,
  height_cm     INT,
  style         VARCHAR(50),
  image_url     VARCHAR(500),
  model_3d_url  VARCHAR(500),
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_catalog_category FOREIGN KEY (category_id) REFERENCES categories(id),
  INDEX idx_catalog_style (style)
) ENGINE=InnoDB;

-- Conversations avec l'assistant déco
CREATE TABLE chat_sessions (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  user_id     VARCHAR(128) NOT NULL,
  title       VARCHAR(150) NOT NULL DEFAULT 'Nouvelle conversation',
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_session_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_session_user (user_id, updated_at)
) ENGINE=InnoDB;

CREATE TABLE chat_messages (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  session_id      INT NOT NULL,
  role            ENUM('user','model') NOT NULL,
  content         TEXT NOT NULL,
  attachment_url  VARCHAR(500),
  attachment_type VARCHAR(50),
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_message_session FOREIGN KEY (session_id) REFERENCES chat_sessions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Analyses de photos de pièces
CREATE TABLE room_analyses (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  user_id     VARCHAR(128) NOT NULL,
  image_url   VARCHAR(500) NOT NULL,
  style       VARCHAR(50),
  result_json JSON NOT NULL,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_analysis_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Scores du mini-jeu Room Puzzle
CREATE TABLE game_scores (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  user_id     VARCHAR(128) NOT NULL,
  level       INT NOT NULL CHECK (level BETWEEN 1 AND 10),
  score       INT NOT NULL CHECK (score >= 0),
  stars       TINYINT UNSIGNED NOT NULL DEFAULT 1 CHECK (stars BETWEEN 1 AND 3),
  duration_s  INT,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_score_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_score_level (level, score)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
--  Données de démonstration
-- ---------------------------------------------------------
INSERT INTO categories (name, icon) VALUES
  ('Chaise', '🪑'), ('Canapé', '🛋️'), ('Lampe', '💡'), ('Rangement', '🗄️'), ('Décoration', '🖼️');

SET @g = 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models';

INSERT INTO furniture_catalog
  (category_id, name, description, price, width_cm, depth_cm, height_cm, style, image_url, model_3d_url) VALUES
  (1, 'Chaise Sheen', 'Chaise rembourrée en tissu doux, pieds en bois clair.', 189, 52, 55, 82, 'Scandinave',
      CONCAT(@g, '/SheenChair/screenshot/screenshot.jpg'), CONCAT(@g, '/SheenChair/glTF-Binary/SheenChair.glb')),
  (1, 'Fauteuil Damask', 'Fauteuil classique en tissu damassé violet et or.', 420, 70, 75, 95, 'Classique',
      CONCAT(@g, '/ChairDamaskPurplegold/screenshot/screenshot.jpg'), CONCAT(@g, '/ChairDamaskPurplegold/glTF-Binary/ChairDamaskPurplegold.glb')),
  (2, 'Canapé Velvet Glam', 'Canapé 3 places en velours, style glamour.', 1490, 210, 90, 80, 'Moderne',
      CONCAT(@g, '/GlamVelvetSofa/screenshot/screenshot.jpg'), CONCAT(@g, '/GlamVelvetSofa/glTF-Binary/GlamVelvetSofa.glb')),
  (2, 'Canapé Bois & Cuir', 'Canapé avec structure en bois massif et assise en cuir.', 1850, 200, 85, 78, 'Industriel',
      CONCAT(@g, '/SheenWoodLeatherSofa/screenshot/screenshot.jpg'), CONCAT(@g, '/SheenWoodLeatherSofa/glTF-Binary/SheenWoodLeatherSofa.glb')),
  (3, 'Lanterne rétro', 'Lanterne décorative en métal vieilli.', 75, 25, 25, 60, 'Bohème',
      CONCAT(@g, '/Lantern/screenshot/screenshot.jpg'), CONCAT(@g, '/Lantern/glTF-Binary/Lantern.glb')),
  (3, 'Lampe de bureau', 'Lampe articulée pour un éclairage précis.', 95, 20, 30, 45, 'Moderne',
      CONCAT(@g, '/LightsPunctualLamp/screenshot/screenshot.png'), CONCAT(@g, '/LightsPunctualLamp/glTF-Binary/LightsPunctualLamp.glb')),
  (3, 'Lampe irisée', 'Lampe à abat-jour aux reflets irisés.', 130, 30, 30, 55, 'Minimaliste',
      CONCAT(@g, '/IridescenceLamp/screenshot/screenshot.jpg'), CONCAT(@g, '/IridescenceLamp/glTF-Binary/IridescenceLamp.glb')),
  (4, 'Réfrigérateur vitrine', 'Mini-frigo vitré pour cuisine ou bureau.', 990, 60, 65, 180, 'Industriel',
      CONCAT(@g, '/CommercialRefrigerator/screenshot/screenshot.jpg'), CONCAT(@g, '/CommercialRefrigerator/glTF-Binary/CommercialRefrigerator.glb')),
  (5, 'Appareil photo vintage', 'Objet de décoration rétro pour étagère.', 60, 30, 20, 35, 'Classique',
      CONCAT(@g, '/AntiqueCamera/screenshot/screenshot.jpg'), CONCAT(@g, '/AntiqueCamera/glTF-Binary/AntiqueCamera.glb')),
  (5, 'Renard décoratif (animé)', 'Figurine de renard avec animations (marche, course).', 45, 15, 40, 25, 'Bohème',
      CONCAT(@g, '/Fox/screenshot/screenshot.jpg'), CONCAT(@g, '/Fox/glTF-Binary/Fox.glb')),
  (5, 'Vase de fleurs en verre', 'Vase en verre soufflé avec bouquet de fleurs fraîches, parfait pour une table ou une console.', 59, 18, 18, 38, 'Moderne',
      CONCAT(@g, '/GlassVaseFlowers/screenshot/screenshot.jpg'), CONCAT(@g, '/GlassVaseFlowers/glTF-Binary/GlassVaseFlowers.glb')),
  (5, 'Photophore en verre', 'Photophore en verre pour bougie, crée une ambiance chaleureuse en soirée.', 39, 15, 15, 28, 'Scandinave',
      CONCAT(@g, '/GlassHurricaneCandleHolder/screenshot/screenshot.jpg'), CONCAT(@g, '/GlassHurricaneCandleHolder/glTF-Binary/GlassHurricaneCandleHolder.glb')),
  (3, 'Lampe d''atelier', 'Lampe suspendue style industriel avec abat-jour en métal brossé.', 129, 40, 40, 35, 'Industriel',
      CONCAT(@g, '/AnisotropyBarnLamp/screenshot/screenshot.jpg'), CONCAT(@g, '/AnisotropyBarnLamp/glTF-Binary/AnisotropyBarnLamp.glb')),
  (1, 'Pouf en soie', 'Pouf moelleux recouvert d''un tissu soyeux, siège d''appoint ou repose-pieds.', 95, 55, 55, 40, 'Glamour',
      CONCAT(@g, '/SpecularSilkPouf/screenshot/screenshot.jpg'), CONCAT(@g, '/SpecularSilkPouf/glTF-Binary/SpecularSilkPouf.glb')),
  (4, 'Panier en osier', 'Panier tressé en osier verni pour ranger plaids, jouets ou magazines.', 69, 45, 45, 40, 'Bohème',
      CONCAT(@g, '/ClearcoatWicker/screenshot/screenshot.jpg'), CONCAT(@g, '/ClearcoatWicker/glTF-Binary/ClearcoatWicker.glb')),
  (5, 'Plante décorative', 'Plante d''intérieur en pot, apporte de la fraîcheur à un coin salon ou bureau.', 79, 35, 35, 70, 'Naturel',
      CONCAT(@g, '/DiffuseTransmissionPlant/screenshot/screenshot.jpg'), CONCAT(@g, '/DiffuseTransmissionPlant/glTF-Binary/DiffuseTransmissionPlant.glb')),
  (5, 'Plat irisé aux olives', 'Plat décoratif irisé servi avec des olives, idéal pour une table basse.', 49, 30, 30, 8, 'Moderne',
      CONCAT(@g, '/IridescentDishWithOlives/screenshot/screenshot.jpg'), CONCAT(@g, '/IridescentDishWithOlives/glTF-Binary/IridescentDishWithOlives.glb')),
  (5, 'Tasse en porcelaine', 'Tasse et soucoupe en porcelaine fine, pour une table basse ou un buffet.', 35, 15, 15, 10, 'Classique',
      CONCAT(@g, '/DiffuseTransmissionTeacup/screenshot/screenshot.jpg'), CONCAT(@g, '/DiffuseTransmissionTeacup/glTF-Binary/DiffuseTransmissionTeacup.glb')),
  (5, 'Voiture miniature rétro', 'Voiture de collection en métal, à poser sur une étagère.', 55, 30, 14, 12, 'Vintage',
      CONCAT(@g, '/ToyCar/screenshot/screenshot.jpg'), CONCAT(@g, '/ToyCar/glTF-Binary/ToyCar.glb')),
  (5, 'Radio rétro', 'Poste audio au design arrondi, pour un bureau ou une chambre.', 149, 35, 18, 25, 'Moderne',
      CONCAT(@g, '/BoomBox/screenshot/screenshot.jpg'), CONCAT(@g, '/BoomBox/glTF-Binary/BoomBox.glb')),
  (5, 'Dragon en verre ambré', 'Sculpture en verre coloré, pièce maîtresse d''une console.', 210, 40, 18, 28, 'Bohème',
      CONCAT(@g, '/DragonAttenuation/screenshot/screenshot.jpg'), CONCAT(@g, '/DragonAttenuation/glTF-Binary/DragonAttenuation.glb')),
  (5, 'Poisson sculpté', 'Figurine de poisson pour une étagère ou une salle de bain.', 70, 45, 12, 20, 'Naturel',
      CONCAT(@g, '/BarramundiFish/screenshot/screenshot.jpg'), CONCAT(@g, '/BarramundiFish/glTF-Binary/BarramundiFish.glb')),
  (5, 'Canard décoratif', 'Petite figurine jaune pour une chambre d''enfant.', 25, 18, 14, 16, 'Ludique',
      CONCAT(@g, '/Duck/screenshot/screenshot.png'), CONCAT(@g, '/Duck/glTF-Binary/Duck.glb'));

-- Meubles 3D supplémentaires (Sketchfab, crédits dans models3d/CREDITS.md)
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

-- ---------------------------------------------------------
--  Vue utile pour le classement du jeu
-- ---------------------------------------------------------
CREATE VIEW leaderboard AS
SELECT u.id AS user_id, u.display_name, MAX(g.score) AS best_score, COUNT(g.id) AS games_played
FROM game_scores g
JOIN users u ON u.id = g.user_id
GROUP BY u.id, u.display_name;
