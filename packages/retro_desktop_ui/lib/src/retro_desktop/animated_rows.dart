import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// A column of rows that animates when an item is added, removed or moved.
///
/// Give it the new list each time. It builds all rows at once: for more than a
/// few hundred, use a `ListView`.
///
/// ```dart
/// RetroDesktopAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class RetroDesktopAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const RetroDesktopAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What identifies an item from list to list, such as its id; null takes the
  /// item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [RetroDesktopThemeData.animatedRowsTheme].
  ///
  /// Uses only `sideColor` and `motion`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final motion =
        style?.motion ??
        t.animatedRowsTheme.motion ??
        retroDesktopPace(t.motion.move);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion: motion,
      moveMotion: motion,
      step: retroDesktopBlock,
      // The gap is open before the outline zooms up in it.
      extentCurve: const Interval(0, .4),
      transitionBuilder: (context, details, child) => RetroDesktopZoom(
        presence: details.presence,
        from: .4,
        color:
            RetroDesktopStyle.first(
              [style, t.animatedRowsTheme],
              (s) => s.sideColor,
              const {},
            ) ??
            t.colors.outline,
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
