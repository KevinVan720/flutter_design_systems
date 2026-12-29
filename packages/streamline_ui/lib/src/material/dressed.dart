// A part in a style of its own: the theme it is drawn in, and the way back to
// the app's theme for what the app puts inside it. Internal.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// What of a part a style's `backgroundColor` is.
enum DressedGround {
  /// The catalin that marks the chosen or filled one (a switch, a slider).
  chosen,

  /// The catalin the whole part is cast in, under its words (a chip, a badge
  /// of a person, a floating button).
  cast,

  /// The enamel plate the part is (a card, a dialog, a menu).
  plate,

  /// The dial the words are typed on (a text field, a select).
  window,
}

/// [build], drawn in the theme the style [layers] make of the one in force:
///
/// * `backgroundColor` as [ground] says.
/// * `foregroundColor` for every line of words, second lines and hints a
///   shade fainter unless [oneInk]. Where none is given, the legend on catalin
///   of its own is whichever reads, and so are the words on a plate or a dial
///   of its own on which the theme's don't.
/// * `textStyle` over every line of words.
/// * `borderRadius` for the corners: a plate's own (what lies on it keeps
///   its corners), else every corner of the part.
/// * the look's own light: `StreamlineEffects` and `StreamlineFinish`.
///
/// Every part goes through here, styled or not, so a style given later never
/// rebuilds what is under it (a field keeps its focus and its words).
Widget dressed(
  BuildContext context,
  List<StreamlineStyle?> layers,
  WidgetBuilder build, {
  DressedGround ground = DressedGround.chosen,
  bool oneInk = false,
}) {
  final app = StreamlineTheme.of(context);
  final words = _wordsOf(app.colors, layers, ground);
  final outer = context.dependOnInheritedWidgetOfExactType<_Dressed>();
  final rest = RawStyleOf(layers, const {}).backgroundColor;
  final lamp = RawStyleOf(layers, const {WidgetState.selected}).backgroundColor;
  return _Dressed(
    app: outer?.app ?? app,
    lamp: ground != DressedGround.chosen && lamp == rest
        ? outer?.lamp
        : lamp ?? outer?.lamp,
    words: words,
    child: streamlinePartTheme(
      data: layers.every((layer) => layer == null)
          ? app
          : _themeOf(
              app,
              layers,
              ground,
              words,
              oneInk,
              Directionality.of(context),
            ),
      child: Builder(builder: build),
    ),
  );
}

StreamlineThemeData _themeOf(
  StreamlineThemeData app,
  List<StreamlineStyle?> layers,
  DressedGround ground,
  Color? words,
  bool oneInk,
  TextDirection direction,
) {
  final rest = RawStyleOf(layers, const {});
  final chosen = RawStyleOf(layers, const {WidgetState.selected});
  final c = app.colors;
  final base = rest.backgroundColor;
  final accent = switch (ground) {
    DressedGround.chosen || DressedGround.cast => chosen.backgroundColor,
    _ => chosen.backgroundColor == base ? null : chosen.backgroundColor,
  };
  final onCast = ground == DressedGround.cast;
  final ink = onCast ? null : words;
  final soft = oneInk ? ink : ink?.withValues(alpha: ink.a * 0.8);
  final legend = onCast ? words : null;
  final onAccent = chosen.foregroundColor == rest.foregroundColor
      ? legend
      : chosen.foregroundColor;
  final colors = c.copyWith(
    enamel: ground == DressedGround.plate ? base : null,
    dial: ground == DressedGround.window ? base : null,
    neutral: onCast ? base : null,
    onNeutral: legend ?? (onCast && base != null ? legendOn(c, base) : null),
    accent: accent,
    onAccent: onAccent ?? (accent == null ? null : legendOn(c, accent)),
    ink: ink,
    inkSoft: soft,
    engraved: ink,
  );
  final type = rest.textStyle;
  TextStyle line(TextStyle own) => own
      .copyWith(
        color: own.color == c.ink
            ? ink
            : own.color == c.inkSoft
            ? soft
            : null,
      )
      .merge(type);
  final t = app.textTheme;
  final corner = radiusOf(rest, direction);
  final onPlate = ground == DressedGround.plate;
  return app.copyWith(
    colors: colors,
    textTheme: ink == null && type == null
        ? t
        : t.copyWith(
            display: line(t.display),
            title: line(t.title),
            heading: line(t.heading),
            body: line(t.body),
            label: line(t.label),
            small: line(t.small),
            overline: line(t.overline),
            legend: line(t.legend),
          ),
    shapes: corner == null
        ? null
        : onPlate
        ? app.shapes.copyWith(card: corner, menu: corner, dialog: corner)
        : app.shapes.copyWith(field: corner, row: corner),
    effects: rest.effects(app.effects),
  );
}

// The words of a part in the style [layers]: the colour given, else, on a
// plate or a dial of its own on which the theme's ink doesn't read, one that
// does. Null for the theme's.
Color? _wordsOf(
  StreamlineColors c,
  List<StreamlineStyle?> layers,
  DressedGround ground,
) {
  final look = RawStyleOf(layers, const {});
  final base = look.backgroundColor;
  if (look.foregroundColor case final given?) return given;
  if (base == null ||
      ground == DressedGround.chosen ||
      ground == DressedGround.cast) {
    return null;
  }
  final under = Color.alphaBlend(base, c.page);
  return _contrast(c.ink, under) >= 4.5 ? null : legendOn(c, under);
}

/// The radius of a part's corners from its style layers, its top start one;
/// null when none gives one.
double? radiusOf(RawStyleOf look, TextDirection direction) {
  final given = look.borderRadius?.resolve(direction);
  if (given == null) return null;
  return direction == TextDirection.rtl ? given.topRight.x : given.topLeft.x;
}

/// The legend on catalin of one's own: the palette's ink or page where one
/// reads on it, else black or white.
Color legendOn(StreamlineColors colors, Color base) {
  double contrast(Color ink) => _contrast(ink, base);
  final [best, _] = [colors.ink, colors.page]
    ..sort((a, b) => contrast(b).compareTo(contrast(a)));
  if (contrast(best) >= 5) return best;
  const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
  return contrast(white) > contrast(black) ? white : black;
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// The theme round the part at [context], for its words that stand on the
/// page (a field's name over its dial), not on the part.
StreamlineThemeData pageThemeOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Dressed>()?.app ??
    StreamlineTheme.of(context);

/// The glass of the lamps that show what is on in the part at [context], from
/// its style; null for the look's own.
Color? lampOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Dressed>()?.lamp;

/// What the app puts in a part ([child]): it stands in the app's theme, not
/// in the part's own style.
class AppContent extends StatelessWidget {
  /// [child] in the theme round the part.
  const AppContent({super.key, required this.child}) : _lit = false;

  /// [child], a key or a lamp of the look's own in a part: in the theme round
  /// the part, with the part's own light.
  const AppContent.lit({super.key, required this.child}) : _lit = true;

  /// What [builder] builds, from a context in the theme round the part.
  AppContent.builder({super.key, required WidgetBuilder builder})
    : child = Builder(builder: builder),
      _lit = false;

  /// [child], the part's own, on a plate of the look's (a calendar on its
  /// card): in the theme of the part at [context] still.
  static Widget own(BuildContext context, Widget child) {
    final part = context.dependOnInheritedWidgetOfExactType<_Dressed>();
    if (part == null) return child;
    return _Dressed(
      app: part.app,
      lamp: part.lamp,
      words: part.words,
      child: streamlinePartTheme(
        data: StreamlineTheme.of(context),
        child: child,
      ),
    );
  }

  /// [child] at a row's end or start: words of the part when it is a [Text],
  /// else the app's widget in the theme round the part, or, for a [key] made
  /// for that place, with the part's own light.
  static Widget orWords(Widget child, {bool key = false}) => child is Text
      ? child
      : key
      ? AppContent.lit(child: child)
      : AppContent(child: child);

  /// [child] in the theme round the part, its plain words and icons in the
  /// ink of the part's [look]. [context] is one inside the part.
  static Widget inked(BuildContext context, RawStyleOf look, Widget child) =>
      partWords(context, look, AppContent(child: child));

  /// [child] in the part's own theme, with the plain words and icons in it in
  /// the ink of the part's [look].
  static Widget partWords(BuildContext context, RawStyleOf look, Widget child) {
    final words = context.dependOnInheritedWidgetOfExactType<_Dressed>()?.words;
    return IconTheme.merge(
      data: IconThemeData(color: words),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: words).merge(look.textStyle),
        child: child,
      ),
    );
  }

  /// Each of [children] in the theme round the part.
  static List<Widget> all(List<Widget> children) => [
    for (final child in children) AppContent(key: child.key, child: child),
  ];

  /// The app's widgets.
  final Widget child;

  final bool _lit;

  @override
  Widget build(BuildContext context) {
    final app = context.dependOnInheritedWidgetOfExactType<_Dressed>()?.app;
    if (app == null) return child;
    return _Dressed(
      app: null,
      lamp: null,
      words: null,
      child: streamlinePartTheme(
        data: _lit
            ? app.copyWith(effects: StreamlineTheme.of(context).effects)
            : app,
        child: child,
      ),
    );
  }
}

class _Dressed extends InheritedWidget {
  const _Dressed({
    required this.app,
    required this.lamp,
    required this.words,
    required super.child,
  });

  /// The theme round the part; null in the app's own content.
  final StreamlineThemeData? app;

  /// The glass of the part's jewels when they are lit; null for the look's.
  final Color? lamp;

  /// The words of the part where its style says so; null for the theme's.
  final Color? words;

  @override
  bool updateShouldNotify(_Dressed old) =>
      app != old.app || lamp != old.lamp || words != old.words;
}
