import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'popover.dart' show BacklitFloating;
import 'select.dart' show backlitOpeningMotion;

/// One stop of a [BacklitTour]: a part of the page and words about it.
///
/// {@category Overlays}
@immutable
class BacklitTourStep {
  /// A stop at [target].
  const BacklitTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part it is about; null puts the card in the middle.
  final GlobalKey? target;

  /// The card's heading.
  final Widget title;

  /// More words.
  final Widget? body;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// The side of the part the card stands on, where there is room.
  final RawPopoverSide side;

  /// Whether the part can be used during the stop.
  final bool targetInteractive;
}

/// A walk through a page: the page grows dim but for one part, which has a
/// lamp behind it, and a card beside it says what it is for, with Skip,
/// Back and Next.
///
/// Without light the part has a white line round it.
///
/// ```dart
/// BacklitTour(
///   steps: [
///     BacklitTourStep(
///       target: timer,
///       title: const Text('Start here'),
///       body: const Text('One timer runs at a time.'),
///     ),
///   ],
///   step: step,
///   onStepChanged: (next) => setState(() => step = next),
///   child: page,
/// )
/// ```
///
/// {@category Overlays}
class BacklitTour extends StatelessWidget {
  /// A walk through [steps] over [child].
  const BacklitTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.style,
    required this.child,
  });

  /// The stops, in order.
  final List<BacklitTourStep> steps;

  /// The stop that is shown; null when no tour runs.
  final int? step;

  /// Called with the next stop, or null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done is pressed on the last stop.
  final VoidCallback? onFinish;

  /// Called when Skip is pressed.
  final VoidCallback? onSkip;

  /// Its look over [BacklitThemeData.popoverStyle]: the light round the part,
  /// and the card's face, words, corner and padding.
  final BacklitStyle? style;

  /// The page.
  final Widget child;

  static const double _room = 8;
  static const double _corner = 26;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            placement: RawPopoverPlacement(
              side: step.side,
              align: RawPopoverAlign.start,
              gap: 18,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            padding: const EdgeInsets.all(_room),
            radius: _corner,
            targetInteractive: step.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: backlitOpeningMotion,
      barrierBuilder: (context, hole, radius) => BacklitTheme(
        data: theme,
        child: _Dim(hole: hole, radius: radius, style: style),
      ),
      cardBuilder: (context, details) => BacklitTheme(
        data: theme,
        child: _Card(step: steps[details.step], details: details, style: style),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step, ifNull: 'not running'))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// The dim page, with a lamp behind the part that is not.
class _Dim extends StatelessWidget {
  const _Dim({required this.hole, required this.radius, required this.style});

  final Rect? hole;
  final double radius;
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      backlitItemStyle(style),
      backlitItemStyle(BacklitTheme.of(context).popoverStyle),
    ], const {});
    final hole = this.hole;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _Scrim(part.colors.scrim, hole, radius)),
        if (hole != null)
          Positioned.fromRect(
            rect: hole,
            child: IgnorePointer(
              child: BacklitSurface(
                effects: part.effects,
                over: Color.alphaBlend(part.colors.scrim, part.colors.wall),
                face: BacklitFace(
                  fill: part.colors.panel.withValues(alpha: 0),
                  radius: radius,
                  touch: 0,
                  lamp: part.isPlain
                      ? null
                      : const BacklitLamp(power: 0.4, gap: 12),
                  edge: part.isPlain ? part.colors.ink : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Scrim extends CustomPainter {
  const _Scrim(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (hole case final clear?) {
      path
        ..addRRect(RRect.fromRectAndRadius(clear, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scrim old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _Card extends StatelessWidget {
  const _Card({required this.step, required this.details, required this.style});

  final BacklitTourStep step;
  final RawTourDetails details;
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final type = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: BacklitFloating(
        animation: details.animation,
        lit: false,
        style: style,
        child: RawScrollingBody(
          minChildHeight: backlitFieldRoom(context),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(details.stepLabel, style: type.caption),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: DefaultTextStyle(style: type.title, child: step.title),
              ),
            ],
          ),
          bottom: backlitFoot([
            if (!details.isLast)
              BacklitButton.text(
                onPressed: details.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (details.back case final back?)
              BacklitButton(
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            BacklitButton.primary(
              autofocus: true,
              onPressed: details.next,
              child: Text(
                details.isLast
                    ? words.doneButtonLabel
                    : words.tourNextButtonLabel,
              ),
            ),
          ], gap: 20),
          child: step.body == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: backlitTitleGap),
                  child: DefaultTextStyle(
                    style: type.body.copyWith(color: theme.colors.inkMuted),
                    child: step.body!,
                  ),
                ),
        ),
      ),
    );
  }
}
