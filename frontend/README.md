# eunoia

A new Flutter project.

## Google sign-in

Create a Google OAuth **Web application** client ID in Google Cloud Console and
add the app's web origin to its authorized JavaScript origins. Use the same web
client ID for the backend's `GOOGLE_CLIENT_ID` setting. Run/build the web app
with that ID:

```powershell
flutter run -d chrome --dart-define=GOOGLE_CLIENT_ID=YOUR_CLIENT_ID.apps.googleusercontent.com
```

If Chrome shows `Failed to fetch dynamically imported module` for
`www.gstatic.com/flutter-canvaskit`, run with Flutter's local renderer files
instead of downloading them from Google's CDN:

```powershell
flutter run -d chrome --no-web-resources-cdn --dart-define=GOOGLE_CLIENT_ID=YOUR_CLIENT_ID.apps.googleusercontent.com
```

In Google Cloud Console, add the exact origin shown in the browser address bar
(for example, `http://localhost:5000`) to **Authorized JavaScript origins**.
Google sign-in cannot open until a real Web client ID is supplied; the ID must
also match the backend's `GOOGLE_CLIENT_ID`.

For Android/iOS, also pass the web client ID as
`--dart-define=GOOGLE_SERVER_CLIENT_ID=...` and configure the platform OAuth
client with the app's package/bundle ID and signing details. Google sign-in is
disabled when the required client ID is missing; the placeholder value is not
a valid credential.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
