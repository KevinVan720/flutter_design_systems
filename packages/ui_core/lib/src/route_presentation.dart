/// Whether a page is the first one, one that was pushed, or a sheet.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';

/// How a page is shown, which decides what its top bar has: only a title on a
/// [root] page, a back button on a [pushed] one, a close button on a [sheet].
///
/// ```dart
/// Builder(
///   builder: (context) {
///     final at = RawRoutePresentation.of(context);
///     final label = at.dismissLabel(context);
///     if (label == null) return const SizedBox.shrink();
///     return Semantics(
///       button: true,
///       label: label,
///       onTap: () => Navigator.maybePop(context),
///       child: Text(at == RawRoutePresentation.sheet ? '×' : '‹'),
///     );
///   },
/// )
/// ```
///
/// {@category Overlays & routes}
enum RawRoutePresentation {
  /// The first page of its navigator, with none below it.
  root,

  /// A page pushed over another.
  pushed,

  /// A sheet, a dialog or a full-screen dialog page.
  sheet;

  /// How the page at [context] is shown: what a [RawRoutePresentationScope]
  /// says, or what its route is. Outside a route it is a [root].
  ///
  /// Use this and not the navigator's `canPop`, which is also true for the
  /// first page while a sheet stands over it.
  ///
  /// ```dart
  /// RawRoutePresentation.of(context)
  /// ```
  static RawRoutePresentation of(BuildContext context) {
    final published = RawRoutePresentationScope.maybeOf(context);
    if (published != null) return published;
    final route = ModalRoute.of(context);
    if (route == null || !route.impliesAppBarDismissal) return root;
    final raised =
        route is PopupRoute || (route is PageRoute && route.fullscreenDialog);
    return raised ? sheet : pushed;
  }

  /// The label of the page's back or close button in the app's language; null
  /// on a [root], which has neither.
  ///
  /// ```dart
  /// RawRoutePresentation.of(context).dismissLabel(context)
  /// ```
  String? dismissLabel(BuildContext context) => switch (this) {
    root => null,
    pushed => RawWidgetsLocalizations.of(context).backButtonTooltip,
    sheet => RawWidgetsLocalizations.of(context).closeButtonLabel,
  };
}

/// Says how the page below it is shown, where its route can't tell: a sheet
/// page that is no dialog, or a preview.
///
/// ```dart
/// const RawRoutePresentationScope(
///   presentation: RawRoutePresentation.sheet,
///   child: Text('Share'),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawRoutePresentationScope extends InheritedWidget {
  /// Sets [presentation] for [child].
  const RawRoutePresentationScope({
    required this.presentation,
    required super.child,
    super.key,
  });

  /// How the page is shown.
  final RawRoutePresentation presentation;

  /// The nearest scope's value; null without one.
  static RawRoutePresentation? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<RawRoutePresentationScope>()
      ?.presentation;

  @override
  bool updateShouldNotify(RawRoutePresentationScope oldWidget) =>
      presentation != oldWidget.presentation;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<RawRoutePresentation>('presentation', presentation),
    );
  }
}
