import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'theme.dart';

/// Text that is still being written, as live captions or an answer. Give it all
/// the text so far each time. New words come in with a light, and a small light
/// stands after the last one until [done] is true. With Reduce Motion they show
/// at once.
///
/// It shows one paragraph; for a long text use a list of them. A screen reader
/// reads what has arrived. Tell it yourself when the text begins and ends.
///
/// ```dart
/// StudioArrivingText('The first train leaves at ', done: false)
/// ```
class StudioArrivingText extends StatelessWidget {
  /// Shows [text], all of it so far.
  StudioArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], all of it so far, with several styles, links or widgets in
  /// it.
  const StudioArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// All the text so far.
  final InlineSpan span;

  /// Whether no more text will come.
  final bool done;

  /// Whether the text it starts with comes in with a light too, as for the next
  /// paragraph of an answer.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [StudioComponentThemes.arrivingText].
  ///
  /// Uses only `iconColor`, for the light of new words, and `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      style,
      theme.components.arrivingText,
    ], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          theme.components.arrivingText?.motion ??
          const RawMotion.spring(dampingRatio: 1, stiffness: 160),
      painter: _ComingOn(layered.iconColor ?? theme.colors.indicator),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// Words that come on in the lamp's light and cool to their own colour, the lamp
// after the last one.
@immutable
class _ComingOn extends RawArrivalPainter {
  const _ComingOn(this.lamp);

  final Color lamp;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    final area = arrival.box.inflate(arrival.box.height);
    canvas.saveLayer(
      area,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, math.min(1, there * 3))
        ..colorFilter = ColorFilter.mode(
          lamp.withValues(alpha: 1 - there),
          BlendMode.srcATop,
        ),
    );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.ltr ? 1 : -1;
    final em = after.height / 1.45;
    final centre = Offset(after.center.dx + way * em * .42, after.center.dy);
    canvas
      ..drawCircle(
        centre,
        em * .3,
        Paint()
          ..color = lamp.withValues(alpha: lamp.a * .4)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, em * .14),
      )
      ..drawCircle(centre, em * .17, Paint()..color = lamp);
  }

  @override
  bool operator ==(Object other) => other is _ComingOn && other.lamp == lamp;

  @override
  int get hashCode => lamp.hashCode;
}
