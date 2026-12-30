import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../motion.dart';
import '../parts/change.dart';
import '../theme.dart';

/// A column that animates when a row is added, removed or moved. Give it the
/// new [items]; it finds the changes itself.
///
/// It builds every row. For more than some hundred rows use a `ListView`.
///
/// ```dart
/// ExpressiveAnimatedRows<String>(items: tasks, itemBuilder: (context, task) => Text(task), spacing: 12)
/// ```
class ExpressiveAnimatedRows<T> extends StatelessWidget {
  /// A column with a row for each of [items].
  const ExpressiveAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// The key of an item, the same in every list; the item itself when null.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [ExpressiveThemeData.animatedRowsTheme].
  ///
  /// Uses only `motion`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        context.expressiveTheme.animatedRowsTheme.motion ??
        expressiveMotionOf(context, ExpressiveMotionKey.defaultSpatial),
    // The room first, then the row in it.
    extentCurve: const Interval(0, 0.6),
    transitionBuilder: (context, details, child) =>
        expressiveFadeThrough(details.presence, child, grows: false),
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
