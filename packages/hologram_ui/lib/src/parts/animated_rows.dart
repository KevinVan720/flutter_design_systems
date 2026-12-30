import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'projected.dart';

/// A column whose rows move when [items] changes: new rows come in, removed
/// ones go out, and the others move to their new place.
///
/// Give it the new list; it finds out itself what changed. With Reduce Motion
/// there is no movement.
///
/// A row that goes out can't be tapped or read any more. All rows are built, so
/// use a `ListView` for more than some hundred.
///
/// ```dart
/// HologramAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class HologramAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items], the first at the top.
  const HologramAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Builds the row for an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What identifies an item from one list to the next; null uses the item
  /// itself.
  final Object? Function(T item)? keyOf;

  /// The distance between two rows.
  final double spacing;

  /// Its style, over [HologramThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          theme.motion.travel,
      // The room first, then the row in it.
      extentCurve: const Interval(0, .6, curve: Curves.easeInOut),
      transitionBuilder: (context, details, child) => Projected(
        presence: details.presence,
        comes: true,
        pitch: 0,
        foot: theme.colors.light,
        from: .3,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}
