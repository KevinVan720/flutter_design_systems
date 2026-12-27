import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A list that is read again when it is pulled down from its top.
///
/// Words come with the pull. They darken once letting go refreshes the list,
/// and stay until that is done.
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
  /// [child] refreshed by [onRefresh].
  const AntRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.pullText,
    this.releaseText,
    this.refreshLabel,
    this.style,
  });

  /// Reads the list again; it is busy until this completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// What it says while it is pulled; "Refresh" in the reader's language when
  /// null.
  final String? pullText;

  /// What it says once letting go refreshes the list; [pullText] when null.
  final String? releaseText;

  /// What a screen reader calls the action that refreshes it.
  final String? refreshLabel;

  /// Its look over [AntThemeData.refreshIndicatorStyle]: the words.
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
