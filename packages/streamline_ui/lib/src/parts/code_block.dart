import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/effects.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'card.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one. It
/// is an enamel plate in a metal rim, its name behind three speed lines and a
/// copy button beside it. A line that a change adds is tinted behind a `+`, one
/// it takes away behind a `−`.
///
/// It is set in Courier Prime, a typeface with letters all as wide, that
/// Streamline brings along: the web has none. [style] and the theme's slot set
/// another. Long lines scroll sideways together, by the arrow keys as well, or
/// [wrap]. A screen reader hears which lines a change adds and takes away. The
/// copy leaves out the numbers, the signs and the lines taken away. Colouring
/// the language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// StreamlineCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class StreamlineCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  StreamlineCodeBlock(
    String code, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.copyLabel,
    this.copiedLabel,
    this.style,
  }) : lines = RawCodeLine.of(code);

  /// [lines] one by one: a change, or lines in their colours.
  const StreamlineCodeBlock.lines(
    this.lines, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.copyLabel,
    this.copiedLabel,
    this.style,
  });

  /// The lines, in order.
  final List<RawCodeLine> lines;

  /// What the code is: its language, a file's name.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether a long line goes on under itself instead of scrolling.
  final bool wrap;

  /// Which way the lines run; null: from left to right, as code does. A changed
  /// text that is no code takes its own.
  final TextDirection? textDirection;

  /// Whether it offers a copy.
  final bool copyable;

  /// Told after the code was copied.
  final VoidCallback? onCopy;

  /// The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`,
  /// in the reader's language.
  final String? copyLabel;

  /// The copy button's word for a moment after a copy; null:
  /// `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// This part's style, over [StreamlineThemeData.codeBlockStyle]: the plate's,
  /// `textStyle` and `foreground` the code's.
  ///
  /// Reads only `foreground`, `textStyle` and [StreamlineFinishStyle.asStyle].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).codeBlockStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.teal : c.error;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        // By its registered name: with `package:` an app's own family would be
        // looked for in this package too.
        fontFamily: 'packages/$streamlineFontPackage/$streamlineCodeFontFamily',
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.inkSoft),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      rowColor: (change) => toneOf(change).withValues(alpha: .16),
      signColor: (change) => c.ink,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 0),
                child: Row(
                  children: [
                    if (label != null && theme.effects.ornament)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 10),
                        child: _SpeedLines(),
                      ),
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.ink),
                      ),
                    ),
                    if (copyable)
                      StreamlineButton(
                        small: true,
                        onPressed: details.copy,
                        child: StreamlineSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return _PlateLamp(
          focused: details.isFocused,
          child: StreamlineCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?head,
                // A long line ends inside the rim.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: child,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('lines', lines.length))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'numbered'))
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wraps'))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('copyable', value: copyable, ifFalse: 'no copy'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('copyLabel', copyLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The lamp behind the plate while the keys are on its lines: it spills past the
// foot and lights the rim from below, as on every framed part.
class _PlateLamp extends StatelessWidget {
  const _PlateLamp({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: focused ? 1 : 0),
      duration: const Duration(milliseconds: 120),
      builder: (context, focus, child) => InkPaint(
        painter: _PlateLampPainter(m, focus, behind: true),
        foregroundPainter: _PlateLampPainter(m, focus, behind: false),
        child: child,
      ),
      child: child,
    );
  }
}

class _PlateLampPainter extends CustomPainter {
  const _PlateLampPainter(this.m, this.focus, {required this.behind});

  final Metal m;
  final double focus;
  final bool behind;

  @override
  void paint(Canvas c, Size s) {
    if (focus <= 0) return;
    final rim = rr(Offset.zero & s, m.theme.shapes.card);
    if (behind) {
      m.footLamp(c, rim, focus);
    } else {
      m.rimLamp(c, rim, rim.deflate(m.theme.shapes.bezel), focus, from: .3);
    }
  }

  @override
  bool shouldRepaint(_PlateLampPainter old) => old.m != m || old.focus != focus;
}

// Three chrome speed lines before the plate's name.
class _SpeedLines extends StatelessWidget {
  const _SpeedLines();

  @override
  Widget build(BuildContext context) => InkPaint(
    size: const Size(22, 11),
    painter: _SpeedLinesPainter(Metal.of(context)),
  );
}

class _SpeedLinesPainter extends CustomPainter {
  const _SpeedLinesPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.speedLines(c, Offset.zero & s);

  @override
  bool shouldRepaint(_SpeedLinesPainter old) => old.m != m;
}
