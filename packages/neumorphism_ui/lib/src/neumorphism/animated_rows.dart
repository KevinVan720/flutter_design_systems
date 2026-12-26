import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/coming.dart';
import 'theme.dart';

/// A column of rows that follows its [items]: give it the new list and what
/// came, went and moved is worked out from the one before. Room opens for a new
/// row and the row rises into it; one that goes sinks before its room closes,
/// and rows in a new order move to their places. Changed half way, each row
/// goes on from where it is. Under Reduce Motion every row stands in its place
/// at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus, the
/// next row takes it. Every row is built, so it is for some hundred rows; a
/// longer list is a `ListView`'s.
///
/// ```dart
/// NeumorphicAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class NeumorphicAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const NeumorphicAnimatedRows({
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

  /// This part's style, over [NeumorphicThemeData.animatedRowsStyle].
  ///
  /// Reads only `motion`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion:
          style?.motion ??
          theme.animatedRowsStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.travel,
            curve: theme.motion.standard,
          ),
      // The room first, then the row in it.
      extentCurve: const Interval(0, .6, curve: Curves.easeInOut),
      transitionBuilder: (context, details, child) => NeumorphicComing(
        presence: details.presence,
        from: .35,
        scale: .97,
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
