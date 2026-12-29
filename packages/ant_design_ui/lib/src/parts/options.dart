import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'opening.dart';
import 'spin.dart';

// What a list of choices under a field shows while they are looked for, and
// where they did not come or there are none. Not exported.

/// Words in place of the choices.
Widget antOptionsWords(BuildContext context, String words, {Widget? before}) {
  final part = AntPart(context, const [], const {});
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: part.metrics.sm, vertical: 5),
    child: Row(
      spacing: part.metrics.xs,
      children: [
        ?before,
        Expanded(
          child: Text(
            words,
            style: part.type.base.copyWith(color: part.colors.textTertiary),
          ),
        ),
      ],
    ),
  );
}

/// While they are looked for.
Widget antOptionsLoading(BuildContext context) => antOptionsWords(
  context,
  RawWidgetsLocalizations.of(context).loadingLabel,
  before: const ExcludeSemantics(child: AntSpin(size: AntSize.small)),
);

/// Where there are none.
Widget antOptionsNone(BuildContext context) => antOptionsWords(
  context,
  RawWidgetsLocalizations.of(context).noResultsLabel,
);

/// Where they did not come, with a row that asks again.
Widget antOptionsFailed(
  BuildContext context,
  RawSearchError error, {
  AntStyle? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      antOptionsWords(context, words.searchFailedMessage),
      // The focus stays in the field: the arrow keys come here from there.
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: error.retry,
          child: AntRow(
            label: Text(words.retryButtonLabel),
            states: {if (error.focused) WidgetState.hovered},
            style: style,
          ),
        ),
      ),
    ],
  );
}

/// The piece such a list stands on, a little under its field, which unrolls as
/// it comes.
class AntOptionsPiece extends StatelessWidget {
  /// The piece round [child].
  const AntOptionsPiece({super.key, this.style, required this.child});

  /// Its look over [AntThemeData.dropdownStyle].
  final AntStyle? style;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
      curve: Curves.easeOutCirc,
      builder: (context, t, piece) => Opacity(
        opacity: t,
        child: Transform.scale(
          scaleY: 0.8 + 0.2 * t,
          alignment: Alignment.topCenter,
          child: piece,
        ),
      ),
      child: AntFloating(
        layers: [style, AntTheme.of(context).dropdownStyle],
        padding: const EdgeInsets.all(4),
        child: child,
      ),
    ),
  );
}
