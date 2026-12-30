import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/change.dart';
import 'theme.dart';

/// Rows that move when their list changes: give it the new [items], and it
/// shows what is new, gone or in another place.
///
/// It builds every row, so it is for some hundred at most. For more use a
/// `ListView`.
///
/// ```dart
/// CarbonAnimatedRows<String>(items: tasks, itemBuilder: (context, task) => Text(task), spacing: 12)
/// ```
///
/// {@category Lists and data}
class CarbonAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const CarbonAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What tells the items apart, such as an id; null uses the item itself.
  final Object? Function(T item)? keyOf;

  /// The gap between two rows.
  final double spacing;

  /// Its style, over [CarbonThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`.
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
