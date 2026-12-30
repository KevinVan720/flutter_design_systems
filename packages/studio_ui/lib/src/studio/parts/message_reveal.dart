/// [StudioMessageReveal], for the help or error text under a field.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Shows and hides a line under a field, whose height moves along. With Reduce
/// Motion it does so at once.
class StudioMessageReveal extends StatelessWidget {
  /// [child] as the line that belongs to [id].
  const StudioMessageReveal({super.key, required this.id, required this.child});

  /// What the line says; another value fades the new line in.
  final Object? id;

  /// The line, or an empty box for none.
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
