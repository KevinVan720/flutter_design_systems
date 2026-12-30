import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A list that is loaded again when the user pulls it down at its top.
///
/// ```dart
/// AntRefreshIndicator(
///   onRefresh: load,
///   child: ListView(children: rows),
/// )
/// ```
///
/// {@category Feedback}
class AntRefreshIndicator extends StatelessWidget {
  /// A list that calls [onRefresh].
  const AntRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.pullText,
    this.releaseText,
    this.refreshLabel,
    this.style,
  });

  /// Loads the list again. The indicator is shown until the `Future` completes.
  final Future<void> Function() onRefresh;

  /// The list.
  final Widget child;

  /// The text while it is pulled; "Refresh" in the app's language when null.
  final String? pullText;

  /// The text once letting go refreshes the list; [pullText] when null.
  final String? releaseText;

  /// The name of the action for a screen reader; in the app's language when
  /// null.
  final String? refreshLabel;

  /// Its style, over [AntThemeData.refreshIndicatorStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) => RawRefreshIndicator(
    onRefresh: onRefresh,
    refreshLabel: refreshLabel,
    triggerDistance: 60,
    restExtent: 40,
    indicatorBuilder: (context, details) {
      final part = AntPart(context, [
        style,
        AntTheme.of(context).refreshIndicatorStyle,
      ], const {});
      final words = RawWidgetsLocalizations.of(context);
      final pull = pullText ?? words.refreshLabel;
      final armed = details.mode == RawRefreshIndicatorMode.armed;
      return SizedBox(
        height: details.extent,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 40,
            maxHeight: double.infinity,
            child: Center(
              heightFactor: 1,
              child: ExcludeSemantics(
                child: Text(
                  switch (details.mode) {
                    RawRefreshIndicatorMode.refresh => words.refreshingMessage,
                    RawRefreshIndicatorMode.done => words.refreshedMessage,
                    _ => armed ? releaseText ?? pull : pull,
                  },
                  maxLines: 1,
                  style: part.text(
                    part.type.base,
                    part.ink(
                      armed ? part.colors.text : part.colors.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('refreshLabel', refreshLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
