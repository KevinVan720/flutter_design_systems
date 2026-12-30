/// Shows and hides the line under a field, such as its error text, with an
/// animation. With reduced motion the change is immediate.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Animates [child] under a field; a new [id] fades from the old line to the
/// new one.
class Fluent2MessageReveal extends StatelessWidget {
  /// [child], recognised by [id].
  const Fluent2MessageReveal({
    super.key,
    required this.id,
    required this.child,
  });

  /// Tells one line from another; usually the text itself.
  final Object? id;

  /// The line, or an empty box when there is none.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = Fluent2Theme.of(context).motion;
    final duration = motion.normal;
    // Still (Reduce Motion, a theme without motion), the line is there or not
    // at once.
    if (rawReduceMotionOf(context) || duration == Duration.zero) {
      return KeyedSubtree(key: ValueKey<Object?>(id), child: child);
    }
    return AnimatedSize(
      duration: duration,
      curve: motion.decelerateMid,
      alignment: AlignmentDirectional.topStart,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: motion.decelerateMid,
        switchOutCurve: motion.decelerateMid,
        // The words going leave the screen reader's tree at once.
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.topStart,
          children: [
            for (final going in previous) ExcludeSemantics(child: going),
            ?current,
          ],
        ),
        child: KeyedSubtree(key: ValueKey<Object?>(id), child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Object>('id', id, defaultValue: null));
  }
}
