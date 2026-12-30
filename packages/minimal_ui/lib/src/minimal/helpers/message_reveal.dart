/// The text under a field, which appears and goes without a jump.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Shows [child] under a field and makes room for it. With a new [id] the old
/// text fades to the new one.
class MinimalMessageReveal extends StatelessWidget {
  /// Shows [child], known by [id].
  const MinimalMessageReveal({
    super.key,
    required this.id,
    required this.child,
  });

  /// What the text says; a new value fades to the new [child].
  final Object? id;

  /// The text, or an empty box.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = MinimalMotion.of(context).base;
    // Still (Reduce Motion, or a theme without motion), the line is there or
    // not at once: an AnimatedSize of no duration changes as it is laid out.
    if (duration == Duration.zero) {
      return KeyedSubtree(key: ValueKey<Object?>(id), child: child);
    }
    return AnimatedSize(
      duration: duration,
      curve: MinimalMotion.of(context).curve,
      alignment: AlignmentDirectional.topStart,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: MinimalMotion.of(context).curve,
        switchOutCurve: MinimalMotion.of(context).curve,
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
