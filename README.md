# Decora 🛋️

**Decora** est une application mobile Flutter pour **aménager sa pièce avant d'acheter ses meubles, selon le budget et selon les dimensions de la chambre**.
Avant d'ajouter un meuble, l'application dit tout de suite s'il peut être ajouté ou non : le budget restant le permet-il, et le meuble rentre-t-il dans la pièce ?
Le paiement en ligne n'est pas intégré (perspective). Le client suit ensuite son budget en temps réel, visualise ses meubles en 3D, discute avec un assistant déco (texte, voix, photo, fichier) et joue à un mini-jeu d'aménagement.

---

## Fonctionnalités

| Domaine | Détails |
|---|---|
| Authentification (Firebase Auth) | Inscription email + vérification de l'email, connexion email, connexion Google, mot de passe oublié, déconnexion, session conservée |
| Base de données (Cloud Firestore) | CRUD complet des **pièces** et des **meubles**, listes en temps réel, règles de sécurité par utilisateur |
| Profil | Modification du nom et de la photo (images stockées sur **Cloudinary**) |
| Backend REST | Node.js / Express + **MySQL** : catalogue de meubles 3D, historique de l'assistant, analyses de pièces, scores du jeu |
| Assistant déco | API **Groq** : chat (`openai/gpt-oss-120b`), analyse de photo (modèle vision), lecture de PDF, voix → texte |
| 3D | Visualisation des meubles du catalogue (`flutter_3d_controller`, fichiers `.glb`) |
| Jeu | Mini-jeu **Room Puzzle** réalisé avec **Flame** |
| UX | Transitions animées (OpenContainer, SharedAxis, FadeThrough), indicateurs de chargement, mode hors connexion |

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
├── models/          AppUser, Room, FurnitureItem …
├── repositories/
│   ├── interfaces/  contrats abstraits (AuthRepository, RoomRepository …)
│   └── impl/        implémentations Firebase / API
├── services/        Cloudinary, connectivité …
├── viewmodels/      logique de présentation (ChangeNotifier + Provider)
└── views/           écrans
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
| POST | `/api/users/sync` | Synchronise le profil dans MySQL |
| GET | `/api/users/me/stats` | Statistiques de l'utilisateur |
| GET | `/api/catalog` | Catalogue (filtres `category`, `q`, `maxPrice`) |
| GET | `/api/catalog/categories` | Catégories |
| GET | `/api/catalog/:id` | Fiche d'un meuble |
| POST | `/api/ai/chat` | Message à l'assistant (+ image / PDF optionnel) |
| POST | `/api/ai/analyze-room` | Analyse d'une photo de pièce |
| POST | `/api/ai/transcribe` | Transcription audio |
| GET / DELETE | `/api/ai/analyses` | Historique des analyses |
| GET / DELETE | `/api/chat/sessions` | Historique des conversations |
| POST | `/api/scores` | Enregistre un score |
| GET | `/api/scores/leaderboard` | Classement |
| GET | `/api/cloudinary/signature` | Signature d'envoi Cloudinary |

## Installation

### 1. Base de données
Démarrer MySQL (XAMPP ou WAMP), puis :
```bash
mysql -u root < database/decora.sql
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
flutter_3d_controller · animations · flutter_animate · speech_to_text · flutter_tts ·
Node.js · Express · MySQL · Firebase Admin · Groq API

## Modèles 3D

Les modèles du catalogue de démonstration proviennent des
[glTF Sample Assets de Khronos](https://github.com/KhronosGroup/glTF-Sample-Assets) (licences libres indiquées dans le dépôt d'origine).

## Documentation

- [Rapport de projet (PDF)](docs/Rapport_Decora.pdf) · [version Word](docs/Rapport_Decora.docx) : but de l'application, architecture, code expliqué, tests, sécurité.
- [Rapport technique condensé (PDF)](docs/Rapport_Technique_Decora.pdf) · [version Word](docs/Rapport_Technique_Decora.docx) : l'essentiel du rapport, sans les extraits de code.
- [Guide de soutenance (PDF)](docs/Guide_Soutenance_Decora.pdf) · [version Word](docs/Guide_Soutenance_Decora.docx) : notions des TP, bibliothèques, questions probables.
- [Script de démonstration (10 minutes)](docs/Script_Demo_Decora.md) · [version Word](docs/Script_Demo_Decora.docx) : plan minuté, plan B et questions probables.
- Génération de l'APK : voir la section « Installation » (`flutter build apk --release --dart-define-from-file=config/phone.json`).
