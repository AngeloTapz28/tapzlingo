import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../domain/course.dart';
import '../domain/word_search.dart';
import 'widgets/learn_scaffolding.dart';
import 'widgets/word_card.dart';

/// Every word in the course, grouped by topic and searchable.
class WordListPage extends StatefulWidget {
  const WordListPage({super.key});

  @override
  State<WordListPage> createState() => _WordListPageState();
}

class _WordListPageState extends State<WordListPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(_search.clear);

  @override
  Widget build(BuildContext context) => CourseLoader(
    builder: (context, course) {
      final query = _search.text.trim();
      final groups = [
        for (final unit in course.unitsIn(Stage.words))
          (
            unit.title,
            searchWords([
              for (final lesson in unit.lessons) ...lesson.words,
            ], query),
          ),
      ].where((group) => group.$2.isNotEmpty).toList();
      final count = groups.fold(0, (sum, group) => sum + group.$2.length);

      // Built lazily, since the list only grows with each phase.
      final rows = <Widget Function(BuildContext)>[
        for (final (title, words) in groups) ...[
          (context) => Padding(
            padding: const EdgeInsets.only(top: Space.lg, bottom: Space.md),
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.titleLarge),
            ),
          ),
          for (final word in words)
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: WordCard(word: word),
            ),
        ],
      ];

      final gutter = ScreenSize.of(context) == ScreenSize.compact
          ? Space.lg
          : Space.xxl;
      return SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Padding, not a narrower list, so the mouse wheel and scroll bar
            // work across the whole window.
            final side = math.max(gutter, (constraints.maxWidth - 720) / 2);
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, Space.lg, side, Space.xxl),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(child: _header(context, query, count)),
                      SliverList.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, index) => rows[index](context),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );

  Widget _header(BuildContext context, String query, int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const BackToLessons(),
      const SizedBox(height: Space.sm),
      Text('Word list', style: context.text.headlineMedium),
      const SizedBox(height: Space.lg),
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: 'Search in English, romaji or Japanese',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: _clear,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
      ),
      const SizedBox(height: Space.md),
      Semantics(
        liveRegion: true,
        child: Text(
          switch (count) {
            0 => 'No words match "$query". Try a shorter search.',
            1 => '1 word',
            _ => '$count words',
          },
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ),
    ],
  );
}
