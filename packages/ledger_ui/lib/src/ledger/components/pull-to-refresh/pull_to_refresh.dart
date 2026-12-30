/// Pulling a list down to load it again.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../theme.dart';
import '../progress/progress.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// Loads a list again when it is pulled down from its top.
///
/// ```dart
/// LedgerPullToRefresh(onRefresh: () async => fetch(), child: ListView(children: rows))
/// ```
class LedgerPullToRefresh extends StatelessWidget {
  /// Lets [child] be pulled down.
  const LedgerPullToRefresh({
    required this.onRefresh,
    required this.child,
    this.style,
    super.key,
  });

  /// Loads the list; the indicator is shown until it is done.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.progress], const {});
    final rule = so.sized(BoxConstraints.tight(const Size(_rule, 2)));
    final words = LedgerLocalizations.of(context);
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      restExtent: _rest,
      refreshLabel: words.fetchAgain,
      refreshingMessage: words.fetching,
      doneMessage: words.fetched,
      indicatorBuilder: (context, details) {
        final at = details.progress.clamp(0.0, 1.0);
        final fetching = details.mode == RawRefreshIndicatorMode.refresh;
        final armed = details.progress >= 1;
        final said = fetching
            ? words.fetching
            : armed
            ? words.letGoToFetch
            : words.pullToFetch;
        if (details.extent <= 0) return const SizedBox.shrink();
        return ClipRect(
          child: SizedBox(
            height: details.extent,
            child: OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: LedgerSpacing.s6,
                children: [
                  if (fetching)
                    LedgerProgressRing(
                      label: Text(words.fetching),
                      size: 20,
                      style: style,
                    )
                  else
                    SizedBox(
                      width: rule.maxWidth * at,
                      height: rule.maxHeight,
                      child: ColoredBox(
                        color: so.foregroundColor ?? t.textPrimary,
                      ),
                    ),
                  // A word longer than the line at a large text size (a
                  // language's "Refreshing") is set smaller rather than cut.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      upperCaseFor(said, Localizations.maybeLocaleOf(context)),
                      semanticsLabel: said,
                      maxLines: 1,
                      style: so.textStyleOver(t.meta.colored(t.textSecondary)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }

  static const double _rest = 56;
  static const double _rule = 64;

  /// Its style, over [LedgerComponentThemes.progress].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('onRefresh', onRefresh));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }
}
