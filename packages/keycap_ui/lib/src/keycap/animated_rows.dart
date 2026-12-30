import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/stroke.dart';
import 'theme.dart';

/// A column of rows that shows changes of its [items]. Give it the new list: a
/// new row rises, a removed one sinks, and the others move. With Reduce Motion
/// all rows change at once.
///
/// It builds every row, so for a very long list use a `ListView`.
///
/// ```dart
/// KeycapAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class KeycapAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const KeycapAnimatedRows({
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

  /// The style; it overrides [KeycapThemeData.animatedRowsStyle]. Uses only
  /// `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final motion =
        style?.motion ?? theme.animatedRowsStyle?.motion ?? theme.motion.sheet;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion: motion,
      moveMotion: motion,
      // The room is open before the row comes up in it.
      extentCurve: const Interval(0, .6),
      transitionBuilder: (context, details, child) =>
          KeycapStroke(presence: details.presence, child: child),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}
