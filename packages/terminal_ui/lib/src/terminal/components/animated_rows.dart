import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// A column whose rows are animated when [items] changes.
///
/// Give it the new list: it finds out itself which rows are new, gone or moved.
/// It builds every row, so use a `ListView` for more than a few hundred.
///
/// ```dart
/// TermAnimatedRows<String>(items: tasks, itemBuilder: (context, task) =>
/// Text(task))
/// ```
class TermAnimatedRows<T> extends StatelessWidget {
  /// A row for each of [items].
  const TermAnimatedRows({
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

  /// What tells one item from the others; null takes the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows, in lines of the grid.
  final double spacing;

  /// Its style, over [TermComponentThemes.animatedRows].
  ///
  /// Uses only `motion`.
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
