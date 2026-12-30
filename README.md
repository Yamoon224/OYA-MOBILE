# Application mobile

Flutter (Android et iOS) pour les clients : catalogue, réservation, mes réservations (consultables hors ligne), profil et réglages des notifications.

## Démarrer

```sh
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:8000
```

Sans `API_URL`, l'application utilise l'API de production (`https://oya.jss-gn.com`). `10.0.2.2` désigne la machine de développement depuis l'émulateur Android. Sur un téléphone, donnez l'adresse de la machine sur le réseau local et lancez l'API avec `php artisan serve --host=0.0.0.0`.

En production, `API_URL` doit être en HTTPS : le HTTP en clair n'est autorisé que dans la version de débogage Android et sur le réseau local iOS.

## Vérifier

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test --coverage
```

`test/contract_test.dart` échoue si l'application lit un champ ou appelle un chemin que
`contracts/openapi.yaml` ne garantit pas.

### Parcours complet sur un appareil

Avec une API de démonstration neuve en marche (voir son README) et un émulateur ou un téléphone :

```sh
flutter test integration_test --dart-define=API_URL=http://10.0.2.2:8000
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

- **Notifications push :** créer un projet Firebase, puis construire avec `--dart-define=` pour
  `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID` et `FIREBASE_PROJECT_ID`. Sans ces
  quatre valeurs, le push reste désactivé. Côté serveur, renseigner `FIREBASE_CREDENTIALS`. Sur iOS,
  activer en plus la capacité « Push Notifications » et déposer la clé APNs dans Firebase.
- **Suivi des erreurs :** `--dart-define=SENTRY_DSN=...` (erreurs de l'application ; les plantages
  natifs ne sont pas remontés).
- Remplacer l'identifiant `com.example.reservation_mobile`, l'icône et l'écran de démarrage.
- Signer les versions avec vos comptes Google Play et Apple Developer (la compilation iOS demande un Mac).

La police Fira Sans est embarquée (licence SIL OFL, `assets/fonts/OFL.txt`).
