# Swifty Companion

A Flutter mobile app for looking up students of the [42](https://42.fr) network. Type a login, and the app fetches the student's profile from the 42 Intra API and shows their information, skills and projects.

## Features

- **Search by login.** Input is trimmed and lowercased, and an empty search is rejected before any request is made.
- **Profile view**
  - Profile picture, falling back to the login's initial if the image can't be loaded
  - Display name and level in the 42cursus (or the user's latest cursus)
  - Email, mobile (shown as "Hidden" when the user keeps it private), current location, wallet, evaluation points and campus
  - Skills with their level and progress toward the next level
  - Finished projects with their final mark, marked as validated or failed
- **OAuth2 token handling.** The app uses the client-credentials flow, reuses the token until 30 seconds before it expires, and makes concurrent callers share a single token request. If the API returns `401`, the app gets a new token and retries the request once.
- **Error handling.** Unknown login (`404`), network failures and timeouts (15 s), authentication errors, rate limiting (`429`) and malformed responses each show a clear message in the UI.
- **Light and dark themes** that follow the system setting, with a 42-teal color seed.
- **Responsive layout.** Content width is capped, so the app also looks right on tablets and on the web.

## Project structure

```
lib/
├── main.dart                         # Loads .env, builds the repository, sets up the app theme
├── models/
│   └── user.dart                     # User, CursusUser, Skill and ProjectUser, parsed from the API's JSON
├── services/
│   ├── user_repository.dart          # UserRepository interface and the typed exceptions
│   └── api_user_repository.dart      # 42 API implementation: OAuth token, HTTP calls, error mapping
└── views/
    ├── search_view.dart              # Login search screen
    └── profile_view.dart             # Profile details screen
```

The views depend only on the abstract `UserRepository`, so you can replace the API implementation with a mock, for example in tests.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) with Dart SDK `^3.14.0`
- An Android emulator, an iOS simulator, a physical device or a web browser
- A 42 API application. Create one at <https://profile.intra.42.fr/oauth/applications> to get a UID and a secret.

### Configuration

Copy the example environment file and fill in your application's credentials:

```sh
cp .env.example .env
```

```env
FT_CLIENT_ID=your-42-app-uid
FT_CLIENT_SECRET=your-42-app-secret
```

The app refuses to start if either value is missing.

> [!WARNING]
> `.env` is git-ignored and must never be committed. It is, however, bundled as a Flutter asset, so anyone who unpacks a build of the app can read the credentials in it. Only share builds with people you trust with those credentials.

### Run

```sh
flutter pub get
flutter run
```

#### Using the Android emulator (42 school machines)

Start the emulator from `goinfre`:

```sh
/goinfre/$USER/Android/emulator/emulator \
  -avd Pixel_API_36 \
  -no-snapshot \
  -gpu swiftshader \
  -no-boot-anim
```

Then run the app on it:

```sh
flutter run -d emulator-5554
```

Run `flutter devices` to see which devices are available.

## Dependencies

| Package          | Purpose                            |
| ---------------- | ---------------------------------- |
| `http`           | Requests to the 42 API             |
| `flutter_dotenv` | Loads the API credentials from `.env` |
| `material_ui`    | Material widgets and theming       |

## API reference

- Token: `POST https://api.intra.42.fr/oauth/token` (`grant_type=client_credentials`)
- User: `GET https://api.intra.42.fr/v2/users/:login`

Documentation: <https://api.intra.42.fr/apidoc>
