import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/settle.dart';
import 'theme.dart';

/// A column of rows that shows changes of its [items]. Give it the new list: a
/// new row grows into its place, a removed one sinks, and the others move. With
/// Reduce Motion all rows change at once.
///
/// It builds every row, so for a very long list use a `ListView`.
///
/// ```dart
/// ClayAnimatedRows<String>(items: tasks, itemBuilder: (context, task) =>
/// Text(task), spacing: 12)
/// ```
class ClayAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const ClayAnimatedRows({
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

  /// What identifies an item when the list changes; null uses the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// The style; it overrides [ClayThemeData.animatedRowsStyle]. Uses only
  /// `motion`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        ClayTheme.of(context).animatedRowsStyle?.motion ??
        ClayTheme.of(context).motion.panel,
    // The room first, then the row in it.
    extentCurve: const Interval(0, 0.6, curve: Curves.easeInOut),
    transitionBuilder: (context, details, child) =>
        ClaySettle.flat(presence: details.presence, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawAnimatedRowBuilder<T>>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Object? Function(T item)?>.has('keyOf', keyOf))
      ..add(IntProperty('items', items.length))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0.0))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
