import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'scan.dart';
import 'theme.dart';

/// Rows below each other that move when they are added, removed or sorted: give
/// it the new [items], and it finds what has changed.
///
/// It builds all rows, so use a `ListView` for more than some hundred.
///
/// ```dart
/// CyberdeckAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   spacing: 12,
/// )
/// ```
class CyberdeckAnimatedRows<T> extends StatelessWidget {
  /// Rows for [items].
  const CyberdeckAnimatedRows({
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

  /// Its style, over [CyberdeckThemeData.animatedRowsStyle]. Uses only
  /// `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final motion =
        style?.motion ?? theme.animatedRowsStyle?.motion ?? theme.motion.travel;
    return RawAnimatedRows<T>(
      items: items,
      itemBuilder: itemBuilder,
      keyOf: keyOf,
      spacing: spacing,
      motion: motion,
      moveMotion: motion,
      // The gap is open before the brackets start.
      extentCurve: const Interval(0, .45),
      transitionBuilder: (context, details, child) => CyberdeckBracketed(
        presence: details.presence,
        from: .45,
        color: theme.effects.frameBrackets
            ? cyberdeckRailColor(theme.colors)
            : null,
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
