// What a field changes as it turns wrong, right again, or takes the focus, eased: the line under it, the mark at its
// end and its label's ink. Nothing a field shows arrives in one frame.
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The help or error text below a field. When it appears, changes or goes, its space opens and closes slowly, so that
/// what is below moves and doesn't jump. With Reduce Motion it changes at once.
class NeumorphicHintSlot extends StatelessWidget {
  /// The text [child] with [gap] above it.
  const NeumorphicHintSlot({super.key, required this.child, this.gap = 8});

  /// The text; null for none.
  final Widget? child;

  /// The space above the text.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final motion = NeumorphicMotion.of(context);
    final line = child;
    final Widget current = line == null
        ? const SizedBox.shrink(key: ValueKey<Type>(NeumorphicHintSlot))
        : Padding(
            key: line.key ?? ValueKey<Type>(line.runtimeType),
            padding: EdgeInsets.only(top: gap),
            child: line,
          );
    return AnimatedSwitcher(
      duration: motion.move,
      switchInCurve: motion.enter,
      switchOutCurve: motion.enter,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: AlignmentDirectional.topStart,
        child: FadeTransition(opacity: animation, child: child),
      ),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: current,
    );
  }
}

/// The error mark at the end of a field, which fades in and out. With Reduce Motion it changes at once.
class NeumorphicMarkSlot extends StatelessWidget {
  /// The mark [child], visible when [shown].
  const NeumorphicMarkSlot({
    super.key,
    required this.shown,
    required this.child,
  });

  /// Whether the field has an error.
  final bool shown;

  /// The mark, with the space before it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = NeumorphicMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: shown ? 1 : 0),
      duration: motion.state,
      curve: motion.enter,
      builder: (context, v, child) => switch (v) {
        <= 0 => const SizedBox.shrink(),
        >= 1 => child!,
        _ => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: v,
            heightFactor: 1,
            child: Opacity(opacity: v, child: child),
          ),
        ),
      },
      child: child,
    );
  }
}

/// The label of a field, in the accent colour while the field has the focus.
class NeumorphicFieldLabel extends StatelessWidget {
  /// The label [child] in [style].
  const NeumorphicFieldLabel({
    super.key,
    required this.focused,
    required this.style,
    required this.child,
  });

  /// Whether the field has the focus.
  final bool focused;

  /// The style of the label, with its colour without the focus.
  final TextStyle style;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final motion = NeumorphicMotion.of(context);
    final rest =
        style.color ??
        DefaultTextStyle.of(context).style.color ??
        t.colors.text;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: focused ? 1 : 0),
      duration: motion.state,
      curve: motion.standard,
      builder: (context, v, child) => DefaultTextStyle.merge(
        style: style.copyWith(color: Color.lerp(rest, t.colors.pigmentText, v)),
        child: child!,
      ),
      child: child,
    );
  }
}
