import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/status_views.dart';
import '../../data/drift_curriculum_repository.dart';
import '../../domain/course.dart';

/// Shows [builder] once the course is loaded, with shared loading and error
/// states for every page under Learn.
class CourseLoader extends ConsumerWidget {
  const CourseLoader({required this.builder, super.key});

  final Widget Function(BuildContext context, Course course) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(courseProvider)) {
        AsyncValue(:final value?) => builder(context, value),
        AsyncError() => MessageView(
          title: 'Lessons could not be loaded',
          message: 'Your progress is safe. Try loading them again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(courseProvider),
        ),
        _ => const PageSkeleton(),
      };
}

class BackToLessons extends StatelessWidget {
  const BackToLessons({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => context.go('/learn'),
      icon: const Icon(Icons.arrow_back_rounded),
      label: const Text('All lessons'),
    ),
  );
}
