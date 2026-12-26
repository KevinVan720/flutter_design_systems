import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/stroke.dart';
import 'theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. The room for a new
/// row opens and the row comes up in it like a key let go; one that goes is
/// pressed away before its room closes. Changed half way, each row goes on from
/// where it is. Under Reduce Motion every row stands in its place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus, the
/// next row takes it. Every row is built, so it is for some hundred rows; a
/// longer list is a `ListView`'s.
///
/// ```dart
/// KeycapAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class KeycapAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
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

  /// What tells an item from the others, the same from list to list; null: the
  /// item itself.
  final Object? Function(T item)? keyOf;

  /// The room between two rows.
  final double spacing;

  /// This part's style, over [KeycapThemeData.animatedRowsStyle].
  ///
  /// Reads only `motion`.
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
