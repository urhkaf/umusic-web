# U-Music (Flutter Android starter)

U-Music is a Liquid Glass Flutter music-player foundation. This first milestone focuses on **user-owned local audio playback**.

## Included in this milestone

- U-Music splash screen and light/dark/automatic theme selector.
- Home layout with the New Year 2027 banner, "Putar lagu teratas 2026", Streak, "Putar sekarang", and "Lagu jam segini" sections.
- Floating Liquid Glass navigation: Beranda, Pustaka, Kamu, Cari.
- MP3/local audio import using Android's system file picker; imported files are copied into the app's private documents directory and indexed in Hive.
- 10 original synthesized demo MP3 clips bundled in `assets/audio/` (short test clips, not commercial songs).
- Local playback queue, seek, previous/next, shuffle, repeat, compact player and full player.
- Android media notification and lock-screen transport metadata/controls through `just_audio_background` (built on `audio_service`).
- Audio session configured for music. `just_audio` handles standard audio focus/interruption events; test phone-call behaviour on a real device.
- Android Equalizer integration with Normal, Bass Booster, Pop, Rock, Dangdut, and Galau presets. Availability and band count depend on the device's Android audio implementation.

## Requirements

- Flutter SDK with Dart 3.6 or newer.
- Android Studio / Android SDK and an Android device or emulator.
- Android minSdk 24. The Gradle project uses Android Gradle Plugin 8.7.3 and Gradle 8.9.

## Run

```bash
flutter pub get
flutter run
```

To produce an APK:

```bash
flutter build apk --release
```

The Android file picker uses the system document provider, so the user chooses audio files explicitly. The app does not need broad storage access to import selected files.

## Background playback verification (real Android device required)

1. Import an MP3 or play one of the 10 bundled test clips. Confirm the U-Music media notification appears with the title and artist.
2. Press Home and leave another app in foreground for at least 5 minutes. Confirm the track continues and the media controls remain available.
3. Lock the screen for at least 5 minutes. Confirm audio continues and lock-screen play/pause/next controls work.
4. Connect wired or Bluetooth headphones and verify media-button play/pause/next behaviour.
5. Receive a phone call during playback and confirm audio pauses/ducks according to the device audio-focus policy, then resumes according to Android's focus callbacks.
6. Repeat on the target handset with battery saver enabled and with the vendor's app battery policy set to allow background playback.

**Test status:** this source bundle has not been built or run on an Android device in this environment because the Flutter/Dart SDK and Android runtime are not installed here. Therefore no 5-minute background, lockscreen, battery-saver, phone-call, or Bluetooth test is claimed as passed. Android manufacturers can apply additional battery restrictions outside the app's control.

## Notes

- `just_audio_background` is the simple one-`AudioPlayer` integration and uses `audio_service` internally. This app intentionally uses one shared player for the queue.
- For user-owned local audio, background playback is implemented independently of any YouTube feature.
- YouTube playback is not included in this milestone. `.env.example` is provided for a later YouTube Data API search integration; do not put a production API key into a public repository.
- The sample audio clips are original generated test audio, not recognizable commercial recordings.
