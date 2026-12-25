# Tapzlingo

Your Japanese learning adventure. A Flutter app for iOS, Android, Windows, macOS and Linux.

The design and phase plan are in [ARCHITECTURE.md](ARCHITECTURE.md).

## Commands

| Task | Command |
|---|---|
| Get packages | `flutter pub get` |
| Regenerate database code after changing tables | `dart run build_runner build` |
| Check the code | `dart analyze` |
| Run all tests | `bash tool/test_all.sh`, or `flutter test` |
| Test the browser's voice | `flutter test --platform chrome test/browser` |
| Rebuild the sound effects | `dart run tool/make_sound_effects.dart` |
| Refresh the rendered screens | `flutter test --tags screens --update-goldens` |
| Run on Windows | `flutter run -d windows` |
| Try it in a browser | `flutter build web --no-web-resources-cdn`, then `node tool/serve_web.mjs` |
| Test on a real device, with its own data folder | `flutter test integration_test -d windows` |
| Check speed with years of data | `flutter test --tags perf` |

Rendered screens are saved in `test/screens/images`. They are compared pixel by pixel, so
refresh them on the same operating system they were made on (Windows).

The browser build is for trying the app out. It has no daily backup, and its data stays in that
browser, unless you move it with a file (Settings, Move progress).

## Building for release

| Platform | Command | Needs |
|---|---|---|
| Windows | `flutter build windows` | Developer Mode, Visual Studio Build Tools with C++ and ATL, `nuget.exe` |
| Android | `flutter build appbundle` | Android SDK 37 and Java 17 or later |
| iPhone | `flutter build ipa` | A Mac with Xcode and an Apple developer account |
| Mac | `flutter build macos` | A Mac with Xcode |
| Linux | `flutter build linux` | GTK 3 and GStreamer development packages |

`.github/workflows/build.yml` builds all five on GitHub, once the project is in a repository
there. It has not been run yet.

The Windows build is the whole folder `build/windows/x64/runner/Release`, not only the `.exe`.
Other PCs also need the Microsoft Visual C++ Redistributable. Do not build from the top of a
mapped drive such as `T:\\`: the build fails there.

To publish on Android, create a signing key and describe it in `android/key.properties` with
`storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Never share either file. Losing the
key means you cannot update the app.

## Changing lessons

| File | Holds |
|---|---|
| `assets/content/curriculum.json` | Stages, units and lessons. Each lesson lists characters or word ids |
| `assets/content/grammar.json` | Every grammar point: explanation, sentences with a gap (`gap` counts words from 0) and changed forms |
| `assets/content/sounds.json` | Lessons on small っ and long ー: explanation, words, and misspellings with how they would be read |
| `assets/content/dialogues.json` | Every conversation, line by line. A wrong choice may carry its meaning: `みぎ=right` |
| `assets/content/kanji.json` | Every kanji: meaning, readings, JLPT level and two words |
| `assets/content/strokes.json` | Stroke order. Made by a script: after adding characters, run `node tool/make_strokes.mjs` with a [KanjiVG](https://github.com/KanjiVG/kanjivg/releases) `.xml.gz` file |
| `assets/content/vocabulary.json` | Every word, its reading, romaji, English and example sentence |

After any change, increase `version` in `curriculum.json`. The app imports the new content at its
next start and keeps learner progress. Never reuse or rename a lesson or word `id`.

Write readings in kana with spaces between words. `test/data/content_test.dart` checks that each
reading and its romaji agree with the Japanese. It cannot check English meanings or kanji readings.

## Lessons and sound

Exercises are generated from the lesson content, so new words need no extra work. Word order rules
are in `lib/features/lesson/domain/sentence_order.dart`. A new sentence with a movable word that
has no particle, such as まいあさ, needs that word added to `_freeWords`.

Characters and 159 words are recorded by people. Everything else uses the device's own Japanese
voice, and without one, listening questions for those parts are left out. To add recordings of a person, follow [assets/audio/README.md](assets/audio/README.md): no code
changes are needed.

## Changing rewards

The rules are plain Dart in `lib/features/gamification/domain`. Names in `Achievement` and
`QuestKind` are saved in learners' databases: change titles freely, but never rename a value.

## Changing practice

The review gaps are `ReviewState.gaps` in `lib/features/practice/domain/review_state.dart`.
`test/unit/review_test.dart` simulates six months of reviews, so run it after any change there.
Review ids are built from the character or the word `id`: renaming a word loses its history.

## Changing the database

1. Edit `lib/core/database/tables.dart` and raise `schemaVersion` in `app_database.dart`.
2. Add the upgrade step to `onUpgrade`, then regenerate the code with build_runner.
3. Extend `test/data/migration_test.dart`, then save the new structure and refresh the upgrade tests:
   `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/`
   `dart run drift_dev schema generate drift_schemas/ test/generated_schema/`
