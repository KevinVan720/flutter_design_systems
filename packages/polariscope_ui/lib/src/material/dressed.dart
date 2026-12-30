// A part in a style of its own: the theme it is drawn in, and the way back to
// the app's theme for what the app puts inside it. Internal.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/bands.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// What the `backgroundColor` of a style colours.
enum DressedGround {
  /// The selected or filled area, such as that of a checkbox or a slider.
  print,

  /// The whole component, below its text, such as a badge.
  face,

  /// The plastic that the content is on, such as a card or a menu.
  plate,

  /// The box for the text of a field.
  window,
}

/// [build] in the theme that the styles [layers] make of the current one.
///
/// [ground] says what `backgroundColor` colours. Text on a colour of its own is
/// black or white, unless `foregroundColor` is set. Second lines and hints are
/// a little fainter, unless [oneInk] is true.
///
/// Use it with and without a style, so that a style that comes later doesn't
/// rebuild what is below.
Widget dressed(
  BuildContext context,
  List<PolariscopeStyle?> layers,
  WidgetBuilder build, {
  DressedGround ground = DressedGround.print,
  bool oneInk = false,
}) {
  final app = PolariscopeTheme.of(context);
  final outer = context.dependOnInheritedWidgetOfExactType<_Dressed>();
  final plain = layers.every((layer) => layer == null);
  final look = RawStyleOf(layers, const {});
  final direction = Directionality.of(context);
  final corner = look.borderRadius == null
      ? null
      : radiusOf(look, 0, direction);
  final onPlate = ground == DressedGround.plate;
  return _Dressed(
    app: outer?.app ?? app,
    piece: (
      bands: look.bands ?? outer?.piece?.bands,
      corner: onPlate ? corner ?? outer?.piece?.corner : null,
    ),
    child: polariscopePartTheme(
      data: plain
          ? app
          : _themeOf(app, layers, ground, oneInk, onPlate ? null : corner),
      child: Builder(builder: build),
    ),
  );
}

PolariscopeThemeData _themeOf(
  PolariscopeThemeData app,
  List<PolariscopeStyle?> layers,
  DressedGround ground,
  bool oneInk,
  double? corner,
) {
  final rest = RawStyleOf(layers, const {});
  final chosen = RawStyleOf(layers, const {WidgetState.selected});
  final c = app.colors;
  final plate = ground == DressedGround.plate ? rest.backgroundColor : null;
  final window = ground == DressedGround.window ? rest.backgroundColor : null;
  final rule = rest.sideColor;
  final inked = ground == DressedGround.print || ground == DressedGround.face;
  final print = inked
      ? chosen.backgroundColor
      : chosen.backgroundColor == rest.backgroundColor
      ? null
      : chosen.backgroundColor;
  final given = rest.foregroundColor;
  final own = plate ?? window;
  final under = own == null ? null : Color.alphaBlend(own, c.stage);
  final turned = under != null && _contrast(c.ink, under) < 4.5;
  final words = given ?? (turned ? wordsOn(under) : null);
  final base = !turned
      ? c
      : (c.isLight
                ? const PolariscopeColors.dark()
                : const PolariscopeColors.light())
            .copyWith(
              stage: under,
              selection: c.selection,
              scrim: c.scrim,
              key: _contrast(c.key, under) >= 3 ? c.key : null,
              onKey: _contrast(c.key, under) >= 3 ? c.onKey : null,
            );
  final soft = oneInk ? words : words?.withValues(alpha: words.a * 0.8);
  final onPrint = ground == DressedGround.face
      ? words
      : chosen.foregroundColor == given
      ? null
      : chosen.foregroundColor;
  final colors =
      plate == null &&
          window == null &&
          rule == null &&
          print == null &&
          words == null &&
          onPrint == null
      ? c
      : base.copyWith(
          plate: plate,
          raised: plate,
          stage: window,
          rule: rule,
          key: print,
          onKey: onPrint ?? (print == null ? null : wordsOn(print)),
          ink: words,
          inkSoft: soft,
        );
  final type = rest.textStyle;
  TextStyle line(TextStyle own) => own
      .copyWith(
        color: own.color == c.ink
            ? words
            : own.color == c.inkSoft
            ? soft
            : null,
      )
      .merge(type);
  final t = app.textTheme;
  final effects = rest.effects ?? app.effects;
  final bands = rest.bands;
  return app.copyWith(
    colors: colors,
    textTheme: words == null && type == null
        ? t
        : PolariscopeTextTheme(
            display: line(t.display),
            title: line(t.title),
            heading: line(t.heading),
            body: line(t.body),
            label: line(t.label),
            small: line(t.small),
            caption: line(t.caption),
          ),
    shapes: corner == null ? null : _OneCorner(corner, app.shapes),
    effects: bands == null ? effects : effects.copyWith(bands: bands),
  );
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// Black or white for text on [ink], whichever is easier to read.
Color wordsOn(Color ink) => ink.computeLuminance() > 0.18
    ? const Color(0xFF0B0D10)
    : const Color(0xFFFBFBF9);

// A part's own corner from its style. What has a corner of its own in it, a
// calendar's keys, keeps the [app]'s.
class _OneCorner extends PolariscopeShapes {
  _OneCorner(double corner, this.app)
    : super(
        control: corner,
        small: corner,
        field: corner,
        plate: corner,
        dialog: corner,
        fullMaxRadius: app.fullMaxRadius,
      );

  final PolariscopeShapes app;
}

/// A corner radius that is [own] with Polariscope's own corners, in proportion
/// to those of [theme].
double cornerOf(PolariscopeThemeData theme, double own) {
  final shapes = theme.shapes;
  final control = shapes is _OneCorner ? shapes.app.control : shapes.control;
  return own * control / 14;
}

/// The radius of a round end: [half], or [PolariscopeShapes.fullMaxRadius] when
/// that is smaller.
double roundEnd(PolariscopeThemeData theme, [double half = 1e4]) =>
    math.min(half, theme.shapes.fullMaxRadius ?? half);

/// The corner radius that [look] sets, taken from its top corner at the start;
/// else [fallback].
double radiusOf(RawStyleOf look, double fallback, TextDirection direction) {
  final given = look.borderRadius?.resolve(direction);
  if (given == null) return fallback;
  return direction == TextDirection.rtl ? given.topRight.x : given.topLeft.x;
}

/// The theme outside the component at [context], for text that is beside it,
/// such as the label of a field.
PolariscopeThemeData pageThemeOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Dressed>()?.app ??
    PolariscopeTheme.of(context);

/// What the app puts into a component ([child]). It uses the app's theme, not
/// the component's own style.
class AppContent extends StatelessWidget {
  /// Shows [child] in the theme outside the component.
  const AppContent({super.key, required this.child});

  /// Shows what [builder] builds, with a context in the theme outside the
  /// component.
  AppContent.builder({super.key, required WidgetBuilder builder})
    : child = Builder(builder: builder);

  /// [child] as it is when it is a [Text]; else in the theme outside the
  /// component.
  static Widget orWords(Widget child) =>
      child is Text ? child : AppContent(child: child);

  /// Each of [children] in the theme outside the component.
  static List<Widget> all(List<Widget> children) => [
    for (final child in children) AppContent(key: child.key, child: child),
  ];

  /// The app's widget.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final app = context.dependOnInheritedWidgetOfExactType<_Dressed>()?.app;
    if (app == null) return child;
    return _Dressed(
      app: null,
      piece: null,
      child: polariscopePartTheme(data: app, child: child),
    );
  }
}

/// What a component's style gives to its piece of plastic: its bands and its
/// corners.
typedef Piece = ({PolariscopeBands? bands, double? corner});

/// The [Piece] of a component, for the outermost [Moulding] in it.
abstract final class DressedPiece {
  /// The piece at [context]; null when there is none, or when a moulding has
  /// already taken it.
  static Piece? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Dressed>()?.piece;

  /// [child] in a moulding that has taken the piece.
  static Widget taken(BuildContext context, Widget child) => _Dressed(
    app: context.getInheritedWidgetOfExactType<_Dressed>()?.app,
    piece: null,
    child: child,
  );
}

class _Dressed extends InheritedWidget {
  const _Dressed({
    required this.app,
    required this.piece,
    required super.child,
  });

  /// The theme outside the component; null in the app's own content.
  final PolariscopeThemeData? app;

  /// What the style gives to the piece, until a moulding takes it.
  final Piece? piece;

  @override
  bool updateShouldNotify(_Dressed old) => app != old.app || piece != old.piece;
}
