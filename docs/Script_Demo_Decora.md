# Decora — Script de démonstration (10 minutes)

_Aide-mémoire pour la présentation orale et les questions sur le code._


## 1. Le pitch (30 secondes)

« **Decora** est un carnet de décoration intelligent. On crée ses pièces avec leurs dimensions et leur budget, on y range ses meubles, et l’application suit en temps réel ce qu’on dépense. On peut explorer des meubles en 3D, demander conseil à un assistant IA, même avec une photo ou un PDF, et se détendre avec un petit jeu de placement de meubles. Tout est protégé : chaque utilisateur ne voit que ses données. »

**Chiffres à placer** : 17 écrans, 5 onglets, 70 fichiers Dart (environ 6 800 lignes), 23 fichiers JavaScript, 37 tests automatiques, 7 tables MySQL, plus de 30 commits.


## 2. Avant la démonstration (checklist)


### La veille

- Compiler l’APK final avec `config/phone.json` et l’installer sur ton téléphone (`adb install -r` ou envoi du fichier).
- Vérifier que le PC et le téléphone sont sur le **même Wi-Fi** et que l’adresse du PC est toujours `192.168.0.8` (`ipconfig`). Si elle a changé, modifier `mobile/config/phone.json` puis recompiler.
- Autoriser le port 3000 dans le pare-feu Windows (réseau privé). Commande à lancer dans un PowerShell **administrateur** : `New-NetFirewallRule -DisplayName "Decora API" -Direction Inbound -Protocol TCP -LocalPort 3000 -Action Allow -Profile Private`.
- Créer un compte de démonstration avec ton **vrai email**, cliquer sur le lien de vérification, et préparer une pièce « Chambre » (budget 2 500 DT) avec deux meubles.
- Ouvrir une fois le catalogue et une fiche 3D : le premier chargement des modèles prend quelques secondes.
- Enregistrer une **vidéo de secours** du parcours complet (le jour J, une panne de Wi-Fi est la première cause d’échec).


### 10 minutes avant

- Démarrer MySQL (XAMPP) puis le backend : `cd backend` puis `npm start`.
- Sur le **téléphone**, ouvrir `http://192.168.0.8:3000/api/health` dans le navigateur : la réponse doit contenir `"status":"ok"` et `"database":"ok"`.
- Ouvrir VS Code sur le dossier `decora` avec ces fichiers dans des onglets : `auth_gate.dart`, `firebase_auth_repository.dart`, `firestore.rules`, `rooms_viewmodel.dart`, `locator.dart`, `ai.service.js`, `room_puzzle_game.dart`.
- Ouvrir le rapport PDF aux pages des schémas (architecture, MVVM, base de données, séquence de l’assistant).
- Désactiver les notifications, régler le volume (lecture vocale) et mettre l’écran en veille longue.


## 3. Déroulé minuté (10 minutes)

**Plan de la démonstration**

| Temps | Partie | Ce que tu fais à l’écran | Ce que tu dis |
| --- | --- | --- | --- |
| 0:00 → 0:45 | Introduction | Écran de démarrage, onboarding | Le pitch. Annonce le plan : sécurité, données, extras. |
| 0:45 → 2:30 | Authentification | Inscription : envoie le formulaire vide, puis un mot de passe faible pour montrer les erreurs. Montre l’écran « Vérifier l’email ». Passe sur le compte déjà vérifié. Ferme et rouvre l’application. | Validation en français, email de vérification obligatoire, **session persistante** : aucun écran de connexion à la réouverture. Mentionne Google et « mot de passe oublié ». |
| 2:30 → 4:30 | Pièces et budget (Firestore) | Crée une pièce, ajoute un meuble « à acheter » à 900 DT, un deuxième pour dépasser le budget : la barre devient rouge. Marque un meuble acheté. Supprime un meuble par balayage. | **CRUD complet** et **temps réel**. Le budget compte les meubles à acheter et achetés, pas ceux que l’on possède déjà. Confirmation avant suppression. |
| 4:30 → 5:15 | Profil et Cloudinary | Change le nom, puis la photo de profil. | L’image part vers **Cloudinary**, seule l’adresse est enregistrée dans Firestore. Montre le résultat dans le tableau de bord Cloudinary si tu as le temps. |
| 5:15 → 6:30 | Catalogue 3D | Ouvre le catalogue, filtre « Canapé », ouvre une fiche, fais tourner le modèle, appuie sur « Ajouter à une pièce », puis montre le budget mis à jour. | Données **MySQL** servies par le backend, modèles **GLB** affichés par la visionneuse 3D. Le meuble ajouté devient un document Firestore. |
| 6:30 → 8:00 | Assistant IA | Pose une question suggérée. Joins une photo, puis dicte une question au micro. Appuie sur le haut-parleur. Montre l’analyse de pièce avec une photo. | La clé de l’IA reste **sur le serveur**. L’assistant comprend photos et PDF, garde l’historique et répond en français. |
| 8:00 → 9:00 | Jeu Flame | Joue le niveau 1 : place un meuble au bon endroit, puis rate-en un volontairement. Montre le résultat et le classement. | Moteur **Flame**, glisser-déposer, aimantation. Score enregistré dans MySQL, classement par joueur. |
| 9:00 → 10:00 | Architecture et conclusion | Passe dans VS Code ou dans le rapport : schéma d’architecture, MVVM, règles Firestore. | MVVM, interfaces de repositories, règles de sécurité, 37 tests. Termine par les limites honnêtes et les perspectives. |

> **Conseil de timing** — Les parties les plus longues à l’écran sont la vérification de l’email et le premier chargement de la 3D. Prépare-les avant (compte déjà vérifié, catalogue déjà ouvert) et ne garde en direct que ce qui est rapide. Il vaut mieux montrer six fonctions bien maîtrisées que dix en courant.


## 4. Plan B : si quelque chose ne marche pas

**Pannes possibles et réaction**

| Panne | Réaction |
| --- | --- |
| Pas de Wi-Fi ou téléphone qui ne joint pas le PC | Bascule sur l’émulateur ou sur la vidéo de secours. L’authentification, les pièces et le profil fonctionnent via Firebase même sans le backend ; seuls catalogue, assistant et jeu en ont besoin. |
| Le mail de vérification n’arrive pas | Regarde les spams, utilise « Renvoyer », ou passe au compte déjà vérifié. Explique le principe avec le schéma du parcours d’authentification. |
| Le modèle 3D ne charge pas | L’application affiche la photo du meuble avec « Modèle 3D indisponible hors ligne » : c’est la gestion d’erreur prévue, dis-le. |
| L’assistant répond une erreur | Message clair affiché (quota ou réseau). Relance une fois ; sinon montre la capture du rapport (figure 7). |
| La dictée vocale ne capte rien | Écris la question au clavier et passe à la lecture vocale. La dictée dépend du service vocal de Google sur le téléphone. |
| Connexion Google refusée | Utilise l’email. Rappelle que la connexion Google dépend des empreintes SHA-1 enregistrées dans Firebase. |


## 5. Questions probables et réponses courtes


### Architecture et programmation orientée objet

**Questions sur l’architecture**

| Question | Réponse courte | Où le montrer |
| --- | --- | --- |
| C’est quoi MVVM ? | Trois couches : la **vue** affiche, le **ViewModel** garde l’état et la logique, le **modèle** représente les données. La vue ne parle jamais directement à Firebase. | `rooms_screen.dart`, `rooms_viewmodel.dart` |
| Pourquoi des interfaces de repositories ? | Pour ne pas dépendre d’une technologie : le ViewModel connaît `RoomRepository`, pas Firestore. On peut remplacer l’implémentation ou la **simuler dans les tests**. | `room_repository.dart`, `firestore_room_repository.dart` |
| Où est la programmation orientée objet ? | Modèles immuables, interfaces abstraites, **polymorphisme** (une interface, plusieurs implémentations), **héritage** (`BaseViewModel`), composition de widgets. | Tableau 9 du rapport |
| Pourquoi Provider ? | Il diffuse l’état des ViewModels aux écrans avec `ChangeNotifier`. Il est simple, officiel et suffisant pour cette taille d’application. | `home_shell.dart` |
| À quoi sert get_it ? | À **injecter les dépendances** : on enregistre une fois quelle implémentation correspond à chaque interface, au démarrage. | `locator.dart` |
| Que fait `BaseViewModel.runBusy` ? | Il active le chargement, exécute l’action, convertit toute erreur en message français et coupe le chargement dans un `finally`. | `base_viewmodel.dart` |
| Comment gères-tu les erreurs ? | Une classe `AppException` traduit les erreurs Firebase, Firestore et réseau en messages français. Aucun code brut n’est affiché. | `app_exception.dart` |


### Firebase et sécurité

**Questions sur Firebase**

| Question | Réponse courte | Où le montrer |
| --- | --- | --- |
| Comment la session reste-t-elle ouverte ? | Firebase enregistre la session sur le téléphone. Au démarrage, `AuthGate` écoute `userChanges()` et choisit l’écran : accueil si connecté, connexion sinon. | `auth_gate.dart` |
| Comment fonctionne la vérification de l’email ? | À l’inscription, `sendEmailVerification` envoie un lien. L’écran de vérification interroge Firebase toutes les 3 secondes ; dès que c’est validé, l’accueil s’affiche. | `verify_email_screen.dart` |
| Pourquoi rafraîchir le jeton après la vérification ? | Les règles Firestore lisent `email_verified` **dans le jeton**. Sans `getIdToken(true)`, il resterait faux jusqu’à une heure et les lectures seraient refusées. | `reloadAndCheckEmailVerified` |
| Explique tes règles de sécurité. | `isOwner(uid)` : connecté, propriétaire du chemin et email vérifié. `validRoom()` contrôle les champs. Tout le reste est interdit (`allow … if false`). | `firestore.rules` |
| Un utilisateur peut-il lire les données d’un autre ? | Non : les données sont sous `users/{uid}` et la règle compare `request.auth.uid` à `uid`. Un script de test l’a vérifié (accès croisé refusé). | Rapport, chapitre 7.5 |
| Comment marche le temps réel ? | `snapshots()` renvoie un **flux**. À chaque changement côté Firestore, le flux émet, le ViewModel notifie et l’écran se redessine. | `watchRooms`, `_listen` |
| Et hors ligne ? | Une bannière annonce le mode hors ligne, et Firestore garde un cache local : les données déjà chargées restent consultables, les écritures se synchronisent au retour du réseau. | `offline_banner.dart` |
| Pourquoi supprimer les meubles avec un lot ? | Un `WriteBatch` est **atomique** : soit tout est supprimé, soit rien. On évite les meubles orphelins. | `deleteRoom` |
| Que se passe-t-il si on vide un champ obligatoire ? | La validation du formulaire affiche un message sous le champ ; les règles Firestore refuseraient de toute façon l’écriture. | `validators.dart` |


### Backend, base de données et IA

**Questions sur le backend et l’IA**

| Question | Réponse courte | Où le montrer |
| --- | --- | --- |
| Pourquoi un backend alors que Firebase existe ? | Pour **cacher la clé de l’IA** (une clé dans l’APK peut être extraite), utiliser une base relationnelle pour le catalogue et le classement, et centraliser la logique (PDF, historique). | Rapport, chapitre 4.2 |
| Comment le serveur sait-il qui appelle ? | L’application envoie le jeton Firebase en `Bearer`. Le serveur le vérifie avec le SDK Admin (`verifyIdToken`) et refuse un email non vérifié. | `auth.js` |
| Comment protèges-tu la base MySQL ? | Requêtes **paramétrées** (`?`) contre l’injection SQL, validation des entrées, contraintes `CHECK` et clés étrangères. | `catalog.repository.js`, `decora.sql` |
| Comment l’assistant lit-il un PDF ? | Le serveur extrait le texte avec `pdf-parse` et le joint à la question, entre guillemets triples. Une image est envoyée en base64 à un modèle de vision. | `ai.service.js` |
| Pourquoi deux modèles ? | Un modèle texte pour les conversations et un modèle de **vision** quand une image est jointe. | `chat()` dans `ai.service.js` |
| À quoi sert l’invite système ? | Elle impose la langue, la longueur, le format et le sujet : si la question n’a pas de rapport avec la décoration, l’assistant recentre la conversation. | `SYSTEM_PROMPT` |
| Comment limites-tu les abus ? | 20 requêtes par minute et par utilisateur, fichiers de 8 Mo maximum et types contrôlés, `helmet` pour les en-têtes. | `routes/index.js`, `upload.js` |
| Comment garantis-tu que l’IA ne suggère pas de faux meubles ? | On lui donne la liste du catalogue et on lui impose de répondre en JSON avec des identifiants du catalogue ; le serveur retrouve ensuite chaque meuble dans MySQL. | `analyzeRoom` |
| Quelle différence entre SQL et Firestore ici ? | Firestore : données de l’utilisateur, temps réel, règles par document. MySQL : catalogue et classement, jointures, contraintes, agrégats (`MAX`, `GROUP BY`). | Figure 6 du rapport |
| Cloudinary non signé, est-ce risqué ? | Oui, un peu : quiconque connaît le preset peut envoyer des images. Acceptable ici ; la route `/cloudinary/signature` prépare un envoi signé. | Rapport, chapitre 16 |


### Flame, 3D, tests et gestion de projet

**Questions sur le jeu, les tests et le projet**

| Question | Réponse courte | Où le montrer |
| --- | --- | --- |
| Comment fonctionne ton jeu Flame ? | `FlameGame` gère une boucle de jeu. Les éléments sont des **composants** ; les meubles utilisent `DragCallbacks`. Au relâchement, on mesure la distance à l’emplacement : proche → aimanté, sinon retour au plateau. | `room_puzzle_game.dart` |
| Pourquoi lire la taille dans `onLoad` ? | Dans le constructeur, la taille n’est pas encore connue : Flame lève « size is not ready yet ». `onLoad` et `onGameResize` s’exécutent quand elle l’est. | `onLoad` |
| Comment est calculé le score ? | 100 par meuble, plus 10 par seconde gagnée sur le temps de référence, moins 20 par erreur, jamais négatif. Cette logique est testée séparément du moteur. | `PuzzleScoring` |
| Comment affiches-tu la 3D ? | Avec `flutter_3d_controller` : un fichier GLB chargé par URL, rotation au doigt, zoom, rotation automatique. Si le chargement échoue, la photo s’affiche. | `catalog_detail_screen.dart` |
| Comment as-tu testé ? | 37 tests automatiques (ViewModels avec faux repositories, jeu simulé avec un doigt virtuel), 19 vérifications d’intégration Firebase et un parcours complet sur émulateur. | Rapport, chapitre 15 |
| Quelle a été ta plus grosse difficulté ? | Les règles Firestore avec la vérification de l’email : le profil devait être créé **avant** la vérification, et le jeton devait être rafraîchi après. Autre piège : MySQL renvoie les prix en texte, ce qu’un test a révélé. | Rapport, 7.5 et 9.4 |
| Comment as-tu organisé ton travail ? | Un commit par fonctionnalité, messages en français « feat / fix / chore / docs », vérifiés avant publication. | Annexe B du rapport |
| Qu’est-ce qui n’est pas terminé ? | Backend non déployé (réseau local), connexion Google, voix et iOS à confirmer sur appareil, favoris pas encore dans l’interface. C’est écrit dans le rapport (15.5 et 19). | Rapport, chapitre 19 |


### Questions générales sur Flutter

**Questions générales**

| Question | Réponse courte |
| --- | --- |
| Stateless ou Stateful ? | Un `StatelessWidget` n’a pas d’état interne ; un `StatefulWidget` en a un (contrôleurs de texte, minuteurs) et se reconstruit avec `setState`. Ici, l’état partagé passe par les ViewModels. |
| À quoi sert `BuildContext` ? | À situer un widget dans l’arbre : on s’en sert pour le thème, la navigation et pour retrouver un ViewModel avec Provider. |
| `Future` ou `Stream` ? | Un `Future` donne **une** valeur plus tard (une connexion) ; un `Stream` en donne **plusieurs** au fil du temps (la liste des pièces en temps réel). |
| `watch` ou `read` avec Provider ? | `watch` reconstruit le widget à chaque changement ; `read` lit une fois sans écouter, par exemple dans un bouton. |
| C’est quoi le hot reload ? | Il injecte le nouveau code dans l’application en cours d’exécution en gardant son état, pour itérer très vite. |
| Pourquoi `--dart-define-from-file` ? | Pour fournir l’adresse du serveur et les paramètres Cloudinary à la compilation, sans les écrire dans le code ni les versionner. |


## 6. Ce que tu peux dire pour conclure

« Decora couvre toutes les exigences du sujet : authentification complète avec vérification, Firestore sécurisé, profil avec Cloudinary, architecture MVVM orientée objet, validation, hors-ligne. J’y ai ajouté un backend MySQL, un assistant IA, un catalogue 3D et un jeu Flame. Je sais ce qui reste à valider sur appareil, et je l’ai écrit dans mon rapport. »

> **Si tu ne sais pas répondre** — Dis-le simplement, puis explique **comment tu chercherais** (documentation Firebase, code du projet). Une réponse honnête et structurée vaut mieux qu’une invention. Le rapport contient les extraits de code expliqués : appuie-toi sur lui.
