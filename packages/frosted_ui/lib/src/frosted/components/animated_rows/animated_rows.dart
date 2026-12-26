import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glide.dart';
import '../../theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. A new row
/// clears in its place as its room opens, rising the last few pixels, one
/// that goes sinks away the same, and rows in a new order pass to their places.
/// Changed half way, each row goes on from where it is. Under Reduce Motion
/// every row stands in its place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus,
/// the next row takes it. Every row is built, so it is for some hundred rows;
/// a longer list is a `ListView`'s.
///
/// ```dart
/// FrostedAnimatedRows<String>(items: tasks, itemBuilder: (context, task) =>
/// Text(task), spacing: 8)
/// ```
class FrostedAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const FrostedAnimatedRows({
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

  /// What tells an item from the others, the same from list to list; null:
  /// the item itself.
  final Object? Function(T item)? keyOf;

  /// The room between two rows.
  final double spacing;

  /// This part's style, over the theme's `components.animatedRows`.
  ///
  /// Reads only `motion`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final motion = context.frostedTheme.motion;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          context.frostedTheme.components.animatedRows.motion ??
          RawMotion.timed(duration: motion.slow, curve: motion.curve),
      transitionBuilder: (context, details, child) => FrostedGlide(
        presence: details.presence,
        // In its own place: from the side a row reads as crooked.
        rise: FrostedSpacing.s4,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawAnimatedRowBuilder<T>>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Object? Function(T item)?>.has('keyOf', keyOf))
      ..add(IntProperty('items', items.length))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0.0))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
