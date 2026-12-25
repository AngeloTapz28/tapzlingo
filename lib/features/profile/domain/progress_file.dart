import 'dart:typed_data';

/// What a progress file holds, shown before anything is loaded from it.
class ProgressSummary {
  const ProgressSummary({
    required this.name,
    required this.savedAt,
    required this.lessons,
    required this.xp,
  });

  final String name;
  final DateTime savedAt;
  final int lessons;
  final int xp;
}

/// A file that was read and checked, and is safe to load.
abstract interface class ProgressFile {
  ProgressSummary get summary;
}

/// The file is damaged, or was not made by Tapzlingo.
class UnreadableProgressException implements Exception {
  const UnreadableProgressException();
}

/// The file was made by a later version, which may save things that this one
/// would lose.
class NewerProgressException implements Exception {
  const NewerProgressException();
}

/// Moves progress between devices as a file.
abstract interface class ProgressTransfer {
  Future<Uint8List> export();

  /// Checks the whole file, so that loading it cannot fail halfway. Throws
  /// [UnreadableProgressException] or [NewerProgressException].
  ProgressFile read(Uint8List bytes);

  /// Adds the file to what is here. Never takes anything away, and loading
  /// the same file again changes nothing.
  Future<void> add(ProgressFile file);
}

/// Asks the learner where a file goes, or which one to open.
abstract interface class ProgressPicker {
  /// Returns false if the learner cancelled.
  Future<bool> save(String name, Uint8List bytes);

  /// Returns null if the learner cancelled.
  Future<Uint8List?> open();
}
