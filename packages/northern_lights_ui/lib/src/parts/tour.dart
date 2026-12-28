import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'popover.dart' show AuroraFloating;
import 'select.dart' show auroraOpeningMotion;

/// One stop of an [AuroraTour]: a part of the page and words about it.
///
/// {@category Overlays}
@immutable
class AuroraTourStep {
  /// A stop at [target].
  const AuroraTourStep({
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

/// A walk through a page: the page grows dim but for one part, which is lit
/// from its lower edge, and a card beside it says what it is for, with Skip,
/// Back and Next.
///
/// Without light the part has a white line round it.
///
/// ```dart
/// AuroraTour(
///   steps: [
///     AuroraTourStep(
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
class AuroraTour extends StatelessWidget {
  /// A walk through [steps] over [child].
  const AuroraTour({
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
  final List<AuroraTourStep> steps;

  /// The stop that is shown; null when no tour runs.
  final int? step;

  /// Called with the next stop, or null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done is pressed on the last stop.
  final VoidCallback? onFinish;

  /// Called when Skip is pressed.
  final VoidCallback? onSkip;

  /// Its look over [AuroraThemeData.popoverStyle]: the light round the part,
  /// and the card's face, words, corner and padding.
  final AuroraStyle? style;

  /// The page.
  final Widget child;

  static const double _room = 6;
  static const double _corner = 18;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            placement: RawPopoverPlacement(
              side: step.side,
              align: RawPopoverAlign.start,
              gap: 12,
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
      motion: auroraOpeningMotion,
      barrierBuilder: (context, hole, radius) => AuroraTheme(
        data: theme,
        child: _Dim(hole: hole, radius: radius, style: style),
      ),
      cardBuilder: (context, details) => AuroraTheme(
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// The dim page, and the light round the part that is not.
class _Dim extends StatelessWidget {
  const _Dim({required this.hole, required this.radius, required this.style});

  final Rect? hole;
  final double radius;
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      auroraItemStyle(style),
      auroraItemStyle(AuroraTheme.of(context).popoverStyle),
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
              child: part.surface(
                AuroraFace(
                  fill: part.colors.panel.withValues(alpha: 0),
                  hairline: part.isPlain ? 0.8 : 0.2,
                  radius: radius,
                  reach: 0,
                  flare: part.isPlain
                      ? null
                      : const AuroraFlare(
                          strength: 0.9,
                          width: 0.8,
                          height: 12,
                          maxWidth: 420,
                        ),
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

  final AuroraTourStep step;
  final RawTourDetails details;
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final type = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: AuroraFloating(
        animation: details.animation,
        above: details.side == RawPopoverSide.above,
        style: style,
        child: RawScrollingBody(
          // Each step begins at its top.
          key: ValueKey(details.step),
          minChildHeight: auroraFieldRoom(context),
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
          bottom: auroraFoot([
            if (!details.isLast)
              AuroraButton.text(
                onPressed: details.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (details.back case final back?)
              AuroraButton(
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            AuroraButton.primary(
              autofocus: true,
              onPressed: details.next,
              child: Text(
                details.isLast
                    ? words.doneButtonLabel
                    : words.tourNextButtonLabel,
              ),
            ),
          ], gap: 16),
          child: step.body == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 5),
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
