import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'route_theme.dart';

/// A question or a small form over the page: a white piece that rises from the
/// foot of a phone's screen, and stands in the middle of a wide window.
///
/// Open it with [showHyperDialog].
///
/// {@category Overlays}
class HyperDialog extends StatelessWidget {
  /// A dialog named [title].
  const HyperDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// What it asks.
  final Widget title;

  /// What it says about it, or the form.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// Its look over [HyperThemeData.dialogStyle]: the feel, the face, the
  /// title's words, the corner, the padding and the largest size.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final widest = part.look.maximumSize?.width;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widest ?? (_isWide(context) ? 380 : 480),
      ),
      child: HyperGround(
        kind: HyperGroundKind.glass,
        child: part.surface(
          HyperFace(
            fill: c.float,
            material: HyperMaterial.glass,
            radius: 36,
            smooth: HyperFace.soft,
            lift: HyperLift.modal,
          ),
          child: RawScrollingBody(
            padding: part.padding(const EdgeInsets.fromLTRB(24, 25, 24, 24)),
            minChildHeight: hyperFieldRoom(context),
            childMayScroll: true,
            top: SizedBox(
              width: double.infinity,
              child: Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: part.text(type.title, part.ink(c.ink)),
                  textAlign: TextAlign.center,
                  child: title,
                ),
              ),
            ),
            bottom: hyperFoot(actions),
            child: content == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: DefaultTextStyle(
                        style: type.reading.copyWith(
                          color: c.ink.withValues(alpha: c.ink.a * 0.84),
                        ),
                        textAlign: TextAlign.center,
                        child: content!,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// Whether a dialog stands in the middle of the window, and not at its foot.
bool _isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 600;

/// Opens the [HyperDialog] that [builder] builds over a dimmed page, and
/// gives what it is closed with.
///
/// An [isAlert] dialog asks for an answer: a tap beside it does not close it
/// unless [barrierDismissible] says so.
///
/// ```dart
/// final sure = await showHyperDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => HyperDialog(
///     title: const Text('Delete this workspace?'),
///     content: const Text('All its recorded hours go with it.'),
///     actions: [
///       HyperButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       HyperButton.primary(
///         isDestructiveAction: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Delete'),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showHyperDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = HyperTheme.of(context);
  final dressed = hyperRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: _isWide(context) ? HyperMotion.wide : HyperMotion.dialog,
      closeMotion: HyperMotion.dialogOut,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        _Place(
          animation: details.animation,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

// Where a dialog stands, and how it comes there: from under a phone's screen,
// or growing in the middle of a wide window.
class _Place extends StatelessWidget {
  const _Place({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    return RawAboveKeyboard(
      child: SafeArea(
        minimum: wide
            ? const EdgeInsets.all(24)
            : const EdgeInsets.fromLTRB(12, 24, 12, 32),
        child: Align(
          alignment: wide ? Alignment.center : Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, dialog) {
              final t = animation.value;
              if (wide || !moves) {
                return Transform.scale(
                  scale: moves ? 0.8 + 0.2 * t : 1,
                  child: dialog,
                );
              }
              return Transform.translate(
                offset: Offset(0, 40 * (1 - t)),
                child: FractionalTranslation(
                  translation: Offset(0, 1 - t),
                  child: dialog,
                ),
              );
            },
            child: wide || !moves
                ? HyperFading(opacity: animation.drive(_arrival), child: child)
                : child,
          ),
        ),
      ),
    );
  }

  static final Animatable<double> _arrival = _Arrival();
}

// All there half way in; a spring may go past its end.
class _Arrival extends Animatable<double> {
  @override
  double transform(double t) => (t / 0.5).clamp(0.0, 1.0);
}
