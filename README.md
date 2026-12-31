# Decora 🛋️

**Decora** est une application mobile Flutter pour **aménager sa pièce avant d'acheter ses meubles, selon le budget et selon les dimensions de la chambre**.
Avant d'ajouter un meuble, l'application dit tout de suite s'il peut être ajouté ou non : le budget restant le permet-il, et le meuble rentre-t-il dans la pièce ?
Le client peut aussi **louer des décors de fête** (mariage, fiançailles, anniversaire) : il réserve, et le stock se met à jour par transaction.
Deux rôles : le **client** aménage, achète et loue ; le **vendeur** gère le stock des décors à louer et le catalogue des meubles à vendre.
Le paiement en ligne n'est pas intégré (perspective). Le client suit ensuite son budget en temps réel, visualise ses meubles en 3D, discute avec un assistant déco (texte, voix, photo, fichier) et joue à un mini-jeu d'aménagement.

---

## Fonctionnalités

| Domaine | Détails |
|---|---|
| Authentification (Firebase Auth) | Inscription email + vérification de l'email, connexion email, connexion Google, mot de passe oublié, déconnexion, session conservée |
| Base de données (Cloud Firestore) | CRUD complet des **pièces**, des **meubles**, des **décors à louer** et des **réservations**, listes en temps réel, règles de sécurité par utilisateur et par rôle |
| Rôles | Choix **Client** ou **Vendeur** à l'inscription (enregistré dans le profil, non modifiable ensuite). Chaque rôle a sa navigation : 6 onglets pour le client, 4 pour le vendeur (Stock, Réservations, Catalogue, Profil) |
| Location de décors de fête | Le client parcourt les décors par type de fête, choisit le nombre d'exemplaires, la date et la durée, puis **réserve** ou **annule**. Le stock disponible est mis à jour par une **transaction Firestore** (impossible de réserver plus que le stock, ni de prendre le dernier exemplaire à deux) |
| Espace vendeur | **18 décors de démonstration** (4 ou 5 par type de fête, avec photo et modèle 3D, différents des meubles du catalogue) ajoutables en un geste ; ajout, modification et suppression de ses décors (photo sur Cloudinary), stock avec boutons + / −, réservations reçues et confirmation du retour du matériel ; gestion du catalogue des meubles à vendre (fiches et stock, via le backend) |
| Profil | Modification du nom et de la photo (images stockées sur **Cloudinary**) |
| Backend REST | Node.js / Express + **MySQL** : catalogue de meubles 3D, historique de l'assistant, analyses de pièces, scores du jeu |
| Assistant déco | API **Groq** : chat (`openai/gpt-oss-120b`), analyse de photo (modèle vision), lecture de PDF, voix → texte |
| Catalogue 3D | Meubles du catalogue avec prix et dimensions, visualisés en 3D (`flutter_3d_controller`, fichiers `.glb`), favoris |
| Budget et espace | Avant d'ajouter un meuble à une pièce, verdict par pièce : budget restant suffisant ? le meuble rentre-t-il ? (`PurchaseCheck`) |
| Planificateur 3D | La pièce en 3D (moteur maison : caméra orbitale 360°, zoom à deux doigts), glisser-déposer des meubles, agencement automatique, idées de l'IA, couleurs des murs et du sol |
| Accueil | Carrousel « Meubles du moment », catégories, inspirations avec favoris |
| Jeu | **Room Puzzle** : niveaux **Flame** (glisser-déposer) et niveaux 3D avec règles de décoration, score, étoiles, rangs, trophées, classement |
| UX | Navigation à 5 onglets et menu latéral animés, transitions de pages, thème clair / sombre, indicateurs de chargement, mode hors connexion |

## Architecture

```
decora/
├── mobile/      Application Flutter (MVVM)
├── backend/     API REST Node.js / Express
├── database/    Script SQL (schéma + données de démonstration)
└── firebase/    Règles de sécurité Firestore
```

### Application mobile (MVVM)

```
lib/
├── core/            thème, constantes, erreurs, validateurs, DI, transitions, widgets communs
├── models/          AppUser (+ UserRole), Room, FurnitureItem, PurchaseCheck, RentalItem, Reservation …
├── planner/         moteur 3D du planificateur (caméra, placement, agencement)
├── game/            niveaux, score, récompenses et moteur Flame
├── repositories/
│   ├── interfaces/  contrats abstraits (AuthRepository, RoomRepository …)
│   └── impl/        implémentations Firebase / API
├── services/        Cloudinary, connectivité …
├── viewmodels/      logique de présentation (ChangeNotifier + Provider)
└── views/           écrans (dont rentals/ pour le client et seller/ pour le vendeur)
```

- Les **vues** n'appellent jamais Firebase directement : elles passent par un **ViewModel**,
  qui utilise des **interfaces de repository**. Les implémentations sont injectées avec `get_it`.
- Les erreurs techniques sont converties en messages clairs (`AppException`), par exemple
  « Cet email est déjà utilisé », « Mot de passe trop court ».

### Backend

```
src/
├── config/        env, pool MySQL, Firebase Admin
├── middleware/    auth (vérification du token Firebase), validation, upload, erreurs
├── repositories/  requêtes SQL préparées
├── services/      IA (Groq), Cloudinary
├── controllers/
└── routes/
```

Chaque requête envoie le jeton Firebase (`Authorization: Bearer <idToken>`). Le serveur le vérifie,
puis filtre toutes les requêtes SQL par l'`uid` de l'utilisateur.

| Méthode | Route | Rôle |
|---|---|---|
| GET | `/api/health` | État du serveur et de la base |
| POST | `/api/users/sync` | Synchronise le profil et le rôle dans MySQL |
| GET | `/api/users/me/stats` | Statistiques de l'utilisateur |
| GET | `/api/catalog` | Catalogue (filtres `category`, `q`, `maxPrice`) |
| GET | `/api/catalog/categories` | Catégories |
| GET | `/api/catalog/:id` | Fiche d'un meuble |
| POST / PUT | `/api/catalog`, `/api/catalog/:id` | Ajoute / modifie un meuble (**vendeur**) |
| PATCH | `/api/catalog/:id/stock` | Change le stock d'un meuble (**vendeur**) |
| DELETE | `/api/catalog/:id` | Supprime un meuble (**vendeur**) |
| POST | `/api/ai/chat` | Message à l'assistant (+ image / PDF optionnel) |
| POST | `/api/ai/analyze-room` | Analyse d'une photo de pièce |
| POST | `/api/ai/layout` | Idées d'agencement des meubles d'une pièce |
| POST | `/api/ai/transcribe` | Transcription audio |
| GET / DELETE | `/api/ai/analyses` | Historique des analyses |
| GET / DELETE | `/api/chat/sessions` | Historique des conversations (et `/:id` pour une conversation) |
| POST | `/api/scores` | Enregistre un score |
| GET | `/api/scores/leaderboard` | Classement |
| GET | `/api/scores/me` | Meilleurs scores de l'utilisateur |
| GET | `/api/cloudinary/signature` | Signature d'envoi Cloudinary |

## Installation

### 1. Base de données
Démarrer MySQL (XAMPP ou WAMP), puis :
```bash
mysql -u root < database/decora.sql
```
Base déjà créée avant les rôles et le stock ? Ajoute les deux colonnes :
```sql
ALTER TABLE users ADD COLUMN IF NOT EXISTS role ENUM('client','seller') NOT NULL DEFAULT 'client';
ALTER TABLE furniture_catalog ADD COLUMN IF NOT EXISTS stock INT NOT NULL DEFAULT 10;
```

### 2. Backend
```bash
cd backend
cp .env.example .env      # puis remplir les clés
npm install
npm run dev               # http://localhost:3000
```

### 3. Firebase
```bash
cd firebase
firebase deploy --only firestore:rules
```
Les règles couvrent les profils, les pièces, les décors à louer (`rentals`) et les réservations (`reservations`).
Dans la console Firebase, activer les fournisseurs **Email/Mot de passe** et **Google**,
et ajouter l'empreinte SHA-1 de l'application Android.

### 4. Application mobile
```bash
cd mobile
cp config/dev.example.json config/dev.json   # puis remplir les valeurs
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```
- `config/dev.json` : émulateur Android (`API_BASE_URL` = `http://10.0.2.2:3000`)
- `config/phone.json` : téléphone réel sur le même Wi-Fi (`API_BASE_URL` = `http://<IP_DU_PC>:3000`)

Ces fichiers contiennent les valeurs réelles et ne sont pas versionnés.

### Lancer les tests
```bash
cd mobile
flutter test        # 225 tests
```

### Générer l'APK
```bash
flutter build apk --release --dart-define-from-file=config/phone.json
```
L'APK se trouve dans `mobile/build/app/outputs/flutter-apk/app-release.apk`.

## Lancer dans Chrome ou Edge (si l'émulateur ne démarre pas)

L'application fonctionne aussi dans un navigateur, avec les mêmes écrans et le même backend :

```powershell
cd backend; npm start                      # le serveur doit tourner (http://localhost:3000)
cd mobile
flutter run -d chrome --dart-define-from-file=config/web.json
```

- `config/web.json` se crée à partir de `config/dev.example.json` avec `API_BASE_URL` à `http://localhost:3000`.
- Dans un navigateur, l'adresse `10.0.2.2` (émulateur Android) est remplacée automatiquement par `localhost`.
- La connexion Google passe par la fenêtre de connexion Firebase ; la dictée vocale dépend du navigateur (Chrome recommandé).
- Sur un grand écran, l'application est centrée dans une colonne de la largeur d'un téléphone.

## Technologies

Flutter · Provider · get_it · Firebase Auth · Cloud Firestore · Cloudinary · Dio · Flame ·
flutter_3d_controller · animations · flutter_animate · carousel_slider · shared_preferences · speech_to_text · flutter_tts ·
Node.js · Express · MySQL · Firebase Admin · Groq API

## Modèles 3D

Les modèles du catalogue de démonstration proviennent des
[glTF Sample Assets de Khronos](https://github.com/KhronosGroup/glTF-Sample-Assets) (licences libres indiquées dans le dépôt d'origine).

## Documentation

- [Rapport technique (PDF)](docs/Rapport_Technique_Decora.pdf) : but de l'application, architecture, fonctionnalités avec captures d'écran, tests, sécurité, limites et perspectives.
- Génération de l'APK : voir la section « Installation » (`flutter build apk --release --dart-define-from-file=config/phone.json`).
