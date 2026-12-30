import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// A column that animates when a row is added, removed or moved. Give it the
/// new [items]; it finds the changes itself.
///
/// It builds every row. For more than some hundred rows use a `ListView`.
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
  /// A column with a row for each of [items].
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

  /// Builds a row.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// The key of an item, the same in every list; the item itself when null.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// Its style, over [SpectrumThemeData.animatedRowsStyle].
  ///
  /// Uses only `motion`.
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
