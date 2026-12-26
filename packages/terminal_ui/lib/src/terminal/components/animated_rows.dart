import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. The
/// cursor types a new row in and takes back one that goes, a line at a time,
/// and rows in a new order step to their places by whole lines.
/// Changed half way, each row goes on from where it is. Under Reduce Motion
/// every row stands in its place at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus,
/// the next row takes it. Every row is built, so it is for some hundred rows;
/// a longer list is a `ListView`'s.
///
/// ```dart
/// TermAnimatedRows<String>(items: tasks, itemBuilder: (context, task) =>
/// Text(task))
/// ```
class TermAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const TermAnimatedRows({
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

  /// What tells an item from the others, the same from list to list; null:
  /// the item itself.
  final Object? Function(T item)? keyOf;

  /// The room between two rows, in whole lines to stay on the grid.
  final double spacing;

  /// This part's style, over the theme's
  /// [TermComponentThemes.animatedRows].
  ///
  /// Reads only `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final move = TermTheme.of(context).motion.move;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      step: context.termGrid.lineHeight,
      motion:
          style?.motion ??
          TermTheme.of(context).components.animatedRows?.motion ??
          termTypingOf(context),
      moveMotion:
          style?.motion ??
          TermTheme.of(context).components.animatedRows?.motion ??
          RawMotion.spring(
            dampingRatio: move.dampingRatio,
            stiffness: move.stiffness,
          ),
      transitionBuilder: (context, details, child) =>
          TermTyped(presence: details.presence, child: child),
    );
  }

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
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}
