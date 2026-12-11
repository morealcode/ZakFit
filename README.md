# ZakFit

ZakFit est une application iOS de suivi de la nutrition et de l’activité physique. Elle permet d’enregistrer ses repas et ses séances, de suivre ses objectifs et de consulter sa progression.

Le projet comprend deux parties :

- [`zakfit-api`](./zakfit-api/) : API REST développée avec Vapor et Swift. Elle gère les comptes, les données, les objectifs et leur stockage dans MySQL/MariaDB.
- [`zakfit-app`](./zakfit-app/) : application iOS développée avec SwiftUI et organisée selon l’architecture MVVM.

## Conception

Les diagrammes et modèles du projet sont disponibles dans le dossier [`diagrams`](./diagrams/) :

- [Diagramme de cas d’utilisation](./diagrams/usecase.png)
- [Diagramme de classes](./diagrams/diagramme-classes.png)
- [Dictionnaire des données](./diagrams/dictionnaire-donnees.png)
- [Modèle Conceptuel de Données](./diagrams/modele-conceptuel-donnees.png)
- [Modèle Logique de Données](./diagrams/modele-logique-donnees.png)
- [Modèle Physique de Données — MPD.sql](./diagrams/MPD.sql)

## Fonctionnalités réalisées

### Gestion des utilisateurs et du profil
- Inscription d'un utilisateur avec nom, prénom, email et mot de passe.
- Vérification du format de l'adresse email.
- Vérification de la sécurité et de la longueur minimale du mot de passe.
- Vérification de l'unicité de l'adresse email.
- Enregistrement des utilisateurs dans la base de données.
- Hachage des mots de passe avant leur stockage.
- Connexion avec email et mot de passe.
- Authentification via JWT (JSON Web Token).
- Stockage du token d'authentification côté client.
- Gestion et consultation du profil utilisateur.
- Modification des informations personnelles (nom, prénom, email et mot de passe).
- Gestion des informations physiques (taille et poids).
- Gestion des objectifs de santé (perte de poids, prise de masse, maintien).
- Déconnexion de l'utilisateur avec suppression du token JWT.

### Suivi des activités physiques
- Ajout et enregistrement d'une activité physique.
- Sélection du type d'activité (cardio, musculation, yoga, marche)
- Saisie de la durée de l'activité.
- Saisie manuelle des calories brûlées.
- Enregistrement des activités dans la base de données.
- Consultation de l'historique des activités physiques.
- Affichage des informations de chaque séance (date, type d'activité, durée, calories brûlées)

### Suivi de la nutrition et des repas
- Ajout et enregistrement des repas.
- Sélection du type de repas (petit-déjeuner, déjeuner, dîner, collation)
- Recherche et sélection d'aliments dans une base de données de 130 aliments prédéfinis.
- Saisie des quantités consommées pour chaque aliment.
- Calcul automatique des valeurs nutritionnelles en fonction des quantités (calories, protéines, glucides, lipides)
- Calcul des valeurs nutritionnelles totales d'un repas.
- Enregistrement des repas dans la base de données.
- Consultation des repas enregistrés.
- Affichage des détails nutritionnels de chaque repas.
- Calcul du total des calories consommées quotidiennement.
- Calcul de la répartition journalière des macronutriments.

### Gestion des objectifs
- Définition d'un objectif calorique quotidien.
- Personnalisation des objectifs nutritionnels.
- Définition d'objectifs liés à l'activité physique (fréquence des entraînements, calories à brûler, durée des séances)

### Historique et consultation des données
- Consultation de l'historique des repas.
- Consultation de l'historique des activités physiques.
- Affichage des repas par journée.
- Consultation des aliments consommés et de leurs valeurs nutritionnelles.
- Consultation des activités enregistrées et de leurs caractéristiques.

### Architecture et aspects techniques
- Architecture MVVM pour organiser le code.
- Développement de l'interface mobile avec SwiftUI.
- Utilisation d'une base de données relationnelle MySQL.
- Mise en place d'une API RESTful avec Vapor.
- Communication entre l'application mobile et le backend.
- Authentification sécurisée avec JWT.
- Gestion des relations entre les différentes entités de la base de données.
- Protection des mots de passe par hachage.
- Validation des données côté client et serveur.

## Fonctionnalités futures

### Profil
- Ajouter les préférences alimentaires (régime végétarien, sans lactose, etc.) et filtrer les aliments proposés en fonction de celles-ci.

### Repas
- Permettre à l'utilisateur d'ajouter un aliment personnalisé si celui-ci n'est pas disponible.
- Lier les données alimentaires à l'API Open Food Facts.
- Ajouter des graphiques pour visualiser la répartition des macronutriments et l'évolution des calories consommées.

### Activité physique
- Calculer automatiquement les calories brûlées en fonction du type, de la durée et de l'intensité de l'exercice.
- Ajouter une validation des données saisies côté client et serveur.
- Confirmer l'enregistrement des activités et les ajouter à l'historique de l'utilisateur.
- Ajouter des graphiques pour visualiser les calories brûlées, le temps d'activité et la répartition des séances par type.
- Proposer des suggestions personnalisées d'activités pour aider l'utilisateur à atteindre ses objectifs hebdomadaires.
- Ajouter des filtres pour rechercher les activités par type (cardio, musculation, yoga, etc.), durée et période (semaine ou mois).
- Permettre de trier les activités par date (croissante ou décroissante), type d'activité ou durée.

### Objectifs
- Définition des objectifs de santé (perte de poids, prise de masse, maintien du poids)
- Calculer automatiquement un objectif calorique basé sur le métabolisme basal (BMR) et le niveau d'activité physique de l'utilisateur.
- Permettre à l'utilisateur de définir un objectif de poids et un délai pour l'atteindre.
- Adapter automatiquement l'objectif calorique quotidien en fonction de l'objectif de poids.
- Ajouter des alertes et recommandations nutritionnelles en fonction des apports caloriques et des macronutriments.
- Suivre la progression des objectifs de poids, de nutrition et d'activité physique à l'aide de graphiques hebdomadaires et mensuels.
- Mettre en place des notifications internes automatiques et manuelles (rappels de progrès ou messages motivants).

### Rapports et statistiques
- Générer des rapports visuels regroupant les données nutritionnelles et sportives (calories consommées et brûlées, poids, durée d'activité et progression des objectifs).
- Permettre de consulter les statistiques sur différentes périodes (hebdomadaire, mensuelle et annuelle).
- Permettre le téléchargement des rapports au format PDF ou CSV, avec possibilité de choisir la période et les données à exporter.
- Faciliter le partage des rapports avec des professionnels de santé ou des coachs sportifs.

### Administration
- Ajouter une interface d'administration pour gérer les utilisateurs (consultation, recherche, suspension et suppression).
- Permettre la gestion des aliments et des exercices (ajout, modification et suppression).
- Ajouter un tableau de bord présentant les statistiques globales sur les utilisateurs, les repas, les activités physiques et les objectifs atteints.
- Permettre la gestion des retours utilisateurs et des notifications globales.
- Ajouter des outils d'audit de sécurité et de conformité au RGPD.
