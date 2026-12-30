# Suitmediates

A three-screen Flutter app for Android and iOS: a palindrome checker, a welcome
screen, and a user picker backed by the [Reqres](https://reqres.in) API.

| Screen | What it does |
| --- | --- |
| First Screen | Takes a name and a sentence. **CHECK** shows `isPalindrome` or `not palindrome` in a dialog. **NEXT** requires a name and opens the second screen. |
| Second Screen | Shows the entered name and the selected user's name. **Choose a User** opens the third screen. |
| Third Screen | Lists the Reqres users with pull to refresh, infinite scrolling, and loading, empty and error states. Tapping a user returns to the same second screen. |

## Requirements

- Flutter 3.50 or later (Dart 3.14)
- Android: SDK 36; the app runs on Android 7.0 (API 24) and later
- iOS: a Mac with Xcode; the deployment target is iOS 15.0

## Configure the API key

1. Create a free key at <https://app.reqres.in>.
2. Copy `env.example.json` to `env.json` in the project root, unless `env.json` already exists.
3. Replace `YOUR_API_KEY` with your key:

   ```json
   {
     "REQRES_API_KEY": "YOUR_API_KEY"
   }
   ```

`env.json` is ignored by Git. The key is read at build time, so rebuild the app
after changing it.

Without a key, or with the placeholder, the app leaves out the `x-api-key`
header. Reqres then answers from its shared demo quota, which has a low daily
limit. A wrong key is rejected with HTTP 403.

> The key is compiled into the app and can be extracted from an APK. That is
> acceptable for this free test API. A production app should keep its key on a
> server.

## Run

```sh
flutter pub get
flutter run --dart-define-from-file=env.json
```

- **Android device:** enable USB debugging, connect the phone, and check that
  `flutter devices` lists it.
- **Android emulator:** create one in Android Studio (Device Manager), or list
  the existing ones with `flutter emulators` and start one with
  `flutter emulators --launch <id>`.
- **iOS simulator (Mac only):** run `open -a Simulator`, then the command above.
- **Xcode (Mac only):** run
  `flutter build ios --config-only --dart-define-from-file=env.json`, open
  `ios/Runner.xcworkspace`, select a simulator or device, and press Run. A
  physical device also needs a signing team under Signing & Capabilities.

## Build

Android APK, written to `build/app/outputs/flutter-apk/app-release.apk`:

```sh
flutter build apk --release --dart-define-from-file=env.json
```

The release build is signed with the debug key, which is enough for testing but
not for Google Play. Set up your own
[signing configuration](https://docs.flutter.dev/deployment/android#sign-the-app)
before publishing.

iOS (Mac only):

```sh
flutter build ipa --dart-define-from-file=env.json
```

The iOS project has not been built or tested yet, because development took place
on Windows.

## Test

```sh
flutter analyze
flutter test
```

The tests use fakes and need neither a network connection nor an API key.

| Folder | Covers |
| --- | --- |
| `test/core` | Palindrome function |
| `test/data` | JSON parsing, request format, HTTP and network error mapping |
| `test/providers` | App state, pagination, refresh, duplicates, stale responses |
| `test/screens` | Dialogs, navigation, selected user, list states, screen sizes |

## Architecture

MVVM with Provider. Screens read state from the providers, which act as view
models. Providers call a repository, and the repository calls the API service.

```
lib/
├── main.dart               Creates the API service and starts the app
├── app.dart                Providers, theme and routes
├── core/
│   ├── config/             API key and base URL
│   ├── constants/          Interface text
│   ├── routes/             Named routes and navigation helpers
│   ├── theme/              Colors and theme
│   └── utils/              Palindrome function
├── data/
│   ├── models/             User and user page
│   ├── repositories/       UserRepository
│   └── services/           Dio client and error types
├── providers/
│   ├── app_provider.dart   Name, sentence, check result, selected user
│   └── user_provider.dart  User list, paging, loading and error states
├── screens/                The three screens
└── widgets/                Shared components
```

Behavior worth knowing:

- The palindrome check ignores case, spaces and punctuation. A sentence without
  any letter or digit counts as empty.
- The third screen returns the chosen user as the navigation result, so the
  second screen is never recreated.
- The user list is kept while the app runs. Reopening the third screen makes no
  new request; pull down to refresh.
- If the first page does not fill the screen, the next page loads by itself.
- A failed refresh keeps the current list and shows a message.

## Font

[Poppins](https://github.com/itfoundry/Poppins) is bundled under the SIL Open
Font License; see `assets/fonts/OFL.txt`.
