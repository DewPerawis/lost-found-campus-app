# Lost & Found @Campus

A Flutter and Firebase mobile app for reporting, finding, and returning lost items on campus.

[![Watch the presentation and demo](https://img.shields.io/badge/YouTube-Presentation%20and%20demo-FF0000?logo=youtube&logoColor=white)](https://youtu.be/9TeAmi0ed8E)

## Features

- **Accounts:** email and password sign-up, sign-in, and password reset.
- **Posts:** create, edit, and delete lost or found items, with a photo from the device gallery.
- **Browse:** live item list with search by name or place and a lost/found filter.
- **Chat:** real-time messages with an item's owner, with unread counts.
- **Profile:** edit profile details, change the password, delete all posts, or delete the account.

## Architecture

```mermaid
flowchart LR
    UI["Flutter UI<br/>StatefulWidget and StreamBuilder"]
    UI <-->|sign-in state| A[Firebase Authentication]
    UI <-->|users, items, chats| D[(Cloud Firestore)]
    UI <-->|item photos| S[(Firebase Storage)]
```

State is kept in `StatefulWidget`s. Screens subscribe to Firestore with `StreamBuilder`, so new posts and messages appear without a refresh. The project does not use a separate state management package.

| Firestore collection | Content |
|---|---|
| `users/{uid}` | Profile details |
| `items/{itemId}` | Lost and found posts |
| `chats/{chatId}` | Participants, last message, and unread counts |
| `chats/{chatId}/messages/{messageId}` | Messages |

## Tech stack

Flutter 3, Dart, Firebase Authentication, Cloud Firestore, Firebase Storage, Image Picker, Google Fonts

## Run it

This repository contains **placeholder Firebase settings only**. The app compiles with them, but you need your own Firebase project to sign in and store data.

**1. Install the packages**

```bash
flutter pub get
```

**2. Create a Firebase project** in the [Firebase console](https://console.firebase.google.com) and enable:

- Authentication, with the Email/Password provider
- Cloud Firestore
- Storage

**3. Generate your configuration**

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This replaces the placeholders in `lib/firebase_options.dart` and creates `android/app/google-services.json`, which the Android build requires. See `android/app/google-services.example.json` and `firebase.example.json` for the expected structure. The generated JSON files are ignored by Git, but `lib/firebase_options.dart` is tracked, so do not commit your own values.

**4. Add security rules** for Firestore and Storage before you store real data. The rules are not included in this repository. The chat list and "my posts" queries also need composite indexes. Firestore reports a link for creating each one the first time its query runs.

**5. Start the app**

```bash
flutter run
```

## Tests

```bash
flutter analyze --no-fatal-infos
flutter test
```

The tests cover the item model, sample data, theme, shared widgets, and that the committed Firebase options are placeholders. They do not use Firebase or the network, so sign-in, posting, and chat are not covered by automated tests.

## Project structure

```
lib/
  main.dart               App entry point and sign-in gate
  firebase_options.dart   Placeholder Firebase settings
  theme.dart              Colors and theme
  models/                 Item model and sample data
  screens/                Login, home, items, posts, chat, and profile screens
  services/               Chat operations on Firestore
  widgets/                Shared buttons, inputs, and tiles
test/                     Unit and widget tests
```

## Limitations

- This is a course prototype and has not been deployed as a campus service.
- It was developed for Android. The other platform folders come from the Flutter template and have not been tested.
- It needs an internet connection and has no push notifications.

## My role and contribution

**Perawis Buranasing (Dew)** implemented the Flutter application and Firebase integration end to end: all screens and navigation, authentication, item posts and image upload, real-time chat, and profile management.

## Academic context

ITCS259 Mobile Application Development, Faculty of ICT, Mahidol University. Teammates Phana Mahachairachun and Pathompong Prasitphol contributed UI/UX design mockups and course deliverables.
