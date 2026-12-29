import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';
import 'row_place.dart';

/// A column of rows that follows its [items]: give it the new list, and what
/// came, went and moved is worked out from the one before. The room of a new
/// row opens and the row comes up into it, one that goes leaves the same way,
/// and rows in a new order pass to their places. Changed half way, each row
/// goes on from where it is. Under Reduce Motion every row stands in its place
/// at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus,
/// the next row takes it. Every row is built, so it is for some hundred rows;
/// a longer list is a `ListView`'s.
///
/// ```dart
/// WeAnimatedRows<String>(
///   items: tasks,
///   spacing: 8,
///   itemBuilder: (context, task) => Text(task),
/// )
/// ```
///
/// {@category Containers}
class WeAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const WeAnimatedRows({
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

  /// How the rows move, over [WeThemeData.animatedRowsStyle]: only
  /// [RawStyle.motion].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: (context, item) {
      final row = itemBuilder(context, item);
      final place = WeRowPlace.of(context);
      if (place == null || spacing > 0) return row;
      // Rows of one block: the first and the last have its corners.
      return WeRowPlace(
        corners: weRowCorners(
          place.corners?.resolve(Directionality.of(context)),
          isFirst: items.isNotEmpty && items.first == item,
          isLast: items.isNotEmpty && items.last == item,
        ),
        apart: place.apart,
        last: place.last && items.isNotEmpty && items.last == item,
        child: row,
      );
    },
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        WeTheme.of(context).animatedRowsStyle?.motion ??
        const RawMotion.timed(duration: weSlow, curve: weEase, exact: true),
    transitionBuilder: (context, details, child) =>
        WeRise(presence: details.presence, rise: 6, child: child),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
