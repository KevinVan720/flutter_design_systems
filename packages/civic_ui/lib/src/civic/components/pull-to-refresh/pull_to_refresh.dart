import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/spinner_arc.dart';
import '../../parts/spring.dart';
import '../../theme.dart';

/// A list that is loaded again when it is pulled down.
///
/// Not everybody finds this, so the page needs a button for it too. The button
/// can call [CivicPullToRefreshState.refresh], with a
/// `GlobalKey<CivicPullToRefreshState>`.
///
/// ```dart
/// CivicPullToRefresh(
///   onRefresh: fetchApplications,
///   child: ListView(children: rows),
/// )
/// ```
class CivicPullToRefresh extends StatefulWidget {
  /// Loads [child] again when it is pulled down.
  const CivicPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.refreshingMessage,
    this.doneMessage,
    this.style,
  });

  /// Loads the content. The message stays until the `Future` completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The text when the finger can let go, also the name of the action for a
  /// screen reader; "Refresh" in the app's language when null.
  final String? refreshLabel;

  /// The text while it loads; "Refreshing" in the app's language when null.
  final String? refreshingMessage;

  /// The text when it is done; "Refreshed" in the app's language when null.
  final String? doneMessage;

  /// Its style, over [CivicThemeData.pullToRefreshStyle].
  ///
  /// Uses only `fill`, `foreground`, `side` and `textStyle`.
  final CivicStyle? style;

  /// The height of the message above the list, at the normal text size.
  static const double band = 56;

  @override
  State<CivicPullToRefresh> createState() => CivicPullToRefreshState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
      )
      ..add(StringProperty('refreshLabel', refreshLabel, defaultValue: null))
      ..add(
        StringProperty(
          'refreshingMessage',
          refreshingMessage,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('doneMessage', doneMessage, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The state of a [CivicPullToRefresh], to load from a button with [refresh].
class CivicPullToRefreshState extends State<CivicPullToRefresh> {
  final _inner = GlobalKey<RawRefreshIndicatorState>();
  var _refreshing = false;

  // Moves the list down under the band while the refresh runs.
  Future<void> _run() async {
    if (mounted) setState(() => _refreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  /// Loads the content as if the list were pulled down, and completes when it
  /// is done.
  Future<void> refresh() async => _inner.currentState?.refresh();

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([widget.style, t.pullToRefreshStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final rest = scaler
        .scale(CivicPullToRefresh.band)
        .clamp(CivicPullToRefresh.band, CivicPullToRefresh.band * 2);
    return RawRefreshIndicator(
      key: _inner,
      onRefresh: _run,
      restExtent: rest,
      triggerDistance: rest * 1.4,
      refreshLabel: widget.refreshLabel,
      refreshingMessage: widget.refreshingMessage,
      doneMessage: widget.doneMessage,
      child: CivicSpringValue(
        value: _refreshing ? rest : 0,
        role: CivicMotionRole.panel,
        child: widget.child,
        builder: (context, down, list) => Padding(
          padding: EdgeInsets.only(top: down < 0 ? 0 : down),
          child: list,
        ),
      ),
      indicatorBuilder: (context, pull) {
        if (pull.extent <= 0) return const SizedBox.shrink();
        final words = switch (pull.mode) {
          RawRefreshIndicatorMode.inactive ||
          RawRefreshIndicatorMode.drag => null,
          RawRefreshIndicatorMode.armed =>
            widget.refreshLabel ?? l.refreshLabel,
          RawRefreshIndicatorMode.refresh =>
            widget.refreshingMessage ?? l.refreshingMessage,
          RawRefreshIndicatorMode.done =>
            widget.doneMessage ?? l.refreshedMessage,
        };
        final turning = pull.mode == RawRefreshIndicatorMode.refresh;
        // The screen reader hears the refresher's own messages.
        return ExcludeSemantics(
          child: SizedBox(
            height: pull.extent,
            child: ClipRect(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: so.backgroundColor ?? t.surface,
                  border: Border(bottom: so.side ?? BorderSide(color: t.rule)),
                ),
                child: OverflowBox(
                  alignment: Alignment.bottomCenter,
                  minHeight: rest,
                  maxHeight: rest,
                  child: Opacity(
                    opacity: (pull.extent / rest).clamp(0.0, 1.0),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CivicSpacing.s12,
                        children: [
                          if (pull.mode != RawRefreshIndicatorMode.done)
                            CivicSpinnerArc(
                              size: scaler.scale(20),
                              color: so.foregroundColor ?? t.action,
                              ring: t.rule,
                              filled: turning
                                  ? null
                                  : pull.progress.clamp(0.0, 1.0),
                            ),
                          if (words != null)
                            Flexible(
                              child: Text(
                                words,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.label
                                    .copyWith(color: t.textPrimary)
                                    .merge(so.textStyle),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
