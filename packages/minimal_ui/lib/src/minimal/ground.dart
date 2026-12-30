import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// What a page stands on: the theme's [surface], or [media], a video or photo
/// that fills the screen.
///
/// On [media] the bars take the dark theme ([MinimalTheme.darkOf]) and the
/// status bar is light. Set it with `MinimalNavItem.media` for a tab or
/// `MinimalPage(background:)` for a page.
enum MinimalBackground {
  /// The theme's background, the default.
  surface,

  /// A video or photo that fills the screen.
  media;

  /// The background at [context]; [surface] when nothing sets one.
  static MinimalBackground of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_MinimalBackgroundMark>()
          ?.background ??
      surface;
}

/// Tells [child] what it stands on. On [MinimalBackground.media] it gets the
/// dark theme and a light status bar. The app shell and
/// `MinimalPage(background:)` use it for you.
class MinimalBackgroundScope extends StatelessWidget {
  /// Puts [child] on [background].
  const MinimalBackgroundScope({
    required this.background,
    required this.child,
    super.key,
  });

  /// What [child] stands on.
  final MinimalBackground background;

  /// What stands on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => _MinimalBackgroundMark(
    background: background,
    child: background == MinimalBackground.surface
        ? child
        : MinimalTheme(
            data: MinimalTheme.darkOf(context),
            darkData: MinimalTheme.darkOf(context),
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: child,
            ),
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<MinimalBackground>('background', background));
  }
}

class _MinimalBackgroundMark extends InheritedWidget {
  const _MinimalBackgroundMark({
    required this.background,
    required super.child,
  });

  final MinimalBackground background;

  @override
  bool updateShouldNotify(_MinimalBackgroundMark oldWidget) =>
      background != oldWidget.background;
}
