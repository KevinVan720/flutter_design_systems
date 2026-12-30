import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'stepped.dart';

/// A column that animates when a row is added, removed or moved. Give it the
/// new [items]; it finds the changes itself.
///
/// It builds every row. For more than some hundred rows use a `ListView`.
///
/// ```dart
/// PixelAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class PixelAnimatedRows<T> extends StatelessWidget {
  /// A column with a row for each of [items].
  const PixelAnimatedRows({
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

  /// Its style, over [PixelThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: (context, item) => pixelPiece(itemBuilder(context, item)),
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          theme.motion.travel(6),
      // The room first, then the row in it.
      extentCurve: const Interval(0, .5, curve: PixelSteps(4)),
      transitionBuilder: (context, details, child) => Stepped(
        presence: details.presence,
        way: Stepping.unroll,
        unit: PixelGrid.of(context).unit,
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}
