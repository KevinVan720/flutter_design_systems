/// The steps of a form.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../format.dart';
import '../../parts/face.dart';
import '../../parts/position_words.dart';
import '../../theme.dart';
import '../../parts/content.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// The steps of a form, and which one is open.
///
/// Where the names don't fit, only the open step's is shown.
///
/// ```dart
/// LedgerStepProgress(steps: const [Text('Payee'), Text('Amount'), Text('Review')], currentStep: 1)
/// ```
class LedgerStepProgress extends StatelessWidget {
  /// The [steps], open at [currentStep].
  const LedgerStepProgress({
    required this.steps,
    required this.currentStep,
    this.style,
    super.key,
  }) : assert(currentStep >= 0);

  /// The names of the steps; at least two.
  final List<Widget> steps;

  /// The open step, from 0.
  final int currentStep;

  /// Its style, over [LedgerComponentThemes.progress].
  ///
  /// Doesn't use `padding`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('steps', steps))
      ..add(IntProperty('currentStep', currentStep));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  /// Whether the names fit when each has [each] of width.
  bool _wordsFit(BuildContext context, double each, TextStyle face) {
    final locale = Localizations.maybeLocaleOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: locale,
    );
    var fit = true;
    for (final words in steps.map(ledgerTextOf).nonNulls) {
      painter
        ..text = TextSpan(text: upperCaseFor(words, locale), style: face)
        ..layout();
      fit = fit && painter.minIntrinsicWidth <= each - LedgerSpacing.s4;
    }
    painter.dispose();
    return fit;
  }

  @override
  Widget build(BuildContext context) {
    assert(steps.length > 1 && currentStep < steps.length);
    final t = context.ledgerTheme;
    final digits = RawWidgetsLocalizations.of(context);
    final so = LedgerStyleOf([style, t.components.progress], const {});
    final tall = so
        .sized(const BoxConstraints.tightFor(height: _mark))
        .minHeight;
    return Semantics(
      container: true,
      label:
          '${ledgerPosition(context, 'Step', currentStep + 1, steps.length)}, '
          '${ledgerTextOf(steps[currentStep]) ?? ''}',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final each = box.maxWidth / steps.length;
          final named =
              each >= MediaQuery.textScalerOf(context).scale(_named) &&
              _wordsFit(context, each, so.textStyleOver(t.meta.medium));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s8,
            children: [
              SizedBox(
                height: tall,
                child: Stack(
                  children: [
                    // The rule from the first mark's middle to the last's,
                    // inked to the step at hand.
                    Positioned(
                      left: each / 2,
                      right: each / 2,
                      top: tall / 2 - .5,
                      height: 1,
                      child: ColoredBox(color: so.sideColor ?? t.border),
                    ),
                    PositionedDirectional(
                      start: each / 2,
                      top: tall / 2 - 1,
                      height: 2,
                      width: (box.maxWidth - each),
                      child: LedgerEase(
                        value: currentStep / (steps.length - 1),
                        builder: (context, at, _) => FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: at.clamp(0.0, 1.0),
                          child: ColoredBox(
                            color: so.foregroundColor ?? t.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Expanded(
                            child: Center(
                              child: _Mark(
                                n: i + 1,
                                at: i - currentStep,
                                side: tall,
                                style: style,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (named)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < steps.length; i++)
                      Expanded(
                        child: ledgerText(
                          steps[i],
                          upper: true,
                          textAlign: TextAlign.center,
                          style: so.textStyleOver(
                            (i == currentStep ? t.meta.medium : t.meta).colored(
                              i == currentStep
                                  ? t.textPrimary
                                  : i < currentStep
                                  ? t.textSecondary
                                  : t.textTertiary,
                            ),
                          ),
                        ),
                      ),
                  ],
                )
              else
                Text(
                  upperCaseFor(
                    '${LedgerFormat.isolated('${digits.formatDecimal(currentStep + 1)} / ${digits.formatDecimal(steps.length)}')} · ${ledgerTextOf(steps[currentStep]) ?? ''}',
                    Localizations.maybeLocaleOf(context),
                  ),
                  semanticsLabel:
                      '${LedgerFormat.isolated('${digits.formatDecimal(currentStep + 1)} / ${digits.formatDecimal(steps.length)}')} · ${ledgerTextOf(steps[currentStep]) ?? ''}',
                  textAlign: TextAlign.center,
                  style: so.textStyleOver(t.meta.medium.colored(t.textPrimary)),
                ),
            ],
          );
        },
      ),
    );
  }

  static const double _mark = 28;
  static const double _named = 72;
}

/// The number or the check mark of a step.
class _Mark extends StatelessWidget {
  const _Mark({
    required this.n,
    required this.at,
    required this.side,
    this.style,
  });

  final int n;
  final int at;
  final double side;

  // The strip's style, over `components.progress`: each mark's face.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final done = at < 0;
    final so = LedgerStyleOf(
      [style, t.components.progress],
      {if (done) WidgetState.selected},
    );
    return LedgerSurface(
      style: so.dress(
        LedgerSurfaceStyle(
          foregroundColor: done
              ? t.surface
              : at == 0
              ? t.textPrimary
              : t.textTertiary,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? t.textPrimary : t.surface,
            border: Border.all(
              color: at <= 0 ? t.textPrimary : t.border,
              width: at == 0 ? 1.5 : 1,
            ),
          ),
        ),
      ),
      builder: (context, s, _) => Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: s.decoration,
        child: done
            ? LedgerRoleGlyph(
                RawGlyph.check,
                LucideIcons.check,
                size: so.iconSize ?? 14,
                color: s.foregroundColor,
              )
            : Text(
                RawWidgetsLocalizations.of(context).formatDecimal(n),
                textScaler: TextScaler.noScaling,
                style: so.textStyleIn(t.meta.medium, s.foregroundColor),
              ),
      ),
    );
  }
}
