# gig-finder

A Flutter app for discovering local gigs. Contractors publish geolocated gigs, while workers browse them on a map or in a searchable list.

## Features

- **Authentication** — sign-up with email, password, name, phone, and city; login, logout, and password reset.
- **Publish a gig** — title, free-form tags, description, optional neighborhood, price range, and a draggable map pin for the location.
- **My gigs** — list of your own gigs with edit, close/reopen, and delete.
- **Map** — OSM map with markers for active gigs in your city; tapping a marker opens a detail sheet.
- **Search** — filter active gigs by title and tags, with a city override.
- **WhatsApp contact** — one tap opens `wa.me` with a prefilled interest message.

## Tech stack

| Layer     | Technology                                               |
| --------- | -------------------------------------------------------- |
| App       | Flutter 3.x / Dart 3.x                                   |
| State     | `provider`                                               |
| Backend   | Firebase Auth + Cloud Firestore                          |
| Map       | `flutter_map` (OpenStreetMap) + `flutter_map_dragmarker` |
| Deep link | `url_launcher`                                           |

## Getting started

### Prerequisites

- Flutter SDK (Dart 3.x)
- A Firebase project with **Authentication** (Email/Password) and **Cloud Firestore** enabled
- Android device or emulator (Android SDK 23+)

### Setup

1. Clone the repository and install dependencies:

   ```sh
   git clone https://github.com/marcs-sus/gig-finder.git
   cd gig_finder
   flutter pub get
   ```

2. Configure Firebase for the project. The repository already includes
   `lib/firebase_options.dart` and `android/app/google-services.json` for the
   dev Firebase project; to use your own project, run:

   ```sh
   dart run flutterfire configure
   ```

3. Deploy the Firestore rules and indexes if needed:

   ```sh
   firebase deploy --only firestore
   ```

4. Run the app:

   ```sh
   flutter run
   ```

## Data model

```
users/{userId}
  displayName, phone (E.164), city, createdAt, updatedAt

gigs/{gigId}
  ownerId, ownerName?, title, category (comma-separated tags),
  description, neighborhood?, priceRange?, photoUrl?,
  city, location (GeoPoint?), status (active | closed), createdAt
```

Firestore security rules live in [`firestore.rules`](firestore.rules): gigs are
readable by any signed-in user, writable only by their owner, and creation-time
fields are immutable.
