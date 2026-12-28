# Application mobile

Flutter (Android et iOS) pour les clients : catalogue, réservation, mes réservations (consultables hors ligne), profil et réglages des notifications.

## Démarrer

```sh
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:8000
```

`10.0.2.2` désigne la machine de développement depuis l'émulateur Android (valeur par défaut). Sur un téléphone, donnez l'adresse de la machine sur le réseau local et lancez l'API avec `php artisan serve --host=0.0.0.0`.

En production, `API_URL` doit être en HTTPS : le HTTP en clair n'est autorisé que dans la version de débogage Android et sur le réseau local iOS.

## Vérifier

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
```

## Organisation

```
lib/core/                 client HTTP, stockage chiffré, thème, textes, formats
lib/features/<nom>/data/          dépôts : seuls à connaître l'API et le cache
lib/features/<nom>/domain/        modèles
lib/features/<nom>/presentation/  contrôleurs Riverpod et écrans
```

Les dépôts sont écrits à la main d’après `contracts/openapi.yaml`, copie du contrat de l’[API](https://github.com/Yamoon224/OYA-BACKEND) (ils ne sont pas générés).

## Avant publication

- **Notifications push :** créer un projet Firebase, ajouter `firebase_messaging`, implémenter `PushTokens` (`lib/core/push/push_tokens.dart`) et le remplacer dans `pushTokensProvider`. Côté serveur, renseigner `FIREBASE_CREDENTIALS`.
- Remplacer l'identifiant `com.example.reservation_mobile`, l'icône et l'écran de démarrage.
- Signer les versions avec vos comptes Google Play et Apple Developer (la compilation iOS demande un Mac).
- La police Fira Sans des jetons de design n'est pas embarquée : la police du système est utilisée.
