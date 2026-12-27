import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/wall.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'float.dart';
import 'select.dart';

/// The place toasts show in: round an app's pages. [BacklitApp] brings one.
///
/// {@category Feedback}
class BacklitToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const BacklitToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// Each toast's look over [BacklitThemeData.toastStyle]: the light, the
  /// panel, the words, the icon, the corner and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: backlitOpeningMotion,
    padding: const EdgeInsets.all(26),
    constraints: const BoxConstraints(maxWidth: 440),
    toastBuilder: (context, details) => _Toast(details, style),
    stackBuilder: (context, toasts) => BacklitWall.clear(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: toasts,
      ),
    ),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final title =
        toast.titleWidget ?? (toast.title == null ? null : Text(toast.title!));
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final run = details.runAction;
    // As wide as its words, in the middle of its place.
    return Center(
      heightFactor: 1,
      child: BacklitFloat(
        part: part,
        animation: details.animation,
        face: BacklitFace(
          fill: c.panel,
          radius: 26,
          touch: 0,
          lamp: part.isPlain ? null : const BacklitLamp(power: 0.22, gap: 15),
          edge: part.isPlain ? backlitPlainEdge(part) : null,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(18, 7, 7, 7),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BacklitIcon(BacklitIcons.check, color: part.iconInk(c.ink)),
              const SizedBox(width: 9),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        DefaultTextStyle(
                          style: part.text(type.label, part.ink(c.ink)),
                          child: title,
                        ),
                      DefaultTextStyle(
                        style: title == null
                            ? part.text(type.label, part.ink(c.ink))
                            : type.secondary,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        child: toast.messageWidget ?? Text(toast.message),
                      ),
                    ],
                  ),
                ),
              ),
              if (action != null && run != null) ...[
                const SizedBox(width: 10),
                BacklitButton(
                  style: const BacklitStyle(
                    minimumSize: WidgetStatePropertyAll(Size(36, 36)),
                    padding: WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                    ),
                  ),
                  onPressed: run,
                  child: action,
                ),
              ],
              const SizedBox(width: 4),
              BacklitIconButton.plain(
                style: const BacklitStyle(
                  minimumSize: WidgetStatePropertyAll(Size(36, 36)),
                  iconSize: WidgetStatePropertyAll(16),
                ),
                icon: const BacklitIcon(BacklitIcons.close),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .closeButtonLabel,
                onPressed: details.dismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [message] for a moment at the foot of the page, and says it to a
/// screen reader.
///
/// It goes after four seconds, or ten with an action; with [persist] it stays
/// until it is closed.
///
/// ```dart
/// showBacklitToast(
///   context,
///   const Text('Task deleted'),
///   actionLabel: const Text('Undo'),
///   onAction: restore,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showBacklitToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) {
  String? words(Widget? w) =>
      w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;
  return RawToaster.of(context).show(
    RawToast(
      message: semanticLabel ?? words(message) ?? '',
      title: words(title),
      actionLabel: actionLabel == null ? null : words(actionLabel) ?? '',
      onAction: onAction,
      duration: persist
          ? null
          : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
      messageWidget: message,
      titleWidget: title,
      actionWidget: actionLabel,
    ),
  );
}
