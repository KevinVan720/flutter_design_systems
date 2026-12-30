// A part in a style of its own: the theme it is drawn in, and the way back to
// the app's theme for what the app puts inside it. Internal.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/bands.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Whether a style's `backgroundColor` is the ink of a part's chosen face, or
/// the plate a part lays its content on.
enum DressedGround {
  /// The ink of the chosen, filled or printed face (a checkbox, a slider).
  print,

  /// The ink the whole part is printed in, under its words (a badge, a
  /// floating button).
  face,

  /// The plate the part is moulded of (a card, a dialog, a menu).
  plate,

  /// The pane words are typed on (a text field, a select).
  window,
}

/// [build], drawn in the theme the style [layers] make of the one in force:
///
/// * `backgroundColor` as [ground] says. A plate's chosen rows take the ink
///   given for [WidgetState.selected], where it is another colour.
/// * `foregroundColor` for every line of words, second lines and hints a
///   shade fainter unless [oneInk], and for [WidgetState.selected]
///   on the ink, where it is another colour; else words on an ink of its own
///   are black or white, and so are those on a plate or a pane of its own on
///   which the theme's don't read. Such a piece is the other mode's: a dark
///   card in light mode is lit as a card in dark mode is, its marks in dark mode's inks.
/// * `textStyle` over every line of words.
/// * `sideColor` for its hairlines.
/// * `borderRadius` for the corners: a plate's own (what lies on it keeps
///   its corners), else every corner of the part.
/// * the look's own light: `PolariscopeEffects` and `PolariscopeBands`.
///
/// Every part goes through here, styled or not, so a style given later never
/// rebuilds what is under it (a field keeps its focus and its words).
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

/// The words on an ink of one's own: black or white, whichever reads better.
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

/// The corner of a part whose own is [own] with the look's shapes: in
/// proportion to a control's in the app's theme.
double cornerOf(PolariscopeThemeData theme, double own) {
  final shapes = theme.shapes;
  final control = shapes is _OneCorner ? shapes.app.control : shapes.control;
  return own * control / 14;
}

/// The radius of a round end: [half] the part's height, at most the theme's
/// [PolariscopeShapes.fullMaxRadius].
double roundEnd(PolariscopeThemeData theme, [double half = 1e4]) =>
    math.min(half, theme.shapes.fullMaxRadius ?? half);

/// A part's corner radius from its style layers: `borderRadius` (its top
/// start corner), else [fallback].
double radiusOf(RawStyleOf look, double fallback, TextDirection direction) {
  final given = look.borderRadius?.resolve(direction);
  if (given == null) return fallback;
  return direction == TextDirection.rtl ? given.topRight.x : given.topLeft.x;
}

/// The theme round the part at [context], for its words that stand on the
/// page (a field's name over its pane), not on the part.
PolariscopeThemeData pageThemeOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Dressed>()?.app ??
    PolariscopeTheme.of(context);

/// What the app puts in a part ([child]): it stands in the app's theme, not
/// in the part's own style.
class AppContent extends StatelessWidget {
  /// [child] in the theme round the part.
  const AppContent({super.key, required this.child});

  /// What [builder] builds, from a context in the theme round the part.
  AppContent.builder({super.key, required WidgetBuilder builder})
    : child = Builder(builder: builder);

  /// [child] at a row's end or start: words of the part when it is a [Text],
  /// else the app's widget in the theme round the part.
  static Widget orWords(Widget child) =>
      child is Text ? child : AppContent(child: child);

  /// Each of [children] in the theme round the part.
  static List<Widget> all(List<Widget> children) => [
    for (final child in children) AppContent(key: child.key, child: child),
  ];

  /// The app's widgets.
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

/// What a part's style gives the piece it is moulded of: its bands and, for
/// a plate, its corners.
typedef Piece = ({PolariscopeBands? bands, double? corner});

/// The [Piece] for the outermost moulding of a part, which takes it
/// ([taken]); what lies in it is cut from that piece.
abstract final class DressedPiece {
  /// The piece for a moulding at [context], or null.
  static Piece? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Dressed>()?.piece;

  /// [child] in a moulding that took it.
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

  /// The theme round the part; null in the app's own content.
  final PolariscopeThemeData? app;

  /// What the part's style gives its piece, until a moulding takes it.
  final Piece? piece;

  @override
  bool updateShouldNotify(_Dressed old) => app != old.app || piece != old.piece;
}
