import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'containers.dart';
import 'focus.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one. It
/// is a window with its title bar: the name and a copy button. A line that a
/// change adds is tinted behind a `+`, one it takes away behind a `−`.
///
/// It is set in Pixel Art Mono 10, the look's small letters all as wide, which
/// it brings along. [style] and the theme's slot set another. Long lines scroll
/// sideways together, by the arrow keys as well, or [wrap]. A screen reader
/// hears which lines a change adds and takes away. The copy leaves out the
/// numbers, the signs and the lines taken away. Colouring the language is the
/// app's, through [RawCodeLine.span].
///
/// ```dart
/// PixelCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class PixelCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  PixelCodeBlock(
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
  const PixelCodeBlock.lines(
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

  /// This part's style, over [PixelThemeData.codeBlockStyle]: the window's,
  /// `textStyle` and `foreground` the code's.
  ///
  /// Reads only `fill`, `edge`, `foreground` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.codeBlockStyle], const {});
    final grid = PixelGrid.of(context);
    final media = MediaQuery.of(context);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    // The letters at the whole multiple of their pixels nearest the reader's text size.
    final times = math.max(1, PixelTheme.textScaleOf(context).round());
    final code = TextStyle(
      fontFamily: pixelRegisteredFamily(pixelCodeFontFamily),
      fontFamilyFallback: PixelFace.ten.fallback,
      fontSize: PixelFace.ten.em * times * grid.unit,
      height: PixelFace.ten.line / PixelFace.ten.em,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: look.words(c.text),
    ).merge(look.textStyle);
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.success.face : c.danger.face;
    // The code is measured and drawn in device pixels, the window round it as every part is.
    final unit = grid.inDevicePixels.unit;
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(grid.devicePixelRatio),
      ),
      child: RawCodeBlock(
        lines: lines,
        lineNumbers: lineNumbers,
        wrap: wrap,
        textDirection: textDirection,
        onCopy: onCopy,
        copiedLabel: copiedWord,
        textStyle: code,
        numberStyle: TextStyle(color: c.textMuted),
        padding: EdgeInsets.symmetric(horizontal: 7 * unit, vertical: 6 * unit),
        rowColor: (change) => toneOf(change).withValues(alpha: .2),
        signColor: (change) => look.words(c.text),
        builder: (context, details, child) => MediaQuery(
          data: media,
          child: PixelFocusMark(
            shown: details.isFocused,
            child: PixelCard(
              padding: 1,
              style: RawStyle.layered([style, theme.codeBlockStyle]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (label != null || copyable)
                    PixelPaint(
                      painter: (canvas) => canvas
                        ..shape(
                          PixelShape.box(
                            canvas.width,
                            canvas.height + 4,
                            PixelCorners.medium,
                          ).rows(0, canvas.height),
                          c.key.face,
                        )
                        ..rect(
                          0,
                          canvas.height - 1,
                          canvas.width,
                          1,
                          look.outline(c.edge),
                        ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          6 * grid.unit,
                          3 * grid.unit,
                          3 * grid.unit,
                          4 * grid.unit,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: pixelLabel(
                                Text(label ?? ''),
                                style: theme.textTheme.label,
                                color: c.key.onFace,
                              ),
                            ),
                            if (copyable)
                              PixelButton(
                                onPressed: details.copy,
                                child: PixelSwap<bool>(
                                  value: details.copied,
                                  builder: (context, copied) =>
                                      Text(copied ? copiedWord : copyWord),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  PixelDeviceBox(style: code, child: child),
                ],
              ),
            ),
          ),
        ),
      ),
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}
