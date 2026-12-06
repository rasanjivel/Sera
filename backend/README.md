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

## Donnees fictives

Les comptes sont conserves uniquement en memoire. Ils sont perdus au redemarrage du serveur et aucun compte n'est fourni par defaut.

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
