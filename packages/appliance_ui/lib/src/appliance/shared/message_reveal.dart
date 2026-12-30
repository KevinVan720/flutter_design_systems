/// Moves the error or help text of a field as it comes and goes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Shows [child], and fades from the old text to the new when [id] changes.
/// With Reduce Motion it changes at once.
class ApplianceMessageReveal extends StatelessWidget {
  /// [child], known by [id].
  const ApplianceMessageReveal({
    super.key,
    required this.id,
    required this.child,
  });

  /// What the text is known by; a new one starts the change.
  final Object? id;

  /// The text, or an empty box when there is none.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Still (Reduce Motion), the line is there or not at once.
    if (rawReduceMotionOf(context)) {
      return KeyedSubtree(key: ValueKey<Object?>(id), child: child);
    }
    final duration = const Duration(milliseconds: 180);
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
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
