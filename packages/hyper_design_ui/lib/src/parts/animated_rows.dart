import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/outline.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'list_tile.dart' show HyperRowPlace, hyperRowCorners;
import 'rise.dart';

/// Rows below each other that move when they are added, removed or sorted: give
/// it the new [items], and it finds what has changed.
///
/// It builds all rows, so use a `ListView` for more than some hundred.
///
/// ```dart
/// HyperAnimatedRows<String>(
///   items: tasks,
///   spacing: 8,
///   itemBuilder: (context, task) => Text(task),
/// )
/// ```
///
/// {@category Containers}
class HyperAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items].
  const HyperAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items in their order.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What identifies an item; null takes the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [HyperThemeData.animatedRowsStyle]. Uses only
  /// [RawStyle.motion].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: (context, item) {
      final row = itemBuilder(context, item);
      final block = HyperRowPlace.of(context).corners;
      if (block == HyperRoundedCorners.none || spacing > 0) return row;
      // Rows of one block: the first and the last have its corners.
      return HyperRowPlace(
        corners: hyperRowCorners(
          block,
          isFirst: items.isNotEmpty && items.first == item,
          isLast: items.isNotEmpty && items.last == item,
        ),
        child: row,
      );
    },
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        HyperTheme.of(context).animatedRowsStyle?.motion ??
        HyperMotion.fold,
    transitionBuilder: (context, details, child) =>
        HyperRise(presence: details.presence, rise: 6, child: child),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
