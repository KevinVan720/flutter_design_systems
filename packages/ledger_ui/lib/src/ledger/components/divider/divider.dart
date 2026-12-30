/// Lines between content.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A line between content, with a [label] if there is one.
///
/// ```dart
/// LedgerDivider(label: Text('Earlier'))
/// ```
class LedgerDivider extends StatelessWidget {
  /// A thin line; [strong] is a dark one, [total] a double one.
  const LedgerDivider({
    this.label,
    this.strong = false,
    this.total = false,
    this.vertical = false,
    this.style,
    super.key,
  }) : assert(!(vertical && label != null));

  /// The text in the line; it is shown in capitals. A [vertical] line can't
  /// have one.
  final Widget? label;

  /// Whether it is dark.
  final bool strong;

  /// Whether it is double, as above a total.
  final bool total;

  /// Whether it is vertical.
  final bool vertical;

  /// Its style, over [LedgerComponentThemes.divider].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(FlagProperty('strong', value: strong, ifTrue: 'strong'))
      ..add(FlagProperty('total', value: total, ifTrue: 'total'))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.divider], const {});
    final ink =
        so.side?.color ??
        so.sideColor ??
        (strong || total ? t.headRule : t.hairline);
    final thick = so.side?.width ?? 1;
    if (vertical) {
      return ExcludeSemantics(
        child: Padding(
          padding: so.padding(Directionality.of(context)) ?? EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: so.sized(BoxConstraints.tightFor(width: thick)),
            child: ColoredBox(color: ink),
          ),
        ),
      );
    }
    final rule = total
        ? Column(
            mainAxisSize: MainAxisSize.min,
            spacing: LedgerChromeMetrics.focusGap,
            children: [
              for (var i = 0; i < 2; i++)
                SizedBox(
                  height: thick,
                  width: double.infinity,
                  child: ColoredBox(color: ink),
                ),
            ],
          )
        : ConstrainedBox(
            constraints: so.sized(
              BoxConstraints.tightFor(height: thick, width: double.infinity),
            ),
            child: ColoredBox(color: ink),
          );
    final room = so.padding(Directionality.of(context));
    final words = label;
    if (words == null) {
      return ExcludeSemantics(
        child: room == null ? rule : Padding(padding: room, child: rule),
      );
    }
    return Semantics(
      header: true,
      label: ledgerTextOf(words),
      excludeSemantics: true,
      child: Padding(
        padding: room ?? EdgeInsets.zero,
        child: Row(
          spacing: LedgerSpacing.s12,
          children: [
            ledgerText(
              words,
              upper: true,
              style: so.textStyleIn(
                t.meta,
                so.foregroundColor ?? t.textSecondary,
              ),
            ),
            Expanded(child: rule),
          ],
        ),
      ),
    );
  }
}
