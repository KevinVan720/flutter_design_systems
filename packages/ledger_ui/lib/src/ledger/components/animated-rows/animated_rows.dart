import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/written.dart';
import '../../style.dart';
import '../../theme.dart';

/// A column that animates rows as they are added, removed and moved in [items].
///
/// Every row is built at once: for more than a few hundred, use a `ListView`.
///
/// ```dart
/// LedgerAnimatedRows<String>(items: tasks, itemBuilder: (context, task) => Text(task), spacing: 12)
/// ```
class LedgerAnimatedRows<T> extends StatelessWidget {
  /// A column of [items].
  const LedgerAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items, from the top.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What tells one item from the others; null takes the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [LedgerComponentThemes.animatedRows].
  ///
  /// Uses only `motion`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        context.ledgerTheme.components.animatedRows?.motion ??
        context.ledgerTheme.motion.slow,
    // The room first, then the row in it.
    extentCurve: const Interval(0, 0.6),
    transitionBuilder: (context, details, child) => ledgerWritten(
      context,
      details.presence,
      child,
      isLeaving: details.isLeaving,
    ),
  );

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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}
