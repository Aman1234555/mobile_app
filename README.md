# medicine_reminder_app

A Flutter mobile app to manage medicine reminders (Android & iOS).

**This README** describes the technologies used, current Firebase attachment status, the project folder layout, the main entry point, how modules are organized, and how to run and verify the app locally.

**Firebase status:**
- **Project already includes Firebase configs for Android**: `android/app/google-services.json` is present and the app calls `Firebase.initializeApp()` in [lib/main.dart](lib/main.dart).
- **Dart dependencies installed**: `firebase_core`, `firebase_auth`, and `firebase_database` are already declared in `pubspec.yaml`.
- **iOS note**: If you plan to run on iOS you should add `GoogleService-Info.plist` to the Xcode project and follow the iOS Firebase setup steps below.

**Technologies**
- **Flutter (Dart)**: mobile UI toolkit used for the entire app.
- **Firebase**: backend services used (Core, Authentication, Realtime Database).
- **Geolocation**: `geolocator` package for location features.
- **Local notifications**: `flutter_local_notifications` for reminders.
- **URL handling**: `url_launcher` for external links.

**Project entry & main files**
- **Main entry**: [lib/main.dart](lib/main.dart) — initializes Firebase and notification service and launches the app.
- **Primary code modules**:
	- **Screens**: [lib/screens/](lib/screens/) — UI pages (login, profile, add medicine, etc.).
	- **Models**: [lib/models/](lib/models/) — data classes such as `medicine_model.dart`.
	- **Services**: [lib/services/](lib/services/) — background and integration code (notifications, Firebase repository wrappers, geolocation helpers).

**Folder structure (top-level overview)**
- **android/**: Android platform project (contains `google-services.json`).
- **ios/**: iOS platform project (add `GoogleService-Info.plist` here for iOS Firebase).
- **lib/**: application code (Dart sources). Main subfolders:
	- `lib/screens/` — UI screens and routes.
	- `lib/models/` — data models.
	- `lib/services/` — business logic, Firebase interaction, notifications.
	- `lib/main.dart` — application entry point.
- **test/**: unit/widget tests.
- **build/**, **.gradle/**, etc.: build artifacts (ignored by source control normally).

**How modules are divided**
- **UI layer (Screens)**: Widgets and pages that present data and accept user input. Examples: `LoginScreen`, `ProfileScreen`, `AddMedicineScreen`.
- **Domain models (Models)**: Plain data classes representing medicine entries and other entities.
- **Service layer (Services)**: Integrates with Firebase (auth & database), handles notifications, location, and platform-specific APIs. Services should expose simple methods that the UI calls (e.g., `AuthService.signIn()`, `DatabaseService.saveMedicine()`, `NotificationService.scheduleReminder()`).

**Key files to inspect**
- [lib/main.dart](lib/main.dart)
- [lib/models/medicine_model.dart](lib/models/medicine_model.dart)
- [lib/screens/profile_screen.dart](lib/screens/profile_screen.dart)
- [lib/services/notification_service.dart](lib/services/notification_service.dart)

**How Firebase is wired (current state)**
- `pubspec.yaml` lists `firebase_core`, `firebase_auth`, and `firebase_database` as dependencies.
- `lib/main.dart` already calls `Firebase.initializeApp()` (so runtime initialization is present).
- Android platform side contains `android/app/google-services.json`.

If you need full FlutterFire configuration (for example to link a Firebase project id and generate platform files), follow the steps below.

**Attach / configure Firebase (recommended steps)**
1. Install FlutterFire CLI (if not installed):

```bash
dart pub global activate flutterfire_cli
```

2. From the project root run the interactive configure command (this generates platform Firebase configs and updates Firebase options):

```bash
flutterfire configure --project=<YOUR_FIREBASE_PROJECT_ID>
```

3. For Android ensure `android/app/google-services.json` exists (it is present already). For iOS download `GoogleService-Info.plist` and add it to the Xcode project (`ios/Runner/Runner` target).

4. Confirm `lib/main.dart` initializes Firebase (it already does):

```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp();
```

5. Run the app and watch logs to confirm Firebase services are reachable (see verification below).

**Run & verify locally**
- Get dependencies:

```bash
flutter pub get
```

- Run on a device/emulator (Android example):

```bash
flutter run -d emulator-5554
```

- Verify Firebase connectivity:
	- Watch the app logs — initialization should complete without errors and you may see plugin-specific logs.
	- Use the Firebase Console → Realtime Database / Authentication to see if reads/writes or sign-ins happen while exercising the app.

**iOS extra steps**
- Add `GoogleService-Info.plist` to `ios/Runner/` and enable necessary capabilities (Push Notifications, Background Modes if using notifications).
- Run `pod install` in `ios/` (Flutter tooling does this automatically when building, but you can run if needed):

```bash
cd ios && pod install
```

**Next recommended improvements**
- Add a small `AuthService` and `DatabaseService` wrapper in `lib/services/` (if not already present) to centralize Firebase calls.
- Add integration tests that exercise Firebase flows (or use Firebase emulator suite for local testing).

If you want, I can:
- commit a small `AuthService` and `DatabaseService` scaffolding,
- add iOS `GoogleService-Info.plist` setup steps tailored to your Firebase project,
- or run a quick search to document which screens call which services.

---
Last checked: May 26, 2026

## Complete Feature & Language-level Documentation
This section documents app features, how they are implemented (language / libraries), data models, and how modules interact.

**High-level features**
- **User Authentication**: Sign-up, sign-in and sign-out flows using Firebase Authentication. Implemented in Dart using the `firebase_auth` package. UI located in `lib/screens/login_screen.dart` and `lib/screens/register_screen.dart` (if present).
- **User Profile**: Editable profile information stored in Firebase Realtime Database under the authenticated user's node. UI in `lib/screens/profile_screen.dart`.
- **Medicine CRUD**: Create, read, update, delete medicines with fields such as name, dosage, frequency, start/end dates, and reminder schedule. Data model: `lib/models/medicine_model.dart` and persisted in `firebase_database`.
- **Reminders & Local Notifications**: Scheduled reminders delivered through `flutter_local_notifications`. Scheduling logic in `lib/services/notification_service.dart`.
- **Geolocation (optional features)**: Uses `geolocator` to fetch device location for features like nearest pharmacy or location-tagging medicine entries.
- **URL Handling**: Use `url_launcher` to open external links (help pages, pill information links).

**Language-level implementation details (Dart / Flutter)**
- **Dart version**: Specified in `pubspec.yaml` as `sdk: ^3.11.5`.
- **State management**: The project currently uses Flutter's built-in `StatefulWidget`/`setState` pattern in screens. Consider migrating to Provider, Riverpod, or Bloc for larger-scale state needs.
- **Asynchronous flows**: Firebase and I/O operations use `async`/`await` with proper `try/catch` error handling — see `lib/services/` for service wrappers.

**Data model: `MedicineModel` (example fields)**
- `id` (String): database key
- `name` (String): medicine name
- `dose` (String): e.g., "2 pills"
- `frequency` (String / int): how often or Cron-like schedule
- `startDate` / `endDate` (ISO8601 String or int timestamp)
- `reminderTimes` (List<String> or List<int>): times of day to trigger reminders
- `notes` (String): optional

Implementation note: Check [lib/models/medicine_model.dart](lib/models/medicine_model.dart) for actual field names and JSON serialization helpers.

**Service layer responsibilities**
- **`AuthService` (recommended)**: signIn, signUp, signOut, currentUser stream, profile updates.
- **`DatabaseService` (recommended)**: CRUD for medicines, user profile reads/writes, database path helpers (e.g., `/users/{uid}/medicines`).
- **`NotificationService`**: initialize local notifications, request permissions, schedule/cancel notifications, handle notification taps to open specific screens.
- **`LocationService`**: get current position, permission handling, and optional reverse-geocoding integration.

Each service should be a small Dart class in `lib/services/` exposing a consistent API the UI can call. Example: `await DatabaseService.saveMedicine(medicine)`.

**Module interaction (typical flow)**
1. User schedules a medicine via `AddMedicineScreen`.
2. UI calls `DatabaseService.saveMedicine(medicine)` which writes to Firebase Realtime Database.
3. After successful save, `NotificationService.scheduleReminder(medicine)` schedules local notifications.
4. On notification tap, the app navigates to `MedicineDetailScreen` using deep link or route handling.

**Firebase Realtime Database structure (recommended)**
```
/users/{uid}/profile: { name, email, ... }
/users/{uid}/medicines/{medicineId}: { id, name, dose, reminderTimes, ... }
```

**Testing & local emulation**
- For offline/local testing consider using the Firebase Emulator Suite and point the packages to local endpoints during development.

**Run & verification commands**
- Fetch dependencies:

```bash
flutter pub get
```

- Run on Android device/emulator:

```bash
flutter run -d <device-id>
```

- Run on iOS simulator (macOS only):

```bash
flutter run -d <ios-simulator-id>
```

**iOS Firebase setup (detailed)**
1. In Firebase Console add an iOS app and register the bundle ID (match `ios/Runner.xcodeproj` bundle id).
2. Download `GoogleService-Info.plist` and copy it into `ios/Runner/` in Xcode (add to Runner target).
3. In `ios/Podfile` ensure platform is at least `platform :ios, '11.0'` (or higher) and run:

```bash
cd ios
pod install
```

4. Give the app required capabilities (Push Notifications, Background Modes if scheduling background tasks).

**Security & production notes**
- Secure your Firebase rules for Realtime Database and Storage so users can access only their data (use `auth != null` and path-based security rules).
- Use Firebase App Check if exposing endpoints to minimize abuse.

---
If you want, I can now scaffold `AuthService` and `DatabaseService` in `lib/services/` and update screens to use them. Which would you prefer next?
#   m o b i l e _ a p p  
 