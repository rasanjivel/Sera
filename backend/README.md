# SERA API

Backend HTTP de l'application Flutter SERA, construit avec Dart Frog.

## Démarrer en développement

Depuis la racine du dépôt :

```bash
cd backend
dart_frog dev
```

Le serveur écoute sur `http://localhost:8080`.

## Routes

- `GET /` : informations de base sur l'API.
- `GET /api/health` : état de santé du serveur.

Pour tester rapidement :

```bash
curl http://localhost:8080/api/health
```
