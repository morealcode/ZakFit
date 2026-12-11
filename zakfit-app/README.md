# ZakFit iOS

Application iOS de suivi nutritionnel et sportif, développée avec Swift et SwiftUI. L’interface suit l’architecture MVVM et communique avec le backend ZakFit.

## Organisation

Le code est organisé autour des vues SwiftUI, de leurs ViewModels, des modèles de données, des services API et des éléments de thème partagés.

L’application comprend quatre vues :

- Tableau de bord
- Repas
- Activités
- Profil

## Tests

Le projet comprend :

- des **tests unitaires** pour les ViewModels et les calculs ;
- des **tests d’interface** pour vérifier notamment la navigation entre les onglets.

Dans Xcode, lancer les tests avec **Product > Test** (`⌘U`).