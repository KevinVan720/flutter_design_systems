import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/footer_band.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// The bar at the bottom of a page with its main button and, before it, what
/// the button is about, such as a total.
///
/// Put it into [LedgerScreen.footer]; with [floating] it is a card for any
/// other place.
///
/// ```dart
/// LedgerActionBar(summary: Text('\$1,240.00'), detail: Text('Due Nov 1'), label: Text('Pay now'), onTap: pay)
/// ```
class LedgerActionBar extends StatelessWidget {
  /// A bar with a button called [label], or with an [action] of your own.
  const LedgerActionBar({
    this.label,
    this.summary,
    this.detail,
    this.summaryContent,
    this.action,
    this.onTap,
    this.icon,
    this.busy = false,
    this.busyLabel,
    this.floating = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         label != null || action != null,
         'An action bar needs the words of its act (label) or a composed act (action).',
       );

  /// The label of the button.
  final Widget? label;

  /// The amount or the number before the button.
  final Widget? summary;

  /// The text below [summary]; it is shown in capitals.
  final Widget? detail;

  /// What is in place of [summary] and [detail].
  final Widget? summaryContent;

  /// A button of your own in place of the bar's.
  final Widget? action;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onTap;

  /// The focus node of the button; null creates one.
  final FocusNode? focusNode;

  /// Whether the button takes the focus when it first appears.
  final bool autofocus;

  /// The icon of the button.
  final Widget? icon;

  /// Whether the button is busy: it says [busyLabel] and can't be pressed.
  final bool busy;

  /// The label of the button while it is [busy]; null says "Working…".
  final Widget? busyLabel;

  /// Whether it is a card of its own.
  final bool floating;

  /// The width below which the summary is above the button.
  static const double stackBelow = 320;

  /// Its style, over [LedgerComponentThemes.actionBar].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(ledgerSlotProperty('summary', summary, defaultValue: null))
      ..add(ledgerSlotProperty('detail', detail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(ledgerSlotProperty('busyLabel', busyLabel, defaultValue: null))
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.actionBar], const {});
    final room = so.padding(Directionality.of(context));
    final summary = summaryContent ?? _summary(context, so);
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= _bigText ||
        MediaQuery.widthOf(context) < stackBelow;
    final button =
        action ??
        LedgerButton.filled(
          busy
              ? busyLabel ?? Text(LedgerLocalizations.of(context).working)
              : label ?? const Text(''),
          onPressed: busy ? null : onTap,
          icon: icon,
          focusNode: focusNode,
          autofocus: autofocus,
          expand: summary == null || stacked,
        );
    final row = summary == null
        ? so.bounded(button)
        : so.bounded(
            stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _gap,
                    children: [summary, button],
                  )
                : Row(
                    spacing: _gap,
                    children: [
                      Expanded(child: summary),
                      button,
                    ],
                  ),
          );
    if (LedgerFooterBand.around(context)) return row;
    final safePadding = MediaQuery.paddingOf(context);
    return LedgerBottomStand(
      child: floating
          ? DecoratedBox(
              decoration: so.paper(
                RawBoxDecoration(
                  color: t.surface,
                  borderRadius: ledgerStep(t, RawCorner.medium),
                  border: Border.all(color: t.border),
                  boxShadow: t.paperShadow,
                ),
              ),
              child: Padding(
                padding: room ?? const EdgeInsets.all(_card),
                child: row,
              ),
            )
          : DecoratedBox(
              decoration: RawBoxDecoration(
                color: so.backgroundColor ?? t.background,
                borderRadius: ledgerGivesCorners(so)
                    ? ledgerRadius(t, so, RawCorner.none)
                    : null,
                border: Border(
                  top: so.side ?? BorderSide(color: so.sideColor ?? t.hairline),
                ),
                boxShadow: so.lift(null),
              ),
              child: Padding(
                // A room the style gives still clears the home indicator.
                padding:
                    room?.add(EdgeInsets.only(bottom: safePadding.bottom)) ??
                    EdgeInsets.fromLTRB(
                      LedgerChromeMetrics.gutter,
                      LedgerChromeMetrics.footerTop,
                      LedgerChromeMetrics.gutter,
                      math.max(
                        LedgerChromeMetrics.footerFoot,
                        safePadding.bottom,
                      ),
                    ),
                child: row,
              ),
            ),
    );
  }

  Widget? _summary(BuildContext context, RawStyleOf so) {
    final t = context.ledgerTheme;
    final figure = summary;
    final line = detail;
    if (figure == null && line == null) return null;
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (figure != null)
            ledgerText(
              figure,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: so.textStyleOver(t.figureSmall.colored(t.textPrimary)),
            ),
          if (line != null)
            ledgerText(
              line,
              upper: true,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.meta.colored(t.textTertiary),
            ),
        ],
      ),
    );
  }

  // The summary and the act
  // 16 apart, a floating card padded 16, the text scale at which it stacks.
  static const double _gap = 16;
  static const double _card = 16;
  static const double _bigText = 1.3;
}
