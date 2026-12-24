import 'course.dart';

abstract interface class CurriculumRepository {
  /// Imports the bundled curriculum if it is newer than the stored one.
  Future<void> syncBundledContent();

  Stream<Course> watchCourse();
}
