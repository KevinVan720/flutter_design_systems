import 'package:flutter/widgets.dart';

import 'style.dart' show isGlass;

/// The colour its child lies on, where the package knows it: a page's, a card's, a column's off glass. A part whose fill lets the ground
/// through on Apple's and is opaque here takes the colour Apple's has there. Not exported.
class Ground extends StatelessWidget {
  /// Says that [child] lies on [color], which may let the ground around it through; null leaves that as it is.
  const Ground({super.key, required Color? this.color, required this.child})
    : _known = true;

  /// Says that nobody knows what [child] lies on, as on glass.
  const Ground.unknown({super.key, required this.child})
    : color = null,
      _known = false;

  final bool _known;

  /// What it lies on.
  final Color? color;

  /// What lies there.
  final Widget child;

  /// What the part at [context] lies on, opaque; null where that isn't known.
  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>()?.color;

  @override
  Widget build(BuildContext context) {
    final around = _known ? of(context) : null;
    return _GroundScope(
      color: switch (color) {
        null => around,
        final color when color.a >= 1 => color,
        final color => around == null ? null : Color.alphaBlend(color, around),
      },
      child: child,
    );
  }
}

/// [Ground] of a sidebar or an inspector: off glass its grey under its cool tint (see GlassLaws.opaque), on glass unknown. Not exported.
class ColumnGround extends StatelessWidget {
  /// Says that [child] lies on a column of [brightness], the platform's when null.
  const ColumnGround({super.key, this.brightness, required this.child});

  /// Light or dark.
  final Brightness? brightness;

  /// What lies on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => isGlass(context)
      ? Ground.unknown(child: child)
      : Ground(
          color:
              (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
                  Brightness.dark
              ? const Color(0xFF272B2F)
              : const Color(0xFFE4E9ED),
          child: child,
        );
}

class _GroundScope extends InheritedWidget {
  const _GroundScope({required this.color, required super.child});

  final Color? color;

  @override
  bool updateShouldNotify(_GroundScope old) => old.color != color;
}
