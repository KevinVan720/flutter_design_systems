import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/spinner_arc.dart';
import '../../theme.dart';

/// A spinner with a text, for a short wait.
///
/// For a whole page use a [CivicLoadingState], for something with a known
/// length a [CivicProgressBar], and in a button [CivicButton.busy].
///
/// ```dart
/// const CivicSpinner(label: Text('Checking your vehicle'))
/// ```
class CivicSpinner extends StatelessWidget {
  /// A spinner with [label].
  const CivicSpinner({super.key, this.label, this.size = 24, this.style});

  /// The text; "Loading" in the app's language when null.
  final Widget? label;

  /// The size of the spinner. It grows with the user's text size.
  final double size;

  /// Its style, over [CivicThemeData.spinnerStyle].
  ///
  /// Uses only `foreground`, `edge` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.spinnerStyle], const {});
    final words =
        label ?? Text(RawWidgetsLocalizations.of(context).loadingLabel);
    final across = MediaQuery.textScalerOf(context).scale(size);
    return Semantics(
      container: true,
      role: SemanticsRole.loadingSpinner,
      liveRegion: true,
      label: civicTextOf(words),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s12,
        children: [
          CivicSpinnerArc(
            size: across,
            color: so.foregroundColor ?? t.action,
            ring: so.sideColor ?? t.rule,
          ),
          Flexible(
            child: civicText(
              words,
              text.body.copyWith(color: t.textSecondary).merge(so.textStyle),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 24))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
