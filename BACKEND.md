# Documentation du backend - Hotel Management

## Technologies
- Flutter et Dart
- Firebase Authentication
- Cloud Firestore

## Architecture

- lib/domain/models : modèles de données
- lib/data/services : services Firebase
- test : tests unitaires

## Fonctionnalités

### AuthService
- register() : inscription
- login() : connexion
- logout() : déconnexion
- resetPassword() : réinitialisation du mot de passe

### UserService
- addUser() : création du profil
- getUser() : consultation du profil
- updateUser() : modification du profil

### RoomService
- getRooms() : récupération des chambres
- getRoomById() : détails d'une chambre
- getRoomsByCapacity() : filtrage par capacité
- getAvailableRooms() : recherche par dates

### ReservationService
- calculerNuits() : calcul du nombre de nuits
- calculerPrix() : calcul du prix total
- reserver() : création d'une réservation
- getMyReservations() : historique du client
- annulerReservation() : annulation

## Base de données
- users : profils des clients
- rooms : chambres
- reservations : réservations
- rooms/{roomId}/nuits : nuits réservées

## Règles métier
- Séjour de 1 à 7 nuits
- Interdiction des doubles réservations
- Calcul automatique du prix
- Annulation avant le jour d'arrivée
- Conservation de l'historique

## Intégration
Cette branche contient les modèles et les services du backend.
Les écrans et le point d'entrée Flutter restent à intégrer.
Configurer Firebase et récupérer les variables auprès du responsable.
Utiliser .env.example comme modèle pour créer .env.
Ne jamais publier les clés API.

## Tests
Installer les dépendances avec flutter pub get.
Exécuter les tests unitaires avec flutter test.
