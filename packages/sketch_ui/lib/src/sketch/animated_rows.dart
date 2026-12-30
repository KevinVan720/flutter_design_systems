import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/drawn.dart';
import 'theme.dart';

/// A column of rows that shows changes of its [items]. Give it the new list: a new row is drawn in, a removed one is
/// rubbed out, and the others move. With Reduce Motion all rows change at once.
///
/// It builds every row, so for a very long list use a `ListView`.
///
/// ```dart
/// SketchAnimatedRows<String>(items: tasks, itemBuilder: (context, task) => Text(task), spacing: 12)
/// ```
///
/// {@category Motion}
class SketchAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const SketchAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Builds an item's row.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What identifies an item when the list changes; null uses the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// The style; it overrides [SketchThemeData.animatedRowsStyle]. Uses only `motion`.
  final SketchStyle? style;

  static final Animatable<double> _drawing = CurveTween(
    curve: const Interval(0.35, 1),
  );

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          theme.motion.panel,
      // The room first, then the row in it.
      extentCurve: const Interval(0, 0.6, curve: Curves.easeInOut),
      transitionBuilder: (context, details, child) => SketchDrawn(
        presence: details.presence.drive(_clamped).drive(_drawing),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        ObjectFlagProperty<RawAnimatedRowBuilder<T>>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Object? Function(T item)?>.has('keyOf', keyOf))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0.0))
      ..add(
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// A spring may pass 1 for a moment; a curve takes 0 to 1 alone.
final Animatable<double> _clamped = Animatable<double>.fromCallback(
  (t) => t.clamp(0.0, 1.0),
);
