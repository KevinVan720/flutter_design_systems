import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../app.dart';
import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/merge.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_room.dart';
import 'route_theme.dart';

/// Gives a [HologramDialog] the animation of the route that opens it, so that
/// it appears with it.
///
/// [showHologramDialog] has one. In a route of your own, put one round the
/// dialog. [HologramMerge] says whether a component uses it.
///
/// ```dart
/// HologramMaterialize(animation: animation, child: HologramDialog(title: const Text('Saved')))
/// ```
///
/// {@category Parts}
class HologramMaterialize extends InheritedWidget {
  /// Gives [animation] to [child].
  const HologramMaterialize({
    super.key,
    required this.animation,
    required super.child,
  });

  /// How much of the component has appeared, 0 to 1.
  final Animation<double> animation;

  /// The animation above [context], or null.
  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<HologramMaterialize>()
      ?.animation;

  @override
  bool updateShouldNotify(HologramMaterialize old) =>
      old.animation != animation;
}

/// A dialog with a title, a text and buttons. Show it with
/// [showHologramDialog].
///
/// ```dart
/// showHologramDialog<bool>(
///   context: context,
///   builder: (context) => HologramDialog(
///     title: const Text('Discard this entry?'),
///     content: const Text('1 h 20 m of Design review will be lost.'),
///     actions: [
///       HologramButton.text(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
///       HologramButton.primary(isDestructiveAction: true, onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Parts}
class HologramDialog extends StatelessWidget {
  /// A dialog with a [title].
  const HologramDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title.
  final Widget title;

  /// The text or other content below the title.
  final Widget? content;

  /// The buttons, with the main one last.
  final List<Widget> actions;

  /// Its style, over [HologramThemeData.dialogStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `textStyle` for the
  /// title, `padding`, `maximumSize` for the width, and `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.dialogStyle], const {});
    final widest = look.maximumSize?.width;
    final room =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.fromLTRB(24, 22, 24, 18);
    // The frame's lines: what scrolls stays off them.
    final edge = EdgeInsets.only(
      top: math.min(2, room.top),
      bottom: math.min(2, room.bottom),
    );
    final words = content;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widest == null || widest.isInfinite ? 420 : widest,
      ),
      child: HologramSurface(
        kind: HologramSurfaceKind.float,
        color: look.sideColor,
        effects: look.effects,
        radius: hologramRadiusOf(look, hologramRounder(theme.panelRadius, 4)),
        build:
            HologramMerge.resolve(context, kind: HologramDialog) ==
                HologramMerge.merge
            ? HologramMaterialize.maybeOf(context)
            : null,
        child: Padding(
          padding: edge,
          child: RawScrollingBody(
            padding: room - edge,
            minChildHeight: hologramFieldRoom(context),
            bottom: actions.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 10,
                      children: actions,
                    ),
                  ),
            // Title and words scroll when the dialog has no room for them
            // (a phone on its side, large text); the actions stay.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: theme.textTheme.title
                        .copyWith(color: c.ink)
                        .merge(look.textStyle),
                    child: title,
                  ),
                ),
                if (words != null) ...[
                  const SizedBox(height: 10),
                  DefaultTextStyle(
                    style: theme.textTheme.body.copyWith(color: c.inkMuted),
                    child: words,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Shows the dialog of [builder] over the page, and completes with the value it
/// is closed with.
///
/// With [isAlert] a screen reader says that it is an alert, and a tap outside
/// only closes it when [barrierDismissible] is true.
///
/// {@category Parts}
Future<T?> showHologramDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = HologramTheme.of(context);
  final dressed = hologramRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: theme.motion.materialize,
      closeMotion: const RawMotion.timed(
        duration: Duration(milliseconds: 160),
        curve: Curves.easeInQuad,
      ),
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) => dressed(
        Builder(
          builder: (context) => HologramScrim(
            animation: animation,
            theme: HologramTheme.of(context),
          ),
        ),
      ),
      builder: (context, details) => dressed(
        HologramMaterialize(
          animation: details.animation,
          child: RawAboveKeyboard(
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: HologramParallax(child: Builder(builder: builder)),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The colour that covers the page behind a dialog or a sheet: that of the
/// background, see-through.
///
/// {@category Parts}
class HologramScrim extends StatelessWidget {
  /// The cover for a [theme].
  const HologramScrim({
    super.key,
    required this.animation,
    required this.theme,
  });

  /// How far it has appeared, 0 to 1.
  final Animation<double> animation;

  /// The theme whose background colour it uses.
  final HologramThemeData theme;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
    child: ColoredBox(
      color: theme.colors.room.withValues(alpha: theme.isDark ? 0.72 : 0.6),
      child: const SizedBox.expand(),
    ),
  );
}
