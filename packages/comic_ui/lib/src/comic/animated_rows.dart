import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. A new row is stamped
/// into the gap that opens for it; one that goes is cut away, and the gap
/// closes after it. Changed half way, each row goes on from where it is. Under
/// Reduce Motion every row stands in its place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus, the
/// next row takes it. Every row is built, so it is for some hundred rows; a
/// longer list is a `ListView`'s.
///
/// ```dart
/// ComicAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class ComicAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const ComicAnimatedRows({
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

  /// This part's style, over [ComicComponentThemes.animatedRowsStyle].
  ///
  /// Reads only `motion`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          t.components.animatedRowsStyle.motion ??
          RawMotion.timed(duration: t.motion.raise, curve: Curves.linear),
      moveMotion:
          style?.motion ??
          t.components.animatedRowsStyle.motion ??
          RawMotion.timed(duration: t.motion.move, curve: t.motion.standard),
      // The gap is open before the row has landed in it.
      extentCurve: Interval(0, .6, curve: t.motion.standard),
      transitionBuilder: (context, details, child) => ComicLanding(
        presence: details.presence,
        cutAway: details.isLeaving,
        curve: t.motion.enter,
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
