import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Runs an endless animation, but only while [builder]'s widget can be seen:
/// a long page of moving pictures would otherwise drain the battery.
///
/// Stands still at 0 when the system asks for reduced motion.
class WhileVisible extends StatefulWidget {
  const WhileVisible({required this.loop, required this.builder, super.key});

  final Duration loop;
  final Widget Function(BuildContext context, Animation<double> time) builder;

  @override
  State<WhileVisible> createState() => _WhileVisibleState();
}

class _WhileVisibleState extends State<WhileVisible>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: widget.loop,
  );
  ScrollPosition? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_update);
    _scroll = Scrollable.maybeOf(context)?.position?..addListener(_update);
    // Also asks again when the window changes size.
    MediaQuery.sizeOf(context);
    SchedulerBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void didUpdateWidget(WhileVisible old) {
    super.didUpdateWidget(old);
    SchedulerBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _scroll?.removeListener(_update);
    _time.dispose();
    super.dispose();
  }

  bool get _isVisible {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
  }

  void _update() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.value = 0;
    } else if (!_isVisible) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _time);
}
