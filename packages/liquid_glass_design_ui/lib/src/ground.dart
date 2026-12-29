import 'package:flutter/widgets.dart';

import 'sizes.dart';
import 'style.dart' show isGlass;

/// The colour its child lies on, where the package knows it: a page's, a card's, a column's off glass. A part whose fill lets the ground
/// through on Apple's and is opaque here takes the colour Apple's has there. Not exported.
class Ground extends StatelessWidget {
  /// Says that [child] lies on [color], which may let the ground around it through; null leaves that as it is.
  const Ground({super.key, required Color? this.color, required this.child})
    : _known = true,
      _glass = false;

  /// Says that nobody knows what [child] lies on, as on a page with a picture.
  const Ground.unknown({super.key, required this.child})
    : color = null,
      _known = false,
      _glass = false;

  /// Says that [child] lies on glass, whose colour is what is behind it: a fill that lets the ground through on Apple's does so here too.
  const Ground.glass({super.key, required this.child})
    : color = null,
      _known = false,
      _glass = true;

  final bool _known, _glass;

  /// What it lies on.
  final Color? color;

  /// What lies there.
  final Widget child;

  /// What the part at [context] lies on, opaque; null where that isn't known.
  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>()?.color;

  /// Whether the part at [context] lies on glass, or on a card there that lets it through.
  static bool isGlassAt(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroundScope>()?.glass ??
      false;

  @override
  Widget build(BuildContext context) {
    final around = _known ? of(context) : null;
    return _GroundScope(
      glass: _glass || _known && (color?.a ?? 0) < 1 && isGlassAt(context),
      color: switch (color) {
        null => around,
        final color when color.a >= 1 => color,
        final color => around == null ? null : Color.alphaBlend(color, around),
      },
      child: child,
    );
  }
}

/// The colour of what holds content on a page with a Mac's sizes ([GlassSizes]), a list's card, a card and a board's: a light grey on a white
/// page, white on a page that an app gives another colour, and in the dark a step lighter than a window's grey. Null with the larger sizes,
/// where each part has its own. Not exported.
Color? macCard(BuildContext context, double dark) =>
    !GlassSizes.isDesktopOf(context)
    ? null
    : Color.lerp(
        onWhitePage(context)
            ? const Color(0xFFF7F7F7)
            : const Color(0xFFFFFFFF),
        const Color(0xFF252525),
        dark,
      );

/// Whether the page is known to be white. Not exported.
bool onWhitePage(BuildContext context) =>
    Ground.of(context) == const Color(0xFFFFFFFF);

/// Whether the page is known, light and not white, as a grouped list's grey is. Not exported.
bool onGreyPage(BuildContext context) => switch (Ground.of(context)) {
  final page? =>
    page != const Color(0xFFFFFFFF) && page.computeLuminance() > .5,
  null => false,
};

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
      ? Ground.glass(child: child)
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
  const _GroundScope({
    required this.color,
    required this.glass,
    required super.child,
  });

  final Color? color;
  final bool glass;

  @override
  bool updateShouldNotify(_GroundScope old) =>
      old.color != color || old.glass != glass;
}
