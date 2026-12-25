import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/change.dart';
import 'theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. Room
/// opens and the new row fades in, as an accordion's panel does; one that
/// goes fades and its room closes, and the others move over.
/// Changed half way, each row goes on from where it is. Under Reduce Motion
/// every row stands in its place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus,
/// the next row takes it. Every row is built, so it is for some hundred rows;
/// a longer list is a `ListView`'s.
///
/// ```dart
/// CarbonAnimatedRows<String>(items: tasks, itemBuilder: (context, task) => Text(task), spacing: 12)
/// ```
///
/// {@category Lists and data}
class CarbonAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const CarbonAnimatedRows({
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

  /// This part's style, over [CarbonThemeData.animatedRowsStyle].
  ///
  /// Reads only `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        context.carbonTheme.animatedRowsStyle?.motion ??
        context.carbonTheme.motion.panel,
    // The room first, then the row in it.
    extentCurve: const Interval(0, 0.6),
    transitionBuilder: (context, details, child) =>
        carbonFadeThrough(details.presence, child),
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
