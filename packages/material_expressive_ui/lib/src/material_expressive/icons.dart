/// The icons of Material Symbols Rounded.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';

export 'internal/icons/symbols.g.dart' show ExpressiveSymbols;

/// The font with the icons.
abstract final class ExpressiveSymbolsFont {
  /// The name of the font.
  static const String family = 'MaterialSymbolsRounded';

  /// The fill of an outlined icon.
  static const double outlined = 0;

  /// The fill of a filled icon.
  static const double filled = 1;
}

/// An icon from [ExpressiveSymbols], outlined, or filled when [selected].
///
/// To fill every icon in some widgets, set `fill` in an `IconTheme` around
/// them.
///
/// ```dart
/// ExpressiveIcon(
///   ExpressiveSymbols.favorite,
///   selected: liked,
///   semanticLabel: 'Liked',
/// )
/// ```
class ExpressiveIcon extends StatefulWidget {
  /// The icon [icon].
  const ExpressiveIcon(
    this.icon, {
    this.selected = false,
    this.size,
    this.color,
    this.weight,
    this.grade,
    this.opticalSize,
    this.semanticLabel,
    super.key,
  });

  /// The icon, one of [ExpressiveSymbols].
  final IconData icon;

  /// Whether it is filled.
  final bool selected;

  /// The size; that of the `IconTheme` when null.
  final double? size;

  /// The colour; that of the `IconTheme` when null.
  final Color? color;

  /// How thick its lines are, from 100 to 700; that of the `IconTheme` when
  /// null.
  final double? weight;

  /// A finer change of the thickness, from -25 to 200; that of the `IconTheme`
  /// when null.
  final double? grade;

  /// The size it was drawn for, from 20 to 48; that of the `IconTheme` when
  /// null.
  final double? opticalSize;

  /// The name for a screen reader; null when it needs none.
  final String? semanticLabel;

  @override
  State<ExpressiveIcon> createState() => _ExpressiveIconState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<IconData>('icon', icon))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('weight', weight, defaultValue: null))
      ..add(DoubleProperty('grade', grade, defaultValue: null))
      ..add(DoubleProperty('opticalSize', opticalSize, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _ExpressiveIconState extends State<ExpressiveIcon>
    with SingleTickerProviderStateMixin {
  /// How far it is filled: from 0 to 1.
  late final AnimationController _selection = AnimationController.unbounded(
    vsync: this,
    value: widget.selected ? 1 : 0,
  );

  @override
  void didUpdateWidget(ExpressiveIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;
    _selection.springTo(
      widget.selected ? 1 : 0,
      ExpressiveMotion.of(context).effects(ExpressiveMotionSpeed.fast),
    );
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rest = IconTheme.of(context).fill ?? ExpressiveSymbolsFont.outlined;
    return AnimatedBuilder(
      animation: _selection,
      builder: (context, _) {
        final fill =
            rest + (ExpressiveSymbolsFont.filled - rest) * _selection.value;
        return Icon(
          widget.icon,
          fill: fill.clamp(
            ExpressiveSymbolsFont.outlined,
            ExpressiveSymbolsFont.filled,
          ),
          size: widget.size,
          color: widget.color,
          weight: widget.weight,
          grade: widget.grade,
          opticalSize: widget.opticalSize,
          semanticLabel: widget.semanticLabel,
        );
      },
    );
  }
}
