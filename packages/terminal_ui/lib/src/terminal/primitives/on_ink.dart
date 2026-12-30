/// The theme of what is on a bar in the text colour.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'control.dart';

/// Keeps the [page]'s theme for menus that open from such a bar.
class TermInkScope extends InheritedWidget {
  /// Keeps [page] for all in [child].
  const TermInkScope({super.key, required this.page, required super.child});

  /// The theme of the page.
  final TermThemeData page;

  @override
  bool updateShouldNotify(TermInkScope old) => page != old.page;
}

/// Builds a menu in the page's theme and not in that of the bar.
Widget termOnPage(BuildContext context, WidgetBuilder builder) {
  final page = context.dependOnInheritedWidgetOfExactType<TermInkScope>()?.page;
  return page == null
      ? builder(context)
      : TermTheme(
          data: page,
          child: Builder(builder: builder),
        );
}

// The inverse-video themes already worked out ([termInverseOf]), each with its
// bar's own colour: a frame of the springs works out none again.
final _inverses = Expando<(Color?, TermThemeData)>();

/// [theme] with the text and the background exchanged, for what is on such a
/// bar.
TermThemeData termInverseOf(TermThemeData theme, Color? ground) {
  if (_inverses[theme] case (final on, final inverse) when on == ground) {
    return inverse;
  }
  final bar = Color.alphaBlend(ground ?? theme.foreground, theme.background);
  Color reads(Color role, [Color? tint]) =>
      RawPalette.readableTone(role, on: [bar, ?tint], ratio: 4.5);
  // A status stands on the bar and on a tag's ground, which is a wash of the
  // status itself over the bar: its tone settles in a few turns.
  Color status(Color role) {
    var ink = reads(role);
    for (var turn = 0; turn < 6; turn++) {
      ink = reads(role, termTagGround(ink, theme.foreground));
    }
    return ink;
  }

  // A line stands halfway to the words; nearer the bar where a neutral tag's
  // words would not read on its ground, a wash of the line.
  var rule = Color.lerp(theme.rule, theme.background, 0.5)!;
  final neutral = termNeutralTagGround(rule, theme.foreground);
  if (RawPalette.contrastRatio(theme.background, neutral) < 4.5) {
    rule = RawPalette.readableTone(theme.rule, on: [bar], ratio: 3);
  }
  final accent = reads(theme.accent);
  final palette = theme.palette;
  final inverse = theme.copyWith(
    palette: palette.copyWith(
      black: reads(palette.black),
      red: reads(palette.red),
      green: reads(palette.green),
      yellow: reads(palette.yellow),
      blue: reads(palette.blue),
      magenta: reads(palette.magenta),
      cyan: reads(palette.cyan),
      white: reads(palette.white),
      brightBlack: reads(palette.brightBlack),
      brightRed: reads(palette.brightRed),
      brightGreen: reads(palette.brightGreen),
      brightYellow: reads(palette.brightYellow),
      brightBlue: reads(palette.brightBlue),
      brightMagenta: reads(palette.brightMagenta),
      brightCyan: reads(palette.brightCyan),
      brightWhite: reads(palette.brightWhite),
    ),
    foreground: theme.background,
    background: theme.foreground,
    surface: theme.foreground,
    dim: theme.background,
    dimOnShade: theme.background,
    dimOnFill: theme.background,
    rule: rule,
    accent: accent,
    onAccent: RawPalette.mostReadable(
      [theme.foreground, theme.background],
      on: [accent],
    ),
    success: status(theme.success),
    danger: status(theme.danger),
    warning: status(theme.warning),
    info: status(theme.info),
  );
  _inverses[theme] = (ground, inverse);
  return inverse;
}
