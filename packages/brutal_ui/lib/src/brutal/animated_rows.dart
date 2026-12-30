import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/bar_wipe.dart';
import 'theme.dart';

/// A column of rows for a list that changes. Give it the new [items], and it
/// finds what is new, gone or moved.
///
/// A heavy bar passes over a new row and leaves it behind, and takes one that
/// goes. The other rows take their new places at once. With Reduce Motion all
/// of it happens at once.
///
/// All rows are built, so use it for some hundred rows at the most. For a
/// longer list, use a `ListView`.
///
/// ```dart
/// BrutalAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class BrutalAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items].
  const BrutalAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items, in their order.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// The key of an item, which is the same in each list; null uses the item
  /// itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [BrutalThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`, for the bar.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          theme.motion.overlay,
      // Places are taken in one step: a row's room opens and closes whole.
      moveMotion: RawMotion.none,
      extentCurve: const Threshold(0),
      transitionBuilder: (context, details, child) =>
          BrutalBarWipe(presence: details.presence, child: child),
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
