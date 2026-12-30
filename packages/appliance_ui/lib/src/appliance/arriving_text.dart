import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written, as captions or the answer of an assistant.
/// Give it the whole text so far each time. New words appear behind a thin
/// line, which shows until [done], and what is there doesn't move. With Reduce
/// Motion they appear at once.
///
/// Use one for each paragraph. A screen reader reads the text so far; tell it
/// yourself when the writing begins and ends.
///
/// ```dart
/// ApplianceArrivingText('The first train leaves at ', done: false)
/// ```
class ApplianceArrivingText extends StatelessWidget {
  /// [text] as it is so far.
  ApplianceArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span] as it is so far, for text with links or several styles.
  const ApplianceArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// The text so far.
  final InlineSpan span;

  /// Whether the text is complete.
  final bool done;

  /// Whether the text that is there at first appears as new too, as for the
  /// next paragraph of an answer.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [ApplianceThemeData.arrivingTextStyle].
  ///
  /// Uses only `iconColor` for the line, and `motion`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      oneByOne: true,
      motion:
          style?.motion ??
          theme.arrivingTextStyle?.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 90)),
      painter: _BehindTheNeedle(layered.iconColor ?? theme.colors.signal),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// Words uncovered from their start by a tuner's needle, which stands after the
// last one.
@immutable
class _BehindTheNeedle extends RawArrivalPainter {
  const _BehindTheNeedle(this.needle);

  final Color needle;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final there = box.width * arrival.presence.clamp(0, 1);
    canvas
      ..save()
      ..clipRect(
        arrival.textDirection == TextDirection.rtl
            ? Rect.fromLTRB(
                box.right - there,
                box.top - box.height,
                box.right + 2,
                box.bottom + box.height,
              )
            : Rect.fromLTRB(
                box.left - 2,
                box.top - box.height,
                box.left + there,
                box.bottom + box.height,
              ),
      );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.ltr ? 1 : -1;
    final em = after.height / 1.45;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(after.center.dx + way * em * .18, after.center.dy),
          width: em * .14,
          height: em * 1.1,
        ),
        Radius.circular(em * .07),
      ),
      Paint()..color = needle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _BehindTheNeedle && other.needle == needle;

  @override
  int get hashCode => needle.hashCode;
}
