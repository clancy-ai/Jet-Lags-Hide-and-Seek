# Jet Lag's Hide and Seek

A Flutter hide-and-seek game in the style of Jet Lag: The Game.

- **Hider mode / Seeker mode** per user. Seekers form one synced team;
  each hider plays separately (another hider = another game).
- **Map first.** Google Maps main screen. The hider sees seekers'
  live locations; seekers see the map and their teammates, never the
  hider.
- **Photo questions.** Seekers ask photo questions (nearest train
  station, selfie, upward photo, …) and the hider answers with an
  in-app camera photo only. Questions are **unlimited** — each one
  pays the hider points, which is the incentive to ask fewer.
- **Curses.** The hider spends earned points rolling dice: 1 die
  (100 pts) for a mild curse, 2 dice (250 pts) for an intense one.
  The curse applies to the whole seeker team; no questions during a
  curse.

## Status

Scaffold with all 8 approved screens, running in **demo mode**:
simulated seekers drift on the map, questions/curses/points all work
locally, no backend needed.

## Run it

Platform folders (`android/`, `ios/`) are not committed yet. Generate
them once (does not touch `lib/`):

```bash
flutter create --platforms=android,ios --project-name jet_lags_hide_and_seek .
flutter pub get
flutter run
```

### Google Maps key

Add to `android/app/src/main/AndroidManifest.xml` inside
`<application>`:

```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="YOUR_KEY"/>
```

And location/camera permissions (fine/coarse location, camera,
internet). Without a key the app builds and runs; the map area is
blank.

## Build APK with GitHub Actions

Copy `docs/build-apk.yml` to `.github/workflows/build-apk.yml`
(one-time manual step — the automation that pushed this code cannot
write workflow files). Then:

- Actions tab → **Build APK** → Run workflow, or push to `main`.
- Download the `hide-and-seek-apk` artifact from the run.
- Optional: add repo secret `MAPS_API_KEY` so CI builds have a
  working map. The workflow injects the key and the permissions,
  and generates `android/` if missing.

Release builds use debug signing until a keystore is configured —
fine for sideloading to friends' phones, not for Play Store.

## Firebase setup (real sync)

The app talks to a `GameService` interface
(`lib/services/game_service.dart`). Demo mode is in-memory;
`lib/services/firebase_game_service.dart` documents the Firestore
layout to implement:

1. Create a Firebase project, add Android/iOS apps,
   `flutterfire configure`.
2. Enable Anonymous Auth, Firestore, Storage.
3. Implement `FirebaseGameService` against the layout in that file.
4. Swap `DemoGameService()` for `FirebaseGameService()` in
   `lib/main.dart`.

Privacy rule: the hider's location is **never written to the
backend**. Seekers publish theirs; the hider only reads. "Seekers
cannot see the hider" is a property of the data, not the UI.

## Layout

```
lib/
  main.dart                  app entry (demo mode)
  theme.dart                 colours from the approved mockups
  game_controller.dart       app state (role, session, location)
  models/game_models.dart    players, questions, curses, points rules
  services/
    game_service.dart        backend contract + demo implementation
    firebase_game_service.dart  real sync (to implement)
    location_service.dart    GPS
  screens/
    home_screen.dart         mode select, create/join
    lobby_screen.dart        game code, hider solo, seeker team
    game_shell.dart          Map / Questions / Curses / Team tabs
    map_screen.dart          hider + seeker map variants
    questions_screen.dart    ask (seekers) / incoming (hider)
    answer_photo_screen.dart in-app camera answer
    curse_screens.dart       dice roll (hider) / cursed card (seekers)
  widgets/common.dart
docs/build-apk.yml           GitHub Actions workflow (copy to .github/)
```
