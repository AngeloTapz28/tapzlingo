import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../domain/story.dart';

/// Remembers which stories have been read.
class StoryRepository {
  StoryRepository(this._db, this._clock);

  /// Saved with the settings as "story:" and the id. These rows move along
  /// with the learner's progress.
  static const prefix = 'story:';

  final AppDatabase _db;
  final Clock _clock;

  Stream<Set<String>> watchRead() =>
      (_db.select(_db.settings)..where((row) => row.key.like('$prefix%')))
          .map((row) => row.key.substring(prefix.length))
          .watch()
          .map((ids) => ids.toSet());

  Future<void> markRead(String id) {
    final now = _clock();
    return _db
        .into(_db.settings)
        .insert(
          SettingsCompanion.insert(
            key: '$prefix$id',
            value: LocalDate.from(now).iso,
            updatedAt: now,
          ),
          // The first day is the one to keep.
          mode: InsertMode.insertOrIgnore,
        );
  }
}

final storyRepositoryProvider = Provider<StoryRepository>(
  (ref) =>
      StoryRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final readStoriesProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(storyRepositoryProvider).watchRead(),
);

final storiesProvider = FutureProvider<List<Story>>((ref) async {
  // Decoded here, as larger files read as text stall in widget tests.
  final data = await rootBundle.load('assets/content/stories.json');
  final json = jsonDecode(utf8.decode(Uint8List.sublistView(data))) as Map;
  return [
    for (final story in json['stories'] as List)
      Story.fromJson(story as Map<String, dynamic>),
  ];
});
