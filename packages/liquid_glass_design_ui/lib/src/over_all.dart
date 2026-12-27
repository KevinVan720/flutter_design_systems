import 'package:flutter/widgets.dart';

import 'bar.dart' show glassScreenText;
import 'glass.dart' show sameGlassPage;
import 'sizes.dart' show GlassSizes;
import 'style.dart' show settingsAt;

// Where a menu, a popover, a sheet or an alert opens. An app that keeps its tab bar on all of its pages has them on a [Navigator] of their own
// under it, and that navigator's overlay lies under the bar too. As an iPhone's, what opens goes over the bar: into the overlay round everything.
//
// Nothing here is exported.

// The overlay round the page's own; null where that is the only one, or where the one round it lies on another page of glass, as round an app
// that is shown in a part of another one.
OverlayState? _outer(BuildContext context) {
  final own = Overlay.maybeOf(context);
  if (own == null) return null;
  final all = Overlay.maybeOf(own.context, rootOverlay: true);
  return all != null && sameGlassPage(context, all.context) ? all : null;
}

/// Whether what opens over the page at [context] goes in the outermost overlay, and not in that of the page's navigator. Under a route that has
/// come over the page on that navigator it goes back into its own, and so under the route.
bool goesOver(BuildContext context) =>
    _outer(context) != null && (ModalRoute.isCurrentOf(context) ?? true);

/// The same, as an [OverlayPortal] takes it.
OverlayChildLocation placeOver(BuildContext context) => goesOver(context)
    ? OverlayChildLocation.rootOverlay
    : OverlayChildLocation.nearestOverlay;

/// The overlay in which it opens.
OverlayState overlayOver(BuildContext context) =>
    maybeOverlayOver(context) ?? Overlay.of(context);

/// The same; null where there is none.
OverlayState? maybeOverlayOver(BuildContext context) =>
    goesOver(context) ? _outer(context) : Overlay.maybeOf(context);

// The screen as that overlay has it, where it isn't the page's own: an app may have told its pages of the bar that lies over their foot.
MediaQueryData? _screen(BuildContext context) {
  final found = goesOver(context)
      ? _outer(context)!.context
            .getElementForInheritedWidgetOfExactType<MediaQuery>()
      : null;
  if (found == null) return null;
  context.dependOnInheritedElement(found);
  return (found.widget as MediaQuery).data;
}

/// The safe area of the overlay in which it opens.
EdgeInsets paddingOver(BuildContext context) =>
    _screen(context)?.padding ?? MediaQuery.paddingOf(context);

/// How much of that overlay's foot the system has for itself, a keyboard or none.
double footOver(BuildContext context) =>
    (_screen(context)?.viewPadding ?? MediaQuery.viewPaddingOf(context)).bottom;

/// What a keyboard takes of that overlay.
EdgeInsets insetsOver(BuildContext context) =>
    _screen(context)?.viewInsets ?? MediaQuery.viewInsetsOf(context);

/// What [MediaQuery] says to what lies in that overlay: the page's, with the edges of the overlay's screen.
MediaQueryData screenOver(BuildContext context) {
  final here = MediaQuery.of(context), there = _screen(context);
  return there == null
      ? here
      : here.copyWith(
          size: there.size,
          padding: there.padding,
          viewPadding: there.viewPadding,
          viewInsets: there.viewInsets,
        );
}

/// What lies in that overlay, [builder]'s, with its screen round it. All else it has from the page that opened it.
class OverScreen extends StatelessWidget {
  /// Creates it.
  const OverScreen({super.key, required this.builder});

  /// Builds it.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final child = Builder(builder: builder);
    return _outer(context) == null
        ? child
        : MediaQuery(data: screenOver(context), child: child);
  }
}

/// [child], which Flutter lays out in the page's own overlay, drawn over everything where it stands. It takes no finger.
class DrawnOver extends StatefulWidget {
  /// Creates it.
  const DrawnOver({super.key, required this.child});

  /// What is drawn.
  final Widget child;

  @override
  State<DrawnOver> createState() => _DrawnOverState();
}

class _DrawnOverState extends State<DrawnOver> {
  final _over = OverlayPortalController(debugLabel: 'DrawnOver')..show();

  @override
  Widget build(BuildContext context) => _outer(context) == null
      ? widget.child
      : OverlayPortal.overlayChildLayoutBuilder(
          controller: _over,
          overlayLocation: placeOver(context),
          overlayChildBuilder: (context, place) => IgnorePointer(
            child: Transform(
              transform: place.childPaintTransform,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox.fromSize(
                  size: place.childSize,
                  child: widget.child,
                ),
              ),
            ),
          ),
          child: Visibility.maintain(visible: false, child: widget.child),
        );
}

/// The navigator for a dialog that [context] opens, and what puts the dialog in the look, the reading direction and the size of text of the page
/// that opened it, where that has them from further in than the navigator.
(NavigatorState, Widget Function(Widget dialog)) navigatorOver(
  BuildContext context,
) {
  final own = Navigator.of(context),
      all = goesOver(context)
          ? Navigator.of(context, rootNavigator: true)
          : own;
  if (all == own || !sameGlassPage(context, all.context)) {
    return (own, (dialog) => dialog);
  }
  final themes = InheritedTheme.capture(from: own.context, to: all.context),
      settings = settingsAt(context),
      desktop = GlassSizes.isDesktopOf(context),
      way = Directionality.of(context),
      light = MediaQuery.platformBrightnessOf(context),
      text = glassScreenText(context);
  return (
    all,
    (dialog) => themes.wrap(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: text, platformBrightness: light),
          child: Directionality(
            textDirection: way,
            child: settings(
              desktop
                  ? GlassSizes.desktop(child: dialog)
                  : GlassSizes.touch(child: dialog),
            ),
          ),
        ),
      ),
    ),
  );
}
