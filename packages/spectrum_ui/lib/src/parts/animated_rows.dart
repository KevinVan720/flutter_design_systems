import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// A column of rows that follows its [items]: give it the new list, and what
/// came, went and moved is worked out from the one before. The room of a new
/// row opens and the row comes up into it, one that goes leaves the same way,
/// and rows in a new order pass to their places. Changed half way, each row
/// goes on from where it is. Under Reduce Motion every row stands in its place
/// at once.
///
/// A row on its way out takes no taps and isn't read; if it held the focus,
/// the next row takes it. Every row is built, so it is for some hundred rows;
/// a longer list is a `ListView`'s.
///
/// ```dart
/// SpectrumAnimatedRows<String>(
///   items: tasks,
///   spacing: 8,
///   itemBuilder: (context, task) => Text(task),
/// )
/// ```
///
/// {@category Containers}
class SpectrumAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], first at the top.
  const SpectrumAnimatedRows({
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

  /// The room between two rows.
  final double spacing;

  /// How the rows move, over [SpectrumThemeData.animatedRowsStyle]: only
  /// [RawStyle.motion].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: itemBuilder,
    keyOf: keyOf,
    spacing: spacing,
    motion:
        style?.motion ??
        SpectrumTheme.of(context).animatedRowsStyle?.motion ??
        const RawMotion.timed(
          duration: Duration(milliseconds: 250),
          curve: spectrumEaseOut,
          reverseCurve: FlippedCurve(spectrumEaseOut),
        ),
    transitionBuilder: (context, details, child) =>
        SpectrumRise(presence: details.presence, rise: 6, child: child),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
