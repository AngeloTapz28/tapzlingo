# Tapzlingo: notes for Claude

A Flutter app that teaches Japanese to beginners, offline first, inspired by Duolingo but with its
own branding (the egg teacher, a Japanese school theme). Read `ARCHITECTURE.md` for the design and
`README.md` for commands.

## State on 24 December 2026

- All seven phases and all six stages are built: hiragana, katakana, words, grammar, kanji,
  conversations. 119 lessons, content version 9, database version 8.
- Repository: public, `AngeloTapz28/tapzlingo` on GitHub, branch `main`.
- 462 tests pass, and 5 more in a browser. The Windows app was built and tested on a real PC. The browser copy works too.

Not done or not checked:

- Windows' Japanese voice plays in Chrome and in the Windows app. The owner tried the web version and found it good.
- `flutter test --platform chrome` did not start on the second PC, not even with an empty test. The
  browser tests ran there as a page: `flutter build web -t test/browser/browser_speech_test.dart`.
- Characters and 159 words have recordings of people (`assets/audio/README.md`). Combined sounds, other words,
  sentences and stories use the device's voice.
- No fluent speaker has checked the Japanese.
- `.github/workflows/build.yml` builds for all five platforms. The Android, iPhone, Mac and Linux
  apps were never tried on a device.
- No reminder was seen popping up, and nobody has tried the writing exercise by hand.

## Rules from the brief

- Material 3 with a custom design, Drift, Riverpod, GoRouter. Imports come from
  `package:material_ui/material_ui.dart`.
- No fake features, no copied assets, no invented recordings. Every button works.
- Learner tables are never overwritten. Never rename a lesson, word, achievement or quest id.
- After each step: say what was made, what is left, and test it.

## Setting up a Windows PC

1. Flutter 3.50.4 (stable), Git and Node. Then `flutter pub get`.
2. For the Windows app only: see "Building for release" in `README.md`.
3. Browser copy: `flutter build web --no-web-resources-cdn`, then `node tool/serve_web.mjs`
   (port 8123, also in `.claude/launch.json`).

## Working here

- Building for Windows needs `nuget.exe` on the PATH, for flutter_tts. If a build failed without it,
  delete `build/windows` before trying again.
- On Windows, flutter_tts 4.2.5 crashes the app when told to stop before it ever spoke. Keep the
  check in `DeviceSpeechPlayer._silence`. It also adds 0.5 to the speech rate there, so slow speech
  needs its own rate.
- `bash tool/test_all.sh` runs every test, then the speed check alone, in about two minutes. Add
  `--update-goldens` to redraw the pictures in `test/screens/images`, then look at them.
- After changing content, raise `version` in `curriculum.json`. After changing tables, follow
  "Changing the database" in `README.md`.
- A very long project path breaks the Windows build. A short one such as `C:\dev\tapzlingo` works.
- The look: soft places behind (`learn/presentation/places`), pen-lined cards and buttons in front
  (`core/widgets/comic.dart`), word drawings (`learn/presentation/pictures`).
- The teacher (`core/widgets/teacher.dart`) has a `Mood` and may hold a `Prop`. New small drawings use
  the language of `core/design/ink_drawing.dart`.
- Japanese on screen is said when tapped: `TapToHear` beside a Listen button, `HearableTile` without one.
  In questions, leave `speech` null wherever hearing it would give the answer away.
- `ref.read(provider.future)` waits forever when nobody listens: `LessonPlayer.build` listens first.
- Progress files (`DriftProgressTransfer`) use the learner tables' column names. When renaming one, raise
  `_version` and keep reading the old files. Loading only ever adds.
- Assets over 50 KB are decoded directly, because `rootBundle.loadString` stalls in widget tests.
