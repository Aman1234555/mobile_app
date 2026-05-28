# Screen-level Documentation

This document provides code-level explanations for each UI screen in the app, the libraries they use, which controllers/services they call, the primary Flutter components used, navigation flows, and sequence diagrams (Mermaid) for key interactions.

Files covered:
- `lib/screens/login_screen.dart`
- `lib/screens/home_screen.dart` (includes `DashboardScreen`)
- `lib/screens/medicine_list_screen.dart`
- `lib/screens/add_medicine_screen.dart`
- `lib/screens/nearby_pharmacy_screen.dart`
- `lib/screens/profile_screen.dart`

---

## `login_screen.dart`
- Purpose: Authenticate users (login/register) and navigate to `HomeScreen`.
- Widgets: `StatefulWidget`, `TextField`, `ElevatedButton`, `TextButton`, `Card`.
- Libraries used: Flutter material, `AuthService` (lib/services/auth_service.dart).
- Controllers / Services called:
  - `AuthService.login(email, password)` — performs Firebase Authentication sign-in.
  - `AuthService.register(email, password)` — creates a new user.
- Navigation: on successful auth, calls `Navigator.pushReplacement(... HomeScreen)`.

Sequence diagram (Login/Register flow):

```mermaid
sequenceDiagram
  participant U as User
  participant L as LoginScreen
  participant A as AuthService
  participant F as FirebaseAuth

  U->>L: enters email & password
  L->>A: login(email, password)
  A->>F: signInWithEmailAndPassword
  F-->>A: userCredential / error
  A-->>L: success / throw error
  L->>U: navigate to HomeScreen or show error
```

Component notes:
- `TextEditingController` used for `emailController` and `passwordController`.
- Input validation is minimal (trimmed text); add stronger validation for production.

---

## `home_screen.dart` and `DashboardScreen`
- Purpose: Main app shell with bottom navigation and dashboard statistics.
- Widgets: `StatefulWidget` (shell), `BottomNavigationBar`, `FloatingActionButton`, `StreamBuilder` (dashboard), `Card`.
- Libraries used: Flutter material, `FirestoreService`, `Medicine` model.
- Controllers / Services called:
  - `FirestoreService.getMedicines()` — returns a `Stream<List<Medicine>>` for live UI updates.
- Navigation: FAB opens `AddMedicineScreen`; bottom nav switches pages by index.

Sequence (Dashboard data flow):

```mermaid
sequenceDiagram
  participant H as HomeScreen
  participant S as FirestoreService
  participant DB as Firebase Realtime DB

  H->>S: getMedicines() (Stream)
  S->>DB: listen / query / snapshot
  DB-->>S: data snapshot
  S-->>H: List<Medicine> stream update
  H->>Dashboard: render stats
```

Component notes:
- `StreamBuilder` used to render live stats and lists.
- Pages are simple widgets: `DashboardScreen`, `MedicineListScreen`, `NearbyPharmacyScreen`, `ProfileScreen`.

---

## `medicine_list_screen.dart`
- Purpose: Display searchable list of medicines; allow status updates and delete.
- Widgets: `StatefulWidget`, `TextField` (search), `ListView.builder`, `ListTile`, `PopupMenuButton`.
- Libraries used: Flutter material, `FirestoreService`, `Medicine` model.
- Controllers / Services called:
  - `FirestoreService.getMedicines()` — stream of medicines.
  - `FirestoreService.deleteMedicine(id)` — removes medicine node.
  - `FirestoreService.updateMedicineStatus(id, status)` — updates status field.

Sequence (Mark taken / delete):

```mermaid
sequenceDiagram
  participant U as User
  participant M as MedicineListScreen
  participant S as FirestoreService
  participant DB as Firebase Realtime DB

  U->>M: tap popup menu -> Mark as Taken
  M->>S: updateMedicineStatus(id, "Taken")
  S->>DB: update /users/{uid}/medicines/{id}/status
  DB-->>S: write result
  S-->>M: stream update triggers UI refresh
```

Component notes:
- Uses client-side filtering (`where` on `name.toLowerCase().contains(searchText)`). For large data, move search to backend/filtering query.

---

## `add_medicine_screen.dart`
- Purpose: Form to create a medicine and schedule a reminder.
- Widgets: `StatefulWidget`, `TextField`, `DropdownButtonFormField`, `TimePicker`, `ElevatedButton`.
- Libraries used: Flutter material, `FirestoreService`, `NotificationService`, `Medicine` model.
- Controllers / Services called:
  - `FirestoreService.addMedicine(Medicine)` — writes a new node.
  - `NotificationService.showNotification(...)` — triggers a local notification immediately; can be extended to schedule at `selectedTime`.

Sequence (Add medicine & notification):

```mermaid
sequenceDiagram
  participant U as User
  participant A as AddMedicineScreen
  participant S as FirestoreService
  participant DB as Firebase Realtime DB
  participant N as NotificationService

  U->>A: fills form and presses Save
  A->>S: addMedicine(medicine)
  S->>DB: push new medicine object under /users/{uid}/medicines
  DB-->>S: write confirmation
  S-->>A: success
  A->>N: showNotification(title, body)
  N-->>U: local notification fired
```

Component notes:
- The screen currently calls `NotificationService.showNotification` immediately after saving. For scheduled reminders, implement `NotificationService.scheduleNotificationAt(DateTime)`.

---

## `nearby_pharmacy_screen.dart`
- Purpose: Detect user location and open maps for nearby pharmacies.
- Widgets: `StatefulWidget`, `ElevatedButton`, `Card`, `CircularProgressIndicator`.
- Libraries used: `geolocator`, `url_launcher`.
- Controllers / Services called:
  - `Geolocator.getCurrentPosition()` — device GPS.
  - `launchUrl(Uri)` — open maps app with `geo:` URI.

Sequence (Find nearby pharmacies):

```mermaid
sequenceDiagram
  participant U as User
  participant P as NearbyPharmacyScreen
  participant G as Geolocator
  participant M as Maps App (external)

  U->>P: tap Find Nearby Pharmacies
  P->>G: getCurrentPosition()
  G-->>P: Position(lat, lng)
  P->>M: launchUrl("geo:lat,lng?q=pharmacy")
  M-->>U: maps app displays nearby pharmacies
```

Component notes:
- Includes permission checks (`checkPermission`, `requestPermission`) and location service checks.

---

## `profile_screen.dart`
- Purpose: Show and edit user profile, settings toggles, and logout.
- Widgets: `StatefulWidget`, `AlertDialog` (edit dialog), `SwitchListTile`, `ListTile`.
- Libraries used: `firebase_auth` for current user email display, `AuthService` for logout.
- Controllers / Services called:
  - `AuthService.logout()` — signs out the user and returns to the login screen.

Sequence (Logout):

```mermaid
sequenceDiagram
  participant U as User
  participant P as ProfileScreen
  participant A as AuthService
  participant F as FirebaseAuth

  U->>P: tap Logout
  P->>A: logout()
  A->>F: signOut()
  F-->>A: success
  A-->>P: logout success
  P->>U: Navigator.pushReplacement(LoginScreen)
```

Component notes:
- Profile values are maintained in `TextEditingController`s; saving in dialog updates local state only. To persist to Firebase DB, call `FirestoreService.saveUserProfile()` or similar.

---

## Controller / API summary
- `AuthService` (lib/services/auth_service.dart): wrapper for `firebase_auth` methods: `login`, `register`, `logout`, and optionally `currentUser`.
- `FirestoreService` (lib/services/firestore_service.dart): wrapper for Realtime Database operations: `getMedicines()` (Stream), `addMedicine()`, `deleteMedicine()`, `updateMedicineStatus()`.
- `NotificationService` (lib/services/notification_service.dart): wrapper around `flutter_local_notifications` to `init()`, `showNotification()`, and `scheduleNotification()`.
- `LocationService` (optional wrapper): abstract Geolocator usage for permission handling and `getCurrentPosition()`.

Each API should return Futures or Streams and encapsulate Firebase error handling with clear exceptions for the UI to display.

---

If you want, I can now:
- auto-generate the `AuthService` and `FirestoreService` scaffolding in `lib/services/` (with method stubs),
- generate Mermaid images rendered to PNG/SVG for embedding, or
- create per-screen detailed diagrams for navigation flows (app map).

Tell me which of the above you'd like next and I'll continue.
