import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rolled.dart';

/// A column of rows that animates when its [items] change. Give it the new
/// list, and it works out what came, went and moved. Space opens for a new row,
/// a removed one is covered, and the others move to their places. A change in
/// the middle of an animation goes on from there. With Reduce Motion every row
/// is in its place at once.
///
/// A row on its way out takes no taps and isn't read by a screen reader; when
/// it had the focus, the next row takes it. Every row is built, so use it for
/// up to some hundred rows and a `ListView` for more.
///
/// ```dart
/// StreamlineAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class StreamlineAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items], the first at the top.
  const StreamlineAnimatedRows({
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

  /// What identifies an item from one list to the next; null uses the item
  /// itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [StreamlineThemeData.animatedRowsStyle]. Uses only
  /// `motion`.
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      // The room first, then the row in it.
      extentCurve: const Interval(0, .8, curve: Curves.easeInOut),
      transitionBuilder: (context, details, child) =>
          Rolled(presence: details.presence, way: Rolling.open, child: child),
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
