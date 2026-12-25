# Tapzlingo: architecture and implementation plan

*Your Japanese learning adventure.*

Status: All seven phases and all six curriculum stages are built. The Windows app is built and tested. The other native
builds still have to be made and tried.
Characters and 159 words have recordings of people. Sentences still use the device's voice.

## 1. Product idea

The logo is the egg teacher, so the whole app uses a Japanese school theme. This gives Tapzlingo
an identity of its own instead of a recoloured Duolingo.

| Concept | In Tapzlingo |
|---|---|
| Mascot | Egg teacher: greets, reacts to answers, celebrates |
| Learning path | A road through drawn places in Japan, with the egg teacher at the next lesson |
| Streak | An attendance card stamped with a hanamaru, the flower mark Japanese teachers give |
| Daily quests | "Today's homework" |
| Mistake system | Optional and off by default. Practice never uses it, and it never blocks learning |

Standard words (XP, level, streak, lesson) stay in the interface so nobody has to learn jargon.

From the reference images: the winding map, large tappable character cards, the swipeable
flashcard and the streak calendar are used as interaction ideas. No artwork, characters or
layouts are copied from them.

## 2. Architecture

Feature-first, with three layers. Dependencies point inward only.

```
presentation (widgets, Riverpod notifiers)
      |  uses
domain (entities, repository interfaces, pure rules: XP, streak, levels, review)
      ^  implements
data (Drift tables, DAOs, content loader, repository implementations)
```

- **Domain is pure Dart.** No Flutter or Drift imports, so rules such as streaks can be unit tested.
- **Riverpod** provides repositories and exposes database streams. The UI redraws when data changes.
- **GoRouter** uses a `StatefulShellRoute`, so each section keeps its scroll position and history.
- **Drift** is the only source of truth for progress.
- **Curriculum is content, not code.** It ships as versioned JSON assets and is imported into
  SQLite. Content can be corrected without touching learner progress.
- **A `Clock` is injected** wherever dates matter, so streaks can be tested across midnight.

### Ready for cloud sync later

- Learner-owned rows use UUIDs and carry `updatedAt`.
- XP is an append-only ledger. Totals are derived, so two devices can merge without conflict.
- Streak days are stored as local calendar dates, so changing time zone does not break them.
- `AuthRepository`, `LeaderboardRepository` and `SpeechPlayer` are interfaces. Local versions
  come first and online versions replace them without UI changes.

## 3. Folder structure

```
lib/
  main.dart                     entry point
  app/                          app widget, router, bootstrap and error handling
  core/
    design/                     colours, type, spacing, motion, theme
    widgets/                    buttons, cards, progress, skeleton, empty and error states
    layout/                     breakpoints, adaptive shell, sidebar, bottom bar
    database/                   Drift database, tables, migrations
    utils/                      clock, result types
  features/
    home/                       presentation / domain / data
    learn/                      curriculum, path, chart, word list
    lesson/                     exercise generation, grading, lesson player
    practice/                   flashcards, spaced repetition
    gamification/               XP, levels, streaks, quests, achievements
    leaderboard/
    profile/                    statistics and settings
    stories/                    short comics to read
    audio/                      speech, recordings and sound effects
    reminders/                  planning and scheduling daily notifications
assets/
  brand/  fonts/  content/  audio/
test/                           unit, database, widget and screenshot tests
```

## 4. Data model

| Group | Tables |
|---|---|
| Content (replaceable) | courses, units, lessons, kana, vocabulary, sound points and their words, grammar points, sentences and changes, kanji and their words, dialogues and their lines |
| Learner (never overwritten) | users, settings, lesson_progress, xp_transactions, streak_days, quest_rewards, achievement_unlocks, review_schedules |

Phase 1 creates only the tables the dashboard reads. Each later phase adds tables through a
tested Drift migration.

### How a lesson works

- `LessonBuilder` generates the exercises from a lesson's characters or words, so new content
  needs no hand-written questions. Order: meet two items and recognise them, match them all,
  then recall each one with a different exercise type.
- Each `Exercise` grades its own answer and says what was wrong. `LessonSession` holds the rules:
  missed questions return at the end, and accuracy counts first tries only.
- Typed answers accept kana and common romaji spellings. Sentences accept any order that keeps
  each particle with its word and the verb last.
- Progress is saved once, when the lesson ends. Leaving early saves nothing.
- Hearts are off by default. Running out offers to continue without them.
- Listening questions only appear if the device has a Japanese voice.

### How the small っ and long ー are taught

- These marks have no sound of their own, so they are taught inside six real words per lesson.
- Wrong choices in `sounds.json` are the same word with the beat missing, misplaced, or written
  with a big つ. Each carries its own romaji, so a wrong answer says how it would be read.
- Romaji is always shown here, even when it is hidden for words: it is what is being learned.

### How grammar lessons work

- Each lesson explains one point, then asks about it in six sentences: fill the gap, change an
  ending, put in order, translate, and listen.
- The wrong choices for a gap are chosen by hand in `grammar.json`, because particles overlap.
  は and へ are never offered as wrong where they could also be right, and a test checks this.
- Sentences join spaced repetition like characters and words do. Changed endings do not.

### How writing works

- `strokes.json` holds every stroke as points, made by `tool/make_strokes.mjs` from KanjiVG
  (CC BY-SA 3.0, credited on the license page). The file itself is shared under that license.
- `Stroke.matches` judges start, end, path and direction, not neatness. Small circles are judged
  by place and size only. A test draws every stroke of every character.
- First lessons show an outline to trace. Repeats and practice do not.
- Kanji levels follow common JLPT N5 lists. The JLPT publishes no official kanji list.

### How conversations work

- A conversation is eight lines between the learner and one other person. `Dialogue` holds them,
  and each line is a sentence like those in grammar lessons, so it uses the same exercises.
- The reply exercise always says what to express, because several replies can be right.
- `SpeechPlayer.speak` finishes when the sentence does, which lets a whole conversation play.

### How rewards work

| Rule | Value |
|---|---|
| New lesson | The XP set in the curriculum, normally 10 |
| Repeated lesson | Half, rounded up |
| Lesson without mistakes | 5 XP extra |
| Daily quest | 5 XP each, three a day, chosen by the date |
| Level | 50 XP for the first, 25 more for each one after |
| Absence notes | Start with 1, earn 1 per 7 days of a streak, keep at most 2 |

- A finished lesson saves its progress, XP, streak day, quests and achievements in one
  transaction. `LessonReward` reports what was earned.
- Quests pay out by themselves, so no reward is lost at midnight.
- A missed day covered by a note keeps the streak but does not add to it. Notes are only used
  when there are enough to save the streak. The learner can switch them off.
- Note counts, levels, quest progress and streaks are worked out from saved history. Only paid
  quests and achievement dates are stored.
- The leaderboard shows real weekly XP among invented classmates, and says so.
  `LeaderboardRepository` is the place to connect an online version.

### How practice works

Every character and word in a finished lesson gets a row in `review_schedules`.

- **Gaps** grow with each right answer on or after the due date: 1, 3, 7, 14, 30, 60, then 120
  days. A right answer before the due date does not lengthen the gap.
- **A wrong answer** halves the step, brings the item back tomorrow and puts it in mistake
  review until it is next answered correctly. Only the first try in a session counts.
- **Each session** picks missed items first, then due ones, then those seen longest ago: up to
  10 questions, or 15 flashcards.
- Practice reuses the lesson player and `LessonBuilder`. A flashcard is one more `Exercise`.
- A finished session earns 1 XP for every 2 right answers, up to 5, and stamps the day. Leaving
  early keeps the answers but earns no XP.
- Lesson answers feed the same schedule, so slips in lessons also reach mistake review.
- The **stories** (`assets/content/stories.json`) are comics of eight pictures and two questions. A
  picture is a place, some actors (the teacher or any word drawing, placed from 0 to 1 across), and
  one line. They are never locked and pay 10 XP, half when read again. Read ones are kept in
  `settings` as `story:<id>`, so never rename a story.
- The **travel book** has a stamp for each unit. Nothing is saved for it: a unit whose lessons are
  all finished has its stamp, dated by the last `first_completed_on`.
- The **speed round** asks as many characters and words as fit in 60 seconds. It pays like other
  practice but never touches the schedule: a guess against the clock says little about memory. Two
  answers that share an English word are never offered together. The best score is a setting.

### How sound works

- `SpeechPlayer` says Japanese. `RecordedSpeechPlayer` plays a recording of a person when
  `assets/audio/recordings/recordings.json` lists one, and otherwise the device's own voice.
- The screen always says which of the two is heard. Recordings need a speaker, source and
  license, which appear on the license page.
- `SpeechCoverage.canSay` decides, for each item, whether a listening question is possible.
- Sound effects are made by `tool/make_sound_effects.dart`, so they need no license.

### How reminders work

- `planReminders` lists one reminder a day for the next seven days. It skips today once the
  learner has studied. Opening the app plans afresh, so someone who has left is not nagged.
- `reminderSyncProvider` replaces the schedule when the settings, the date or today's study
  change. Permission is only asked for when reminders are switched on.
- Android, iOS, macOS and Windows are supported. Linux cannot show a notification at a set time.

### How data is kept safe

- Everything a lesson earns is saved in one transaction, in write-ahead mode.
- The file is checked for damage at every start, and copied once a day. A damaged file fails to
  copy, so it never replaces a good backup.
- Settings can save all progress to a JSON file and load it on another device. Loading merges: XP
  entries keep their ids, so none counts twice, and nothing on the device is ever taken away. The
  whole file is checked first, because one wrong date would be read again at every start.
- If the data cannot be opened, the app offers the backup or a fresh start. Both set the old file
  aside under a new name: nothing is ever deleted.
- A file saved by a newer version is refused, with a request to update.
- `test/perf` keeps five years of heavy use fast. `test/widget/links_test.dart` opens every page
  as the first one.

## 5. Design system

### Colour

| Role | Light | Dark |
|---|---|---|
| Primary (basil green) | `#1B7F45` | `#5CCB86` |
| Secondary (soft yolk) | `#FFD66B` | `#F2C755` |
| Accent (warm orange) | `#F08A3C` | `#FFA45C` |
| Background | `#FBF8F1` | `#141A16` |
| Surface | `#FFFFFF` | `#1E2620` |
| Text | `#2A2E2B` | `#EEF2EC` |

White text is used on light-mode green (about 5:1 contrast). Yellow and orange always carry
charcoal text, because white on them is too hard to read.

### Type

- **Nunito** for Latin text: rounded and friendly.
- **M PLUS Rounded 1c** for Japanese: matches Nunito.
- Both are under the SIL Open Font License and are bundled, so the app works offline.
- Teaching characters are shown at 64 px or larger. Japanese text is tagged with a Japanese
  locale so the correct glyph shapes are used.

### Shape, space and motion

- Spacing on a 4-point grid: 4, 8, 12, 16, 24, 32, 48.
- Corner radius: 12 for controls, 20 for cards, 28 for the main card.
- Motion: 120 ms press, 240 ms transitions, 600 ms rewards. All of it respects the system
  reduce-motion setting.
- Touch targets are at least 48 px, with visible keyboard focus.

### Places

Each unit on the Learn page is a place in Japan, drawn in code by `PlacePainter`, so nothing is
downloaded and nothing blurs. `Place` lists them and says which unit goes where.

- Soft shapes without lines are scenery. A pen line (`AppColors.ink`) goes around what stands on it:
  cards, buttons and answers. The parts are in `core/widgets/comic.dart` and `core/design/comic_shape.dart`.
- Every place has two seasons, and evening colours for the dark theme.
- `PlaceMotionPainter` draws what moves. `WhileVisible` stops it off the screen and when the system
  asks for less motion.
- After changing a drawing, look at `test/screens/images/places_day.png` and `places_night.png`.
- `Backdrop` is a pale version behind pages and lessons. `sceneryOf` says which section has which
  place; a lesson uses the place of its unit. A test checks that text stays readable on each.

### Word pictures

`WordPicture` shows a drawing for about half of the words, the ones that can be drawn. The drawings
are short text in `learn/presentation/pictures/drawings.dart`, in the small drawing language of `core/design/ink_drawing.dart`.

- A picture shows a meaning, so it only stands beside English, never beside a Japanese answer or
  on the front of a flashcard. `LessonBuilder` decides this with `Choice.word` and `promptWord`.
- After changing one, look at `test/screens/images/word_pictures.png`.

### Responsive layouts

| Width | Navigation | Home layout |
|---|---|---|
| Under 600 | Bottom bar | One column |
| 600 to 1023 | Collapsed sidebar | Two columns |
| 1024 and over | Expandable sidebar | Learning path in the centre, stats and quests in a side panel |

Desktop also gets Ctrl+1 to Ctrl+5 to change section, hover states and full tab order.

### Logo use

The logo is the egg teacher in a green badge with a yellow ring, above the name in katakana. It
appears on the start-up screen. App icons show the teacher on the same green, closer up at small
sizes so the egg stays readable. Elsewhere in the app the teacher is seen in the classroom.

## 6. Phases

| Phase | Delivers | Finished when |
|---|---|---|
| 1 | Project, theme, navigation, database base, dashboard | Analyzer clean; tests pass; layouts checked at phone, tablet and desktop sizes in light and dark |
| 2 | Curriculum structure, 104 hiragana, 104 katakana, vocabulary | Content validated by tests: counts, duplicates, missing readings |
| 3 | Lesson engine and 8 exercise types | Every exercise type playable and graded correctly |
| 4 | XP, levels, streaks, quests, achievements | Rules tested, including midnight and missed days |
| 5 | Flashcards, spaced repetition, mistake review | Scheduling tested over simulated weeks |
| 6 | Profile, statistics, settings, audio | Settings survive a restart; missing audio handled gracefully |
| 7 | Migration tests, performance, platform builds | Release builds on each available platform |

### Decisions that differ from, or add to, the brief

1. **Persistence starts in Phase 1**, not Phase 7. Adding a database at the end would mean
   rewriting every feature. Phase 7 becomes hardening and testing.
2. **The Phase 1 dashboard shows a real new learner:** 0 XP, no streak, no invented numbers.
   Values come from the database and start moving when lessons arrive in Phase 3.
3. **Grammar, kanji and conversations (stages 4 to 6) have no phase in the brief.** The
   proposal is to add them as content after Phase 3, once the exercise engine is proven.
4. **Audio** plays licensed native recordings when a file exists and otherwise uses the device's
   Japanese voice, labelled as synthetic. Characters and 159 words are recorded, sentences are not.

## 7. Platform requirements

| Platform | Needs |
|---|---|
| Tests and rendered screens | Flutter SDK only |
| Windows app | Visual Studio Build Tools with the C++ workload, Windows Developer Mode, `nuget.exe` on the PATH (speech package) and the C++ ATL component (notifications package) |
| Android | Android SDK 37 and an emulator or phone |
| iOS and macOS | A Mac, or a hosted Mac build service. Cannot be built on Windows |
| Linux | A Linux machine or hosted build, with the GStreamer development packages |
