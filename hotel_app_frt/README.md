# Hotel Elbahia

Projet Flutter pour Chrome et Android. Le dossier qui contient ce fichier et pubspec.yaml est la racine du projet. Les sept écrans de la branche Frontend utilisent les services Firebase de backend-demo.

## Mise à jour depuis la version précédente

- Extrayez le ZIP dans un nouveau dossier. Copiez votre fichier privé `.env` à côté de `Lancer-Chrome.cmd` puis lancez ce script. Gardez `ENREGISTRER_PERSONNES=false` avec les règles actuelles.
- Le nouveau thème et les six photos proviennent de la branche Frontend, commit `3373e71`. Les chambres, les réservations et les avis restent liés au projet Firebase de l’équipe.
- Les fichiers JPEG sont inclus. Aucune modification des règles ou des documents Firestore n’est nécessaire pour afficher les photos.

## Démarrage sur Windows avec Chrome

1. Décompressez toute l’archive dans un nouveau dossier. Gardez vos anciennes copies et votre configuration privée.
2. Utilisez Flutter avec Dart 3.14 ou plus récent, inférieur à 4, et Flutter 3.47 ou plus récent selon les fichiers de dépendances fournis. Vérifiez avec `flutter --version`.
3. Ouvrez **Lancer-Chrome.cmd**. Le script installe les dépendances, lance les tests locaux et ouvre le fichier .env si la clé Web manque.
4. Dans .env, mettez la valeur du projet partagé après `FIREBASE_WEB_API_KEY=` sans guillemets. Demandez-la en privé à la personne responsable de Firebase. Enregistrez, fermez le Bloc-notes et relancez le script. Si vous avez déjà le .env de la démo, copiez-le à côté de pubspec.yaml.
5. Choisissez **Voir les chambres** puis connectez-vous ou créez un compte fictif. Le menu ⋯ donne accès au profil, aux réservations et à la déconnexion.

Les tests du lanceur ne contactent pas le projet Firebase. L’application utilise ensuite le projet partagé réel. Une réservation confirmée bloque les nuits. Utilisez des données et chambres de test. Annulez vos essais avant le jour d’arrivée.

## Commandes manuelles dans PowerShell

Ouvrez le terminal dans le dossier contenant pubspec.yaml.

```powershell
if (!(Test-Path .env)) { Copy-Item .env.example .env }
notepad .env
flutter pub get
flutter test
flutter run -d chrome --dart-define-from-file=.env
```

Pour Android, renseignez aussi FIREBASE_ANDROID_API_KEY et placez le fichier du projet pour com.example.hotel_booking dans android/app/google-services.json. Avec un téléphone ou un émulateur connecté, utilisez `flutter run --dart-define-from-file=.env` en choisissant cet appareil. Ne publiez pas .env ni google-services.json. Le projet livré cible Chrome et Android.

## Configuration Firebase de l’équipe

- Gardez le projet désigné dans lib/firebase_options.dart. Il doit avoir Authentication par e-mail et mot de passe et Cloud Firestore configurés. La liste des chambres exige une connexion, conformément aux règles fournies.
- Les documents **rooms** doivent contenir numero et type en texte, prix en nombre, capacite en entier positif, description en texte et active à true pour apparaître. imageUrl est facultatif. Une image HTTPS accessible dans imageUrl est prioritaire. Pendant son chargement ou en cas d’échec, la photo locale correspond au type de chambre, puis à la capacité si le type est inconnu. HOTEL_IMAGE_URL permet de remplacer la photo de l’accueil.

| Type de chambre | Photo dans assets/images |
| --- | --- |
| Simple | room_1p.jpg |
| Double | room_2p.jpg |
| Triple | room_3p2.jpg |
| Familiale | room_fm.jpg |
| Luxe ou suite | room_luxe2.jpg |


- Les règles originales de backend-demo suffisent pour les profils, la recherche, les réservations et leur annulation. Par défaut, le nombre de personnes sert au filtrage et au contrôle de capacité sans ajouter de champ aux réservations.
- Les avis sont déjà activés sur le projet partagé selon les essais de l’équipe. Le fichier **firestore.rules** contient également une extension facultative pour enregistrer le nombre de personnes. Ne remplacez pas les règles en ligne pour cette mise à jour. Activez **ENREGISTRER_PERSONNES=true** uniquement si l’équipe publie les règles acceptant ce champ. Les anciens séjours restent lisibles.
- Les avis sont lisibles par les comptes connectés pour une chambre active. Chaque compte peut publier un avis par chambre avec un nom affiché ou un pseudo. L’identifiant du compte est l’identifiant du document d’avis. Le profil privé reste séparé.
- Aucun script du projet ne déploie les règles et aucun compte ni chambre n’est créé automatiquement.

## Vérification fonctionnelle sur un projet de test

| Parcours | Résultat attendu |
| --- | --- |
| Créer un compte, changer le téléphone puis se reconnecter | Le profil conserve le changement. |
| Choisir une chambre pour deux personnes et un séjour de deux nuits | La capacité est contrôlée et le total vaut deux fois le tarif. |
| Essayer huit nuits ou une date passée | La confirmation est bloquée. |
| Réserver puis actualiser la page Mes réservations | Le séjour confirmé reste dans Firestore. |
| Rechercher les mêmes nuits sur un deuxième compte | La chambre est absente et le premier historique reste privé. |
| Annuler un séjour futur | Les nuits sont libérées et la ligne reste visible avec le statut Annulée. |
| Publier un avis après activation des règles | Le commentaire persiste et un second avis du même compte est refusé. |

Les dates de séjour et la limite d’annulation utilisent les jours UTC du backend. Les identifiants de chambres restent des chaînes Firestore. Les prix et les nuits sont revérifiés dans la transaction de réservation. L’application n’annonce aucun e-mail de confirmation de réservation. Le lien de réinitialisation du mot de passe est envoyé par Firebase Authentication.
