/// What stands on an inverse bar, and what opens from it.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'control.dart';

/// Internal, not exported: keeps the [page]'s theme for what opens over the
/// page from a control on an inverse bar, whose own theme is turned over.
class TermInkScope extends InheritedWidget {
  /// Keeps [page] for [child].
  const TermInkScope({super.key, required this.page, required super.child});

  /// The theme round the bar.
  final TermThemeData page;

  @override
  bool updateShouldNotify(TermInkScope old) => page != old.page;
}

/// Internal, not exported: [builder] in the page's theme, for a menu or a
/// pane that opens over the page. Opened from a control on an inverse bar
/// ([TermInkScope]), it would come up in the control's.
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

/// Internal, not exported: [theme] in inverse video on a bar of [ground], or of
/// the words' ink: the words' ink and the ground swapped, and each colour that
/// says something (the accent of a tick, of a held or a pointed bracket and of
/// the cursor; a status; the palette's sixteen, a person's block among them) at
/// the tone of its hue that reads as words there.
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
