import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/relight.dart';
import 'theme.dart';

/// A column of rows that shows changes of its [items]. Give it the new list: a
/// new row comes in with a light, one that is gone goes out, and the others
/// move. With Reduce Motion all rows change at once.
///
/// A row that goes takes no input and isn't read by a screen reader; when it
/// had the focus, the next row gets it. All rows are built, so use it for up to
/// some hundred, and a `ListView` for more.
///
/// ```dart
/// StudioAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class StudioAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const StudioAnimatedRows({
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

  /// What identifies an item when the list changes; null uses the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [StudioComponentThemes.animatedRows].
  ///
  /// Uses only `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final motion =
        style?.motion ??
        theme.components.animatedRows?.motion ??
        theme.motion.overlay;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion: motion,
      moveMotion: motion,
      // The room is open before the row comes on.
      extentCurve: const Interval(0, .6),
      transitionBuilder: (context, details, child) =>
          StudioRelit(presence: details.presence, child: child),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}
