# MPL Indonesia app

## Connecting to the backend

Start the backend from the `Backend` directory. It listens on port `3001` by
default and exposes its API under `/api`.

Windows, macOS, Linux, and web builds use `http://127.0.0.1:3001/api` by
default. Android builds use `http://192.168.1.9:3001/api` by default to reach
this development machine from a physical device. To use the Android emulator,
override the default with `http://10.0.2.2:3001/api`.

```powershell
flutter build apk --debug --no-pub
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

Run both commands from the `User` directory. If the computer's LAN address
changes, update the Android default in `lib/core/constants/api_constants.dart`
or override it with `--dart-define=API_BASE_URL=...`. Before installing, open
`http://192.168.1.9:3001/api/health` in the phone's browser. The backend must be
running on port `3001`, both devices must be on the same Wi-Fi, and the
computer's firewall must allow incoming connections on port `3001`. Gradle is
configured for one worker and a 1.5 GB heap to reduce peak memory use. Set
`API_BASE_URL` to an HTTPS endpoint for production deployments.
