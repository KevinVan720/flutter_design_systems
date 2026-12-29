import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'opening.dart';
import 'progress.dart';

// What a list of choices shows while they are looked for, and where they did
// not come or there are none. Not exported.

/// Words in place of the choices.
Widget spectrumOptionsWords(
  BuildContext context,
  String words, {
  Widget? before,
}) {
  final part = SpectrumPart(context, const [], const {});
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: spectrumMenuEdge(SpectrumSize.m),
      vertical: (part.height - part.line) / 2,
    ),
    child: Row(
      spacing: part.gap,
      children: [
        ?before,
        Expanded(
          child: Text(
            words,
            style: part.words.copyWith(color: part.colors.subdued),
          ),
        ),
      ],
    ),
  );
}

/// While they are looked for.
Widget spectrumOptionsLoading(BuildContext context) => spectrumOptionsWords(
  context,
  RawWidgetsLocalizations.of(context).loadingLabel,
  before: const ExcludeSemantics(
    child: SpectrumProgressCircle(size: SpectrumSize.s),
  ),
);

/// Where there are none.
Widget spectrumOptionsNone(BuildContext context) => spectrumOptionsWords(
  context,
  RawWidgetsLocalizations.of(context).noResultsLabel,
);

/// Where they did not come, with a row that asks again.
Widget spectrumOptionsFailed(
  BuildContext context,
  RawSearchError error, {
  SpectrumStyle? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      spectrumOptionsWords(context, words.searchFailedMessage),
      // The focus stays in the field: the arrow keys come here from there.
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: error.retry,
          child: SpectrumMenuRow(
            label: Text(words.retryButtonLabel),
            states: {if (error.focused) WidgetState.hovered},
            size: SpectrumSize.m,
            style: style,
            isRingInside: true,
          ),
        ),
      ),
    ],
  );
}

/// The piece such a list stands on, a little under its field.
class SpectrumOptionsPiece extends StatelessWidget {
  /// The piece round [child].
  const SpectrumOptionsPiece({super.key, this.style, required this.child});

  /// Its look over [SpectrumThemeData.menuStyle].
  final SpectrumStyle? style;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: SpectrumFloating(
      layers: [style, SpectrumTheme.of(context).menuStyle],
      padding: const EdgeInsets.all(8),
      child: child,
    ),
  );
}
