# Hôtel - Démo du backend
Les écrans de test utilisent le projet Firebase partagé. Utilisez des comptes fictifs.

## Chrome
Installer Flutter avec Dart >= 3.14 et < 4 et Chrome. Depuis la racine du projet, sous PowerShell

    if (!(Test-Path .env)) { Copy-Item .env.example .env }

Renseigner FIREBASE_WEB_API_KEY dans .env avec la valeur fournie en privé par la responsable du backend. Puis lancer

    flutter pub get
    flutter run -d chrome --dart-define-from-file=.env

## Android
Renseigner FIREBASE_ANDROID_API_KEY dans .env et placer le fichier Firebase pour com.example.hotel_booking dans android/app/google-services.json. Connecter un appareil Android puis lancer

    flutter pub get
    flutter run --dart-define-from-file=.env

Ne pas publier .env ni google-services.json. Pour vérifier les modèles, exécuter flutter test.
