// A part in a style of its own: the theme it is drawn in, and the way back to
// the app's theme for what the app puts inside it. Internal.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// What the `backgroundColor` of a style colours in a component.
enum DressedGround {
  /// What shows that something is on or chosen, as in a switch or a slider.
  chosen,

  /// The whole component, under its label, as a chip or a floating action
  /// button.
  cast,

  /// The surface, as of a card, a dialog or a menu.
  plate,

  /// The area behind the text, as in a text field or a select.
  window,
}

/// Builds [build] in the theme that the style [layers] make of the current one.
/// `backgroundColor` colours what [ground] says, and `foregroundColor` all
/// text, secondary text a little fainter unless [oneInk]. `borderRadius` sets
/// only the surface's corners for [DressedGround.plate], else all.
///
/// Every component goes through here, with a style or without. A style given
/// later then doesn't rebuild what is inside, so a field keeps its focus and
/// its text.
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

/// The corner radius from the style layers, the one at the top start; null when
/// none gives one.
double? radiusOf(RawStyleOf look, TextDirection direction) {
  final given = look.borderRadius?.resolve(direction);
  if (given == null) return null;
  return direction == TextDirection.rtl ? given.topRight.x : given.topLeft.x;
}

/// The colour for text on [base]: the palette's text or page colour where one
/// can be read on it, else black or white.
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

/// The theme outside the component at [context], for text that stands on the
/// page, as a field's label.
StreamlineThemeData pageThemeOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Dressed>()?.app ??
    StreamlineTheme.of(context);

/// The colour, from the style, of the lights that show what is on in the
/// component at [context]; null for the theme's.
Color? lampOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Dressed>()?.lamp;

/// What the app puts into a component ([child]). It uses the app's theme, not
/// the component's own style.
class AppContent extends StatelessWidget {
  /// Shows [child] in the theme outside the component.
  const AppContent({super.key, required this.child}) : _lit = false;

  /// Shows [child] in the theme outside the component, but with the component's
  /// own [StreamlineEffects]: for one of Streamline's buttons or lamps inside
  /// another component.
  const AppContent.lit({super.key, required this.child}) : _lit = true;

  /// Shows what [builder] builds, with a context in the theme outside the
  /// component.
  AppContent.builder({super.key, required WidgetBuilder builder})
    : child = Builder(builder: builder),
      _lit = false;

  /// Shows [child], which belongs to the component, on a surface inside it, as
  /// a calendar on its card: still in the theme of the component at [context].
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

  /// Shows [child] at the end or start of a row: a [Text] in the component's
  /// theme, any other widget in the theme outside it. With [key] the widget
  /// keeps the component's own [StreamlineEffects].
  static Widget orWords(Widget child, {bool key = false}) => child is Text
      ? child
      : key
      ? AppContent.lit(child: child)
      : AppContent(child: child);

  /// Shows [child] in the theme outside the component, its plain text and icons
  /// in the colour of the component's [look]. [context] is one inside the
  /// component.
  static Widget inked(BuildContext context, RawStyleOf look, Widget child) =>
      partWords(context, look, AppContent(child: child));

  /// Shows [child] in the component's own theme, its plain text and icons in
  /// the colour of the component's [look].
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

  /// Each of [children] in the theme outside the component.
  static List<Widget> all(List<Widget> children) => [
    for (final child in children) AppContent(key: child.key, child: child),
  ];

  /// The app's widget.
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

  /// The theme outside the component; null in the app's own content.
  final StreamlineThemeData? app;

  /// The colour of the component's lights when they are on; null for the
  /// theme's.
  final Color? lamp;

  /// The colour of the component's text from its style; null for the theme's.
  final Color? words;

  @override
  bool updateShouldNotify(_Dressed old) =>
      app != old.app || lamp != old.lamp || words != old.words;
}
