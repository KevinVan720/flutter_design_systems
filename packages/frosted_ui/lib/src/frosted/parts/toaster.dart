import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/toast.dart';
import '../localizations.dart';
import '../theme.dart';

/// What a toast of Frosted has besides its texts: its [tone], its [icon], and
/// widgets instead of the texts.
@immutable
class FrostedToastLook {
  /// The options of a toast.
  const FrostedToastLook({
    required this.tone,
    this.icon,
    this.message,
    this.title,
    this.actionLabel,
  });

  /// What it means, which gives its icon and its colour.
  final FrostedTone tone;

  /// The icon; null uses that of the [tone].
  final Widget? icon;

  /// The message as a widget; null uses the text.
  final Widget? message;

  /// The title as a widget; null uses the text.
  final Widget? title;

  /// The label of the action as a widget; null uses the text.
  final Widget? actionLabel;
}

/// The toasts over the app, which [FrostedHost] adds. They show one after the
/// other as a [FrostedSnackBar] at the bottom ([RawToaster]), in the middle of
/// the page and above a navigation bar or a footer.
///
/// The time stops while the pointer is over a toast or it has the focus. A
/// swipe or Escape dismisses it, and F6 moves the focus to it.
class FrostedToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const FrostedToaster({required this.child, super.key});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = FrostedBreakpoints.isWide(context);
    return RawToaster(
      maxVisible: 1,
      alignment: AlignmentDirectional.bottomCenter,
      padding: EdgeInsets.fromLTRB(
        FrostedChromeMetrics.toastSide,
        0,
        FrostedChromeMetrics.toastSide,
        wide
            ? FrostedChromeMetrics.toastWideEdge
            : FrostedChromeMetrics.toastOverBar,
      ),
      constraints: const BoxConstraints(
        maxWidth: FrostedChromeMetrics.toastWideWidth,
      ),
      regionLabel: FrostedLocalizations.of(context).notifications,
      toastBuilder: _paint,
      child: child,
    );
  }

  static Widget _paint(BuildContext context, RawToastDetails view) {
    final toast = view.toast;
    final data = toast.data;
    final look = data is FrostedToastLook
        ? data
        : const FrostedToastLook(tone: FrostedTone.success);
    final card = FrostedSnackBar(
      look.message ?? Text(toast.message),
      title: look.title ?? (toast.title == null ? null : Text(toast.title!)),
      tone: look.tone,
      icon: look.icon,
      actionLabel: toast.actionLabel == null
          ? null
          : look.actionLabel ?? Text(toast.actionLabel!),
      onAction: view.runAction,
    );
    final face = !FrostedMotion.of(context).moves
        ? card
        : AnimatedBuilder(
            animation: view.animation,
            child: card,
            builder: (context, child) {
              final v = view.animation.value.clamp(0.0, 1.0);
              return Opacity(
                opacity: v,
                child: Transform.translate(
                  offset: Offset(0, (1 - v) * FrostedChromeMetrics.toastRise),
                  child: child,
                ),
              );
            },
          );
    return face;
  }
}
