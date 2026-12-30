import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// Rows below each other that move when they are added, removed or sorted: give
/// it the new [items], and it finds what has changed.
///
/// It builds all rows, so use a `ListView` for more than some hundred.
///
/// ```dart
/// AuroraAnimatedRows<String>(
///   items: tasks,
///   spacing: 8,
///   itemBuilder: (context, task) => Text(task),
/// )
/// ```
///
/// {@category Containers}
class AuroraAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items].
  const AuroraAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.style,
  });

  /// The items in their order.
  final List<T> items;

  /// Builds the row of an item.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// What identifies an item; null takes the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [AuroraThemeData.animatedRowsStyle]. Uses only
  /// [RawStyle.motion].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        AuroraTheme.of(context).animatedRowsStyle?.motion ??
        const RawMotion.timed(
          duration: Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          reverseCurve: FlippedCurve(Curves.easeOutCubic),
        ),
    transitionBuilder: (context, details, child) =>
        AuroraRise(presence: details.presence, rise: 6, child: child),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
