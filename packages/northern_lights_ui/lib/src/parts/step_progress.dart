import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far a task of a few steps has come: a check on what is done, light on
/// the step that is under way.
///
/// ```dart
/// const AuroraStepProgress(
///   steps: ['Account', 'Workspace', 'People'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Navigation}
class AuroraStepProgress extends StatelessWidget {
  /// [steps] with [currentStep] under way.
  const AuroraStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The steps' names.
  final List<String> steps;

  /// The step under way; the first is 0. As many as there are steps: all are
  /// done.
  final int currentStep;

  /// Its look over [AuroraThemeData.stepProgressStyle]: the light, the faces and the
  /// words.
  final AuroraStyle? style;

  static const double _size = 28;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).stepProgressStyle];
    final words = RawWidgetsLocalizations.of(context);
    final n = steps.length;
    final rest = AuroraPart(context, layers, const {});
    final c = rest.colors;
    final quiet = rest.theme.textTheme.secondary;
    Widget step(int i, Widget child) => Semantics(
      container: true,
      label: steps[i],
      value: i < currentStep ? words.doneButtonLabel : null,
      selected: i == currentStep,
      hint: words.positionLabel(i + 1, n),
      excludeSemantics: true,
      child: child,
    );
    AuroraPart at(int i) => AuroraPart(context, layers, {
      if (i == currentStep) WidgetState.selected,
    });
    Widget mark(int i) => _mark(at(i), i, words.formatDecimal(i + 1));
    Widget name(int i, TextAlign align) {
      final part = at(i);
      return Text(
        steps[i],
        textAlign: align,
        style: part.text(
          quiet,
          part.ink(i == currentStep ? c.ink : c.inkMuted),
        ),
      );
    }

    Widget line({required bool done}) =>
        ColoredBox(color: done ? c.inkFaint : c.rule);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_fits(context, constraints.maxWidth / n - 8, quiet)) {
          // Under each other, each beside its name.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: _size / 2 - 0.5,
                      vertical: 5,
                    ),
                    child: SizedBox(
                      width: 1,
                      height: 12,
                      child: line(done: i <= currentStep),
                    ),
                  ),
                step(
                  i,
                  Row(
                    children: [
                      mark(i),
                      const SizedBox(width: 12),
                      Expanded(child: name(i, TextAlign.start)),
                    ],
                  ),
                ),
              ],
            ],
          );
        }
        Widget beside({required bool shown, required bool done}) => Expanded(
          child: shown
              ? SizedBox(height: 1, child: line(done: done))
              : const SizedBox.shrink(),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: step(
                  i,
                  Column(
                    children: [
                      Row(
                        children: [
                          beside(shown: i > 0, done: i <= currentStep),
                          const SizedBox(width: 6),
                          mark(i),
                          const SizedBox(width: 6),
                          beside(shown: i < n - 1, done: i < currentStep),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: name(i, TextAlign.center),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Whether every word of the names has room in [width].
  bool _fits(BuildContext context, double width, TextStyle style) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    try {
      return steps.every((name) {
        painter
          ..text = TextSpan(text: name, style: style)
          ..layout();
        return painter.minIntrinsicWidth <= width;
      });
    } finally {
      painter.dispose();
    }
  }

  Widget _mark(AuroraPart part, int index, String number) {
    final c = part.colors;
    final here = index == currentStep;
    final done = index < currentStep;
    return part.surface(
      AuroraFace(
        fill: here
            ? (part.isPlain ? c.ink : c.lit)
            : done
            ? c.raised
            : c.well,
        hairline: here && !part.isPlain ? 0.16 : 0.12,
        radius: _size / 2,
        reach: 0,
        flare: here && !part.isPlain
            ? const AuroraFlare(width: 0.95, height: 16)
            : null,
      ),
      child: SizedBox.square(
        dimension: _size,
        child: Center(
          child: done
              ? AuroraIcon(
                  AuroraIcons.check,
                  size: 14,
                  weight: 2,
                  applyTextScaling: false,
                  color: part.iconInk(c.ink),
                )
              : Text(
                  number,
                  textScaler: TextScaler.noScaling,
                  style: part.theme.textTheme.caption.copyWith(
                    color: here ? (part.isPlain ? c.onInk : c.ink) : c.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('currentStep', currentStep))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
