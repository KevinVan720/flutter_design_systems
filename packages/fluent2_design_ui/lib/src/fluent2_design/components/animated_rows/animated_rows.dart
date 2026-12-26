import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/timed.dart';
import '../../theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. A new row's room
/// opens and the row fades in, one that goes fades and its room closes, as an
/// accordion's panel does, and the others move over.
/// Changed half way, each row goes on from where it is. Under Reduce Motion
/// every row stands in its place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus,
/// the next row takes it. Every row is built, so it is for some hundred rows;
/// a longer list is a `ListView`'s.
///
/// ```dart
/// Fluent2AnimatedRows<String>(items: tasks, itemBuilder: (context, task) => Text(task), spacing: 12)
/// ```
class Fluent2AnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const Fluent2AnimatedRows({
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

  /// This part's style, over [Fluent2ComponentThemes.animatedRows].
  ///
  /// Reads only `motion`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        context.fluent2Theme.components.animatedRows.motion ??
        fluent2Timed(
          context.fluent2Theme.motion.gentle,
          context.fluent2Theme.motion.easyEase,
        ),
    // The room first, then the row in it.
    extentCurve: const Interval(0, 0.6),
    transitionBuilder: (context, details, child) =>
        fluent2FadeThrough(details.presence, child),
  );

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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
