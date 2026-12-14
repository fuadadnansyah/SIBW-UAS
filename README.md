# CleanUp

CleanUp is a mobile-first Flutter prototype for booking home, room, office, deep, bathroom, and kitchen cleaning services. The current app includes a working customer and administrator flow using in-memory demo data.

## Run locally

```shell
flutter pub get
flutter run
```

The app opens on a demo sign-in page:

- Customer: select **Lanjut sebagai pelanggan demo** (or register/sign in with any valid email and a password of at least six characters).
- Admin: select **Masuk sebagai Admin demo**.
- Demo admin credentials: `admin@cleanup.id` / `admin123`.

The app demonstrates service search and categories, service details, booking forms, pending order summaries, customer order tracking and notifications, admin confirmation/rejection with a required reason, and status progression. Demo data is held in memory and resets when the process restarts. Service photos are loaded from Unsplash and require an internet connection.

## Firebase status

Firebase Authentication and Cloud Firestore are **not connected yet**. This workspace has no Firebase project configuration (`firebase_options.dart`, Android/iOS Firebase files, or project credentials), so the current authentication and store are demo-only and do not persist data. Do not use the demo login flow as production authentication.

`firestore.rules` contains a starter ruleset for the requested `users`, `services`, `bookings`, and `notifications` collections. It expects Admin identities to be granted a trusted Firebase Authentication custom claim (`admin: true`); a client-side registration must never set that claim or assign an Admin role. Review and test rules in the Firebase Emulator before deploying them.

To connect a Firebase project, configure FlutterFire for the target platforms, add `firebase_core`, `firebase_auth`, and `cloud_firestore`, initialize Firebase with the generated platform options, implement Auth/Firestore repositories in place of `CleanupStore`, and deploy the reviewed rules. Booking status updates must be performed by an authenticated Admin and delivered to customers from Firestore listeners.
