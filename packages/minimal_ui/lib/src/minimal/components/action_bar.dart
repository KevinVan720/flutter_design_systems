import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';

/// A bar with the main button of a page and what it is about, such as a total.
/// Usually it is the `MinimalScaffold.footer`; [floating] gives it a card of
/// its own.
///
/// ```dart
/// MinimalActionBar(summary: Text('3 of 5 kept'), detail: Text('Two to go'), label: Text('Log all'), onPressed: logAll)
/// ```
class MinimalActionBar extends StatelessWidget {
  /// A bar with a button labelled [label], or with your own [action].
  const MinimalActionBar({
    super.key,
    this.label,
    this.summary,
    this.detail,
    this.summaryContent,
    this.action,
    this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.floating = false,
    this.style,
  }) : assert(action != null || label != null);

  /// The label of the button.
  final Widget? label;

  /// The number or text beside the button, such as a total.
  final Widget? summary;

  /// A second line under [summary].
  final Widget? detail;

  /// Your own content in place of [summary] and [detail].
  final Widget? summaryContent;

  /// Your own button in place of the built-in one.
  final Widget? action;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether the action is running: the button shows a spinner and can't be
  /// pressed. Not for an [action] of your own.
  final bool busy;

  /// The label of the button while it is [busy]; [MinimalLocalizations.working]
  /// when null.
  final Widget? busyLabel;

  /// Whether it stands on a card of its own, over the page.
  final bool floating;

  /// Its style, over [MinimalComponentThemes.actionBar]. `foregroundColor` and
  /// `textStyle` are for [summary]. The button uses
  /// [MinimalComponentThemes.primaryButton].
  ///
  /// Doesn't use `iconSize`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// The width below which the button stands under [summary].
  static const double stackBelow = 320;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.actionBar],
      {if (action == null && onPressed == null) WidgetState.disabled},
    );
    final summaryWidget =
        summaryContent ??
        (summary == null
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  minimalText(
                    summary!,
                    style: so.textStyle == null && so.foregroundColor == null
                        ? t.figure
                        : so.text(
                            t.figure,
                            so.foregroundColor ??
                                t.figure.color ??
                                t.foreground,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (detail != null)
                    minimalText(
                      detail!,
                      style: t.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ));
    final button =
        action ??
        // A busy button is its own live region: its spinner and words are
        // announced as they change.
        MinimalButton(
          size: MinimalButtonSize.large,
          expand: summaryWidget == null,
          busy: busy,
          onPressed: onPressed,
          child: busy
              ? busyLabel ?? Text(MinimalLocalizations.of(context).working)
              : label!,
        );
    final body = LayoutBuilder(
      builder: (context, constraints) {
        if (summaryWidget == null) return button;
        if (MediaQuery.textScalerOf(context).scale(1) >
                MinimalChromeMetrics.actionBarStackScale ||
            constraints.maxWidth < stackBelow) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              summaryWidget,
              const SizedBox.square(dimension: MinimalSpacing.s12),
              button,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: summaryWidget),
            const SizedBox.square(dimension: MinimalSpacing.s12),
            button,
          ],
        );
      },
    );
    if (!floating) {
      final fill = so.backgroundColor;
      final lift = so.lift(t, null);
      final rim = so.borderSide(null, t.hairline);
      final room = so.paddingIn(context);
      if (fill == null &&
          lift == null &&
          rim == BorderSide.none &&
          room == null &&
          !so.shaped) {
        return so.sized(body);
      }
      return Container(
        padding: room,
        decoration: minimalFrame(
          so.outline(t, RawCorner.none),
          fill: fill,
          side: rim,
          shadows: lift,
        ),
        constraints: so.boxConstraints(),
        child: body,
      );
    }
    return Container(
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(
            horizontal: MinimalSpacing.s12,
            vertical: MinimalChromeMetrics.actionBarPad,
          ),
      decoration: minimalFrame(
        so.outlineOr(t, RawCorner.medium, t.shapes.medium),
        fill: so.backgroundColor ?? t.card,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
        shadows: so.lift(t, t.shadowMd),
      ),
      constraints: so.boxConstraints(
        const BoxConstraints(
          minHeight:
              MinimalChromeMetrics.controlLg +
              2 * MinimalChromeMetrics.actionBarPad,
        ),
      ),
      child: body,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: ''))
      ..add(DiagnosticsProperty<Widget>('summary', summary, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        DiagnosticsProperty<Widget>('busyLabel', busyLabel, defaultValue: null),
      )
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
