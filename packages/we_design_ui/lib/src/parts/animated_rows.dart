import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';
import 'row_place.dart';

/// A column that animates when a row is added, removed or moved. Give it the
/// new [items]; it finds the changes itself.
///
/// It builds every row. For more than some hundred rows use a `ListView`.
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
  /// A column with a row for each of [items].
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

  /// Builds a row.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// The key of an item, the same in every list; the item itself when null.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [WeThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`.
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
