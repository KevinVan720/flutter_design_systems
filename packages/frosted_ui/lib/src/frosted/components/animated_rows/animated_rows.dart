import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glide.dart';
import '../../theme.dart';

/// A column of rows that animates its changes: give it a new list of [items],
/// and new rows appear, removed ones disappear, and moved ones go to their new
/// place. Under Reduce Motion everything changes at once.
///
/// A row that disappears can't be pressed, and the focus goes to the next one.
/// All rows are built, so use a `ListView` for more than a few hundred.
///
/// ```dart
/// FrostedAnimatedRows<String>(items: tasks, itemBuilder: (context, task) =>
/// Text(task), spacing: 8)
/// ```
class FrostedAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items].
  const FrostedAnimatedRows({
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

  /// What an item is recognised by when the list changes; null uses the item
  /// itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [FrostedComponentThemes.animatedRows].
  ///
  /// Uses only `motion`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final motion = context.frostedTheme.motion;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          context.frostedTheme.components.animatedRows.motion ??
          RawMotion.timed(duration: motion.slow, curve: motion.curve),
      transitionBuilder: (context, details, child) => FrostedGlide(
        presence: details.presence,
        // In its own place: from the side a row reads as crooked.
        rise: FrostedSpacing.s4,
        child: child,
      ),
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
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
