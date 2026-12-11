# ZakFit API

Backend REST de ZakFit, développé en Swift avec Vapor et Fluent. Il gère l’authentification, les profils, les objectifs, les aliments, les repas, les activités et le tableau de bord. Les données sont stockées dans MySQL/MariaDB avec le pilote Fluent MySQL.

Le contrôleur `TableauDeBordController.swift` utilise quelques requêtes SQL paramétrées pour calculer les agrégats nutritionnels et d’activité.

## Configuration de développement

Le backend utilise le fichier `.env.development` pour les paramètres locaux de connexion à la base de données et la clé JWT. Vapor charge ce fichier au démarrage en environnement `development`.

Crée ce fichier à la racine du dossier `zakfit-api` avec les variables suivantes :

```dotenv
DATABASE_HOST=127.0.0.1
DATABASE_PORT=3306
DATABASE_USERNAME=root
DATABASE_PASSWORD=
DATABASE_NAME=zakfit
JWT_SECRET=zakfit-test-secret-key-minimum-32-chars
```

## Lancement

Depuis le dossier `zakfit-api` :

```bash
swift run ZakfitApi migrate
swift run ZakfitApi seed-aliments
swift run ZakfitApi seed-demo-data
swift run ZakfitApi serve
```

La base de données doit être accessible et la configuration de l’application doit fournir les paramètres de connexion ainsi qu’un JWT_SECRET d’au moins 32 caractères.

## Documentation Swagger

Après le lancement du backend, ouvrir :

http://localhost:8080/docs.html

## Commandes de données

Exécuter les commandes depuis zakfit-api avec swift run ZakfitApi [commande].

| Commande | Description |
|---|---|
| `seed-aliments` | Ajoute les aliments de démonstration manquants. |
| `clear-aliments --confirm` | Supprime tous les aliments. |
| `seed-demo-data` | Ajoute les données de démonstration pour le compte démo. |
| `clear-demo-data --confirm` | Supprime les données de démonstration. |

Les commandes de suppression nécessitent --confirm.

Compte démo :
- Email : demo@zakfit.local
- Mot de passe : ZakfitDemo123!

## Tests

Exécuter les tests du backend depuis ce dossier :
```bash
swift test
```