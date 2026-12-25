import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. The gap for a new
/// row opens in steps, an outline zooms up in it as an opening window's does,
/// and the row stands there; one that goes zooms back. Changed half way, each
/// row goes on from where it is. Under Reduce Motion every row stands in its
/// place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus, the
/// next row takes it. Every row is built, so it is for some hundred rows; a
/// longer list is a `ListView`'s.
///
/// ```dart
/// RetroDesktopAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class RetroDesktopAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const RetroDesktopAnimatedRows({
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

  /// This part's style, over [RetroDesktopThemeData.animatedRowsTheme].
  ///
  /// Reads only `edge` (the outline) and `motion`.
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
