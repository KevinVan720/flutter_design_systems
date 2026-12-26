import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'stepped.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. Room opens for a new
/// row and the row unrolls in it by whole pixels; one that goes rolls up again,
/// and rows in a new order move to their places. Changed half way, each row
/// goes on from where it is. Under Reduce Motion every row stands in its place
/// at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus, the
/// next row takes it. Every row is built, so it is for some hundred rows; a
/// longer list is a `ListView`'s.
///
/// ```dart
/// PixelAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class PixelAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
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

  /// Builds an item's row.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What tells an item from the others, the same from list to list; null: the
  /// item itself.
  final Object? Function(T item)? keyOf;

  /// The room between two rows.
  final double spacing;

  /// This part's style, over [PixelThemeData.animatedRowsStyle].
  ///
  /// Reads only `motion`.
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
