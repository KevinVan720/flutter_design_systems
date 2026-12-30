/// Shows the snack bars of an app.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../components/toast.dart';
import '../motion.dart';
import '../internal/tokens/behavior.g.dart';

/// What a snack bar has besides its text and its action.
class ExpressiveSnackData {
  /// The values given to [showExpressiveSnackBar].
  const ExpressiveSnackData({
    required this.style,
    required this.withDismissAction,
    required this.actionOnNewLine,
    required this.themes,
  });

  /// The style.
  final ExpressiveComponentThemeData? style;

  /// Whether it has a button to close it.
  final bool withDismissAction;

  /// Whether the action is below the text.
  final bool actionOnNewLine;

  /// The themes of the place that showed it.
  final CapturedThemes themes;
}

/// The snack bars that are open or waiting, the oldest first.
final Expando<List<RawToastController>> expressiveSnackBars =
    Expando<List<RawToastController>>('ExpressiveSnackBar');

/// Shows the snack bars of an app, one at a time.
///
/// An [ExpressiveHost] has it already.
class ExpressiveSnackBarHost extends StatelessWidget {
  /// Shows messages over [child].
  const ExpressiveSnackBarHost({required this.child, super.key});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Directionality.maybeOf(context) == null ||
        MediaQuery.maybeOf(context) == null) {
      return child;
    }
    final fade = ExpressiveMotion.of(context)
        .tokenOf(ExpressiveSnackbarHostBehavior.opacityMotion);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return RawToaster(
      // Material's `ScaffoldMessenger`: one shown, the rest in order.
      motion: RawMotion.spring(
        dampingRatio: fade.dampingRatio,
        stiffness: fade.stiffness,
      ),
      maxVisible: 1,
      padding: EdgeInsets.zero,
      // The snackbar keeps its own width (`containerMaxWidth`) and margin.
      constraints: const BoxConstraints(minWidth: double.infinity),
      // Compose's snackbar takes no swipe; neither did 0.4.1's.
      swipeDirection: DismissDirection.none,
      toastBuilder: _paint,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          child,
          // The keyboard keeps the snackbar above it, as it did a
          // snackbar's place in 0.4.1.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: keyboard,
            child: const IgnorePointer(
              child: RawToasterKeepClear(child: SizedBox.expand()),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _paint(BuildContext context, RawToastDetails details) {
    final toast = details.toast;
    final data = toast.data! as ExpressiveSnackData;
    return ExpressiveSnackBarTransition(
      // The toaster wraps a leaving toast anew (out of reach of pointer and
      // focus): the key keeps its fade and scale going from where they are.
      key: GlobalObjectKey(toast),
      visible: !details.exiting,
      // `Snackbar(snackbarData)`'s margin, centred as `Scaffold` places
      // the host.
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.all(ExpressiveSnackbarBehavior.margin),
          child: data.themes.wrap(
            ExpressiveSnackBar(
              Text(toast.message),
              style: data.style,
              actionLabel: switch (toast.actionLabel) {
                final String label => Text(label),
                null => null,
              },
              onAction: details.runAction,
              withDismissAction: data.withDismissAction,
              onDismiss: details.dismiss,
              actionOnNewLine: data.actionOnNewLine,
            ),
          ),
        ),
      ),
    );
  }
}
