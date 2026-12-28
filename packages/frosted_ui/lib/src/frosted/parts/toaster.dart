import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/toast.dart';
import '../localizations.dart';
import '../theme.dart';

/// What a Frosted toast carries past the toaster's words: its [tone], its
/// [icon], and the widgets the slab shows for its text.
@immutable
class FrostedToastLook {
  /// A toast's look.
  const FrostedToastLook({
    required this.tone,
    this.icon,
    this.message,
    this.title,
    this.actionLabel,
  });

  /// The mark's text colour and glyph.
  final FrostedTone tone;

  /// The mark's glyph; null is the tone's.
  final Widget? icon;

  /// The confirmation as shown; null shows the toast's message.
  final Widget? message;

  /// The line over it as shown; null shows the toast's title.
  final Widget? title;

  /// The action's word as shown; null shows the toast's action label.
  final Widget? actionLabel;
}

/// The toasts' layer over the app, which [FrostedHost] mounts above the
/// navigator: ui_core's [RawToaster] (the queue, the timer that pauses
/// under a pointer or focus, the swipe and Escape that dismiss, F6 to reach
/// it, the live region), one toast at a time, each painted as a
/// [FrostedSnackBar] rising from below. It is as wide as its words need, up to
/// 440, in the middle of the page (beside a side bar that keeps clear of it,
/// in the middle of the rest). On a phone it stands 12 over what is at the
/// foot (the tab bar, a route's footer, kept clear by ui_core's
/// [RawToasterKeepClear]) or over the screen's safe inset; at desktop width
/// 32 over the window's foot.
class FrostedToaster extends StatelessWidget {
  /// A layer of toasts over [child].
  const FrostedToaster({required this.child, super.key});

  /// The app the toasts float over.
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
      // As wide as its own words, not as the widest there is room for.
      stackBuilder: (context, toasts) =>
          Column(mainAxisSize: MainAxisSize.min, children: toasts),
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
