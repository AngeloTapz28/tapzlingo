import 'package:material_ui/material_ui.dart';

import '../../../../core/design/tokens.dart';
import '../../domain/exercise.dart';
import 'prompt.dart';

class TypeView extends StatefulWidget {
  const TypeView({
    required this.exercise,
    required this.isGraded,
    required this.onChanged,
    required this.onSubmit,
    super.key,
  });

  final TypeExercise exercise;
  final bool isGraded;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  State<TypeView> createState() => _TypeViewState();
}

class _TypeViewState extends State<TypeView> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Autofocus is ignored while the lesson itself holds the focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Prompt(text: widget.exercise.prompt, hint: widget.exercise.hint),
      const SizedBox(height: Space.sm),
      TextField(
        controller: _text,
        focusNode: _focus,
        enabled: !widget.isGraded,
        // Suggestions would give the answer away.
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.done,
        onChanged: widget.onChanged,
        onSubmitted: (_) => widget.onSubmit(),
        decoration: InputDecoration(
          labelText: widget.exercise.acceptsKana ? 'Romaji or kana' : 'Romaji',
        ),
      ),
    ],
  );
}
