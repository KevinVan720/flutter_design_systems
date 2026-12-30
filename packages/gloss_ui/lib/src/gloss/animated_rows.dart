import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/settle.dart';
import 'theme.dart';

/// Rows that move when [items] changes: new ones open, removed ones close,
/// moved ones slide. With Reduce Motion on, they change at once.
///
/// It builds every row, so use it for up to about a hundred; for more use a
/// `ListView`.
///
/// ```dart
/// GlossAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class GlossAnimatedRows<T> extends StatelessWidget {
  /// A column with a row for each of [items].
  const GlossAnimatedRows({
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

  /// What identifies an item from one list to the next; the item itself when
  /// null.
  final Object? Function(T item)? keyOf;

  /// The gap between rows.
  final double spacing;

  /// Its style, over [GlossThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final motion =
        style?.motion ?? theme.animatedRowsStyle?.motion ?? theme.motion.panel;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion: motion,
      moveMotion: motion,
      // The room is open before the row rises into it.
      extentCurve: const Interval(0, .6),
      transitionBuilder: (context, details, child) =>
          GlossRising(presence: details.presence, from: .97, child: child),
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
