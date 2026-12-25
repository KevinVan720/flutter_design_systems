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
///   current: 1,
/// )
/// ```
///
/// {@category Navigation}
class AuroraStepProgress extends StatelessWidget {
  /// [steps] with [current] under way.
  const AuroraStepProgress({
    super.key,
    required this.steps,
    required this.current,
    this.style,
  });

  /// The steps' names.
  final List<String> steps;

  /// The step under way; the first is 0. As many as there are steps: all are
  /// done.
  final int current;

  /// Its look over [AuroraThemeData.stepStyle]: the light, the faces and the
  /// words.
  final AuroraStyle? style;

  static const double _size = 28;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).stepStyle];
    final words = RawWidgetsLocalizations.of(context);
    final n = steps.length;
    final rest = AuroraPart(context, layers, const {});
    final c = rest.colors;
    Widget line({required bool shown, required bool done}) => Expanded(
      child: shown
          ? SizedBox(
              height: 1,
              child: ColoredBox(color: done ? c.inkFaint : c.rule),
            )
          : const SizedBox.shrink(),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < n; i++)
          Expanded(
            child: Semantics(
              container: true,
              label: steps[i],
              value: i < current ? words.doneButtonLabel : null,
              selected: i == current,
              hint: words.positionLabel(i + 1, n),
              excludeSemantics: true,
              child: Column(
                children: [
                  Row(
                    children: [
                      line(shown: i > 0, done: i <= current),
                      const SizedBox(width: 6),
                      _mark(
                        AuroraPart(context, layers, {
                          if (i == current) WidgetState.selected,
                        }),
                        i,
                      ),
                      const SizedBox(width: 6),
                      line(shown: i < n - 1, done: i < current),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      steps[i],
                      textAlign: TextAlign.center,
                      style: rest.text(
                        rest.theme.textTheme.secondary,
                        i == current ? c.ink : c.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _mark(AuroraPart part, int index) {
    final c = part.colors;
    final here = index == current;
    final done = index < current;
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
                  '${index + 1}',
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
      ..add(IntProperty('current', current))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
