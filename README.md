# VOTELY — Online Voting System

VOTELY is a beginner-friendly Flutter Android project for a campus election. It includes welcome, registration, login, dashboard, candidate list, voting, results, and Candidate Match screens. Purple and white styling, reusable widgets, and a sample election make it usable before a Firebase project is connected.

> **Educational project:** This starter is suitable for a college demonstration. A production election needs independent security review, operational safeguards, audit procedures, and stronger privacy analysis.

## Features

- Flutter and Dart app with a responsive Material 3 interface.
- Sample mode works without Firebase credentials. Authentication and ballot state are held in memory for demonstration only.
- Optional Firebase Authentication and Cloud Firestore integration.
- Candidate Match asks about three issues, ranks candidates by closeness, and never casts a ballot.
- Firebase callable function records a ballot transactionally, using the authenticated user's UID as the unique ballot document ID.
- Firestore rules prevent clients from writing election data or reading individual ballots.

## Requirements

- Flutter SDK and Android Studio or Android SDK command-line tools.
- For Firebase mode: a Firebase project with Authentication (Email/Password), Firestore, and Cloud Functions enabled; Node.js 20; Firebase CLI.

## Run in sample mode

```sh
flutter pub get
flutter run
```

Connect an Android phone with USB debugging enabled, accept the device's debugging prompt, and select it from `flutter devices`. Alternatively, start an Android emulator from Android Studio. Then run `flutter run -d DEVICE_ID`, replacing `DEVICE_ID` with the identifier shown by `flutter devices`.

Sample login accepts any email-shaped address and a password of at least six characters. Sample accounts and voting state reset when the app process restarts. This mode is for demonstration and is not secure election storage.

## Configure Firebase

1. Create a Firebase project and register an Android app using the package name in `android/app/build.gradle.kts` (or set your desired application ID there before registering it).
2. Enable **Authentication → Email/Password** and create a **Cloud Firestore** database.
3. Deploy the included rules and callable function after setting up Firebase CLI:

   ```sh
   firebase login
   firebase use <your-project-id>
   cd functions
   npm install
   npm run build
   cd ..
   firebase deploy --only firestore:rules,functions
   ```

4. Create `elections/student-council-2026` and its `candidates` subcollection in Firestore. Set election fields `title`, `organization`, `description`, `status: "open"`, and `closesAt` (a Firestore Timestamp). Add candidate documents with fields `name`, `role`, `tagline`, numeric `color`, `positions` (a map with `campus`, `wellbeing`, `sustainability`, each from 1–5), and `votes` (number starting at 0). The sample candidates appear if the collection is empty.
5. Run the Flutter app with the Firebase values from **Project settings → Your apps**. These are public client configuration values, not service-account credentials:

   ```sh
   flutter run --dart-define=FIREBASE_PROJECT_ID=YOUR_PROJECT_ID --dart-define=FIREBASE_APP_ID=YOUR_ANDROID_APP_ID --dart-define=FIREBASE_API_KEY=YOUR_API_KEY --dart-define=FIREBASE_SENDER_ID=YOUR_SENDER_ID
   ```

Never put a service-account JSON file or private key in the Flutter app or source control. Firebase configuration is intentionally not included in this repository. For release apps, also configure platform-specific Firebase options and follow Firebase's API key restrictions guidance.

## Data and ballot flow

- Elections and candidate platforms live at `elections/{electionId}` and `elections/{electionId}/candidates/{candidateId}`.
- `castVote` requires a signed-in user and runs a Firestore transaction. It checks the election is open, verifies the candidate, rejects an existing `votes/{uid}` ballot, then creates the ballot and increments the candidate tally atomically. `getBallotStatus` lets the user check whether their ballot exists without revealing its contents.
- Clients cannot create, update, or read ballot documents. Candidate tally fields are writable only by the trusted Admin SDK function. Configure Firestore rules before allowing real users.
- Candidate Match preferences stay in local widget state and are not submitted as a vote.

## Project layout

```text
lib/
  main.dart
  src/
    app.dart
    models.dart
    data/
      demo_data.dart
      votely_repository.dart
functions/src/index.ts
firestore.rules
```

## Checks

```sh
flutter pub get
flutter analyze
flutter test
```
