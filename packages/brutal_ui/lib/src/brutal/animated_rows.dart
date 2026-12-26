import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/bar_wipe.dart';
import 'theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. Every row takes its
/// new place in one step. A heavy bar lays a new row down across the page, and
/// takes one that goes back up before its room closes. Changed half way, each
/// row goes on from where it is. Under Reduce Motion every row stands in its
/// place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus, the
/// next row takes it. Every row is built, so it is for some hundred rows; a
/// longer list is a `ListView`'s.
///
/// ```dart
/// BrutalAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class BrutalAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const BrutalAnimatedRows({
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

  /// This part's style, over [BrutalThemeData.animatedRowsStyle].
  ///
  /// Reads only `motion`, the bar's.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          theme.motion.overlay,
      // Places are taken in one step: a row's room opens and closes whole.
      moveMotion: RawMotion.none,
      extentCurve: const Threshold(0),
      transitionBuilder: (context, details, child) =>
          BrutalBarWipe(presence: details.presence, child: child),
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
