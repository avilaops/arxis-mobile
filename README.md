# Arxis Mobile

Mobile companion app for [Arxis](https://arxisbim.com.br), the browser-based BIM
platform by Ávila Ops. It lets project teams open their IFC models on a phone or
tablet and talk to the team in real time.

> Status: early stage. The core flow (sign in, list models, view in 3D, room chat)
> is in place; token refresh and store releases are still pending.

## Features

- **Sign in** with an Arxis account. Access and refresh tokens are kept in the
  device's secure storage (Keychain on iOS, Keystore on Android).
- **Model list** with the IFC models available to the signed-in tenant.
- **3D viewer**: the backend converts the selected IFC model to a compressed GLB
  (Draco, simplified geometry), which the app caches locally and renders with
  `model_viewer_plus`.
- **Real-time room**: connects over Socket.IO with the user's token and can join
  a project room to exchange chat messages with people using the web app.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter, Dart 3 |
| State | `provider` |
| HTTP | `dio`, with a bearer-token interceptor |
| Real time | `socket_io_client` |
| 3D | `model_viewer_plus` (GLB) |
| Secure storage | `flutter_secure_storage` |

## Project structure

```text
lib/
  main.dart                  App entry, providers and auth gate
  api/api_service.dart       REST client: auth, IFC models, GLB export
  providers/
    auth_provider.dart       Login, logout and session check
    socket_provider.dart     Socket.IO connection, room join and chat
  screens/
    login_screen.dart
    home_screen.dart         Model list
    viewer_screen.dart       3D viewer and room chat
```

## Getting started

Requirements: Flutter SDK with Dart 3, plus Xcode (iOS) or Android Studio
(Android).

```bash
flutter pub get
flutter run
```

The API and WebSocket endpoints are set in `lib/api/api_service.dart` and
`lib/providers/socket_provider.dart`.

## Roadmap

- Refresh-token handling on `401` responses
- Point the endpoints at the current Arxis API (`api.arxisbim.com.br`)
- Android and iOS store releases

## License

Proprietary. © Ávila Ops.
