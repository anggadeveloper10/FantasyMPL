# MPL Indonesia app

## Connecting to the backend

Start the backend from the `Backend` directory. It listens on port `3001` by
default and exposes its API under `/api`.


```powershell
flutter build apk --debug --no-pub
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

Run both commands from the `User` directory. If the computer's LAN address
changes, update the Android default in `lib/core/constants/api_constants.dart`
or override it with `--dart-define=API_BASE_URL=...`. The backend must be
running on port `3001`, both devices must be on the same Wi-Fi, and the
computer's firewall must allow incoming connections on port `3001`. Gradle is
configured for one worker and a 1.5 GB heap to reduce peak memory use. Set
`API_BASE_URL` to an HTTPS endpoint for production deployments.
