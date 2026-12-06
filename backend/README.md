# SERA API

Backend HTTP de l'application Flutter SERA, construit avec Dart Frog.

## Démarrer en développement

Depuis la racine du dépôt :

```bash
cd backend
dart_frog dev
```

Le serveur écoute sur `http://localhost:8080`.

## Lancer le frontend et le backend ensemble

Depuis la racine du projet, utilisez le script fourni :

```bash
./run_sera.sh
```

Ce script démarre automatiquement :

- Dart Frog sur `http://0.0.0.0:8080`.
- Un service VM Dart Frog sur un port libre entre `8183` et `8200`.
- Flutter Linux avec `flutter run -d linux`.

L'application Flutter Linux tente de joindre l'API sur `http://localhost:8080`. Sur Android Emulator, elle utilise automatiquement `http://10.0.2.2:8080`.

Avec `Ctrl+C`, le script arrête les deux processus lancés. Si le backend répond déjà sur `8080`, le script le réutilise au lieu de démarrer une seconde instance.

Pour les lancer manuellement dans deux terminaux :

```bash
# Terminal backend
cd backend
PORT=8080 dart run --enable-vm-service=8183 --enable-asserts .dart_frog/server.dart

# Terminal frontend
cd ..
flutter run -d linux
```

## Routes

- `GET /` : informations de base sur l'API.
- `GET /api/health` : état de santé du serveur.

Pour tester rapidement :

```bash
curl http://localhost:8080/api/health
```

## Donnees fictives

Les comptes sont conserves uniquement en memoire. Ils sont perdus au redemarrage du serveur. Le profil test ci-dessous est charge automatiquement au demarrage.

Utilisez ce profil fictif pour les tests :

| Champ | Valeur |
| --- | --- |
| Nom | Rakoto Test |
| Email | test@sera.mg |
| Telephone | 0340000000 |
| Mot de passe | secret1 |

## Inscription fictive

```bash
curl --noproxy '*' -X POST http://localhost:8080/api/auth/register \
  -H 'Content-Type: application/json' \
  -d '{"name":"Rakoto Test","email":"test@sera.mg","phone":"0340000000","password":"secret1","acceptedTerms":true}'
```

## Connexion fictive

```bash
curl --noproxy '*' -X POST http://localhost:8080/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"test@sera.mg","password":"secret1"}'
```

La connexion retourne un utilisateur et un jeton Bearer fictif. Il n'est pas necessaire de configurer une base de donnees.

## API complete des fonctionnalites

Tous les etats sont conserves en memoire. Les donnees reviennent aux valeurs initiales apres redemarrage.

| Fonctionnalite front | Methode | Endpoint | Utilisation |
| --- | --- | --- | --- |
| Authentification | POST | `/api/auth/register`, `/api/auth/login` | Inscription et connexion |
| Favoris accueil | GET, POST | `/api/favorites` | Lire ou ajouter-retirer un favori |
| Reglages | GET, PUT | `/api/settings` | Lire ou sauvegarder tous les reglages |
| Contacts d'urgence | GET, POST, DELETE | `/api/contacts` | Lire, ajouter ou supprimer un contact |
| Notifications | GET, PUT | `/api/notifications` | Lire ou marquer les notifications comme lues |
| Alertes | GET, POST | `/api/alerts` | Lire ou enregistrer une alerte |
| Conversation | GET, POST, DELETE | `/api/conversations` | Lire, ajouter ou effacer les messages |
| Sous-titres | GET, POST, DELETE | `/api/subtitles` | Lire, ajouter ou effacer les segments |
| Publications signes | GET, POST | `/api/signs` | Lire ou publier une video fictive |
| Likes et vues signes | POST | `/api/signs_interaction` | Actions like, share ou view |
| Pictogrammes | GET | `/api/visual?q=...&category=...` | Recherche par texte et categorie |
| Lecture pictogramme | POST | `/api/visual` | Enregistrer l'action de synthese vocale |

Les mutations acceptent du JSON avec `Content-Type: application/json`. L'origine web locale est autorisee par les en-tetes CORS des routes.

## Déploiement Docker

Depuis la racine du dépôt :

```bash
docker build -t sera-backend ./backend
docker run --rm -p 8080:8080 -e PORT=8080 sera-backend
```

Le service écoute sur toutes les interfaces et utilise la variable `PORT` fournie par l'hébergeur. Vérifiez-le avec:

```bash
curl https://<adresse-publique>/api/health
```

Une plateforme Docker peut utiliser `backend/Dockerfile` comme Dockerfile de l'application.

## Déployer sur Render

Le fichier `render.yaml` à la racine du dépôt crée automatiquement le service Docker `sera-backend`:

1. Poussez les changements sur GitHub.
2. Dans Render, ouvrez **Blueprints** puis **New Blueprint Instance**.
3. Sélectionnez le dépôt `rasanjivel/Sera`.
4. Validez le Blueprint et attendez que `/api/health` réponde.
5. Copiez l'URL HTTPS Render, par exemple `https://sera-backend.onrender.com`.

Render fournit automatiquement la variable `PORT` au conteneur.

## Relier le frontend au backend déployé

Construisez le frontend avec l'adresse HTTPS publique du backend:

```bash
flutter build web --dart-define=SERA_API_BASE_URL=https://<adresse-publique>
flutter build apk --dart-define=SERA_API_BASE_URL=https://<adresse-publique>
```

Pour Linux:

```bash
flutter build linux --dart-define=SERA_API_BASE_URL=https://<adresse-publique>
```

Sans `SERA_API_BASE_URL`, le frontend continue d'utiliser `localhost` ou `10.0.2.2` pour le développement local.
