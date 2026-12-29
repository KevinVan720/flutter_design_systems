import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// The place toasts show in: round an app's pages. [WeApp] brings one.
///
/// A toast shows in the middle, a little over it; one with an action stands at
/// the page's foot, where it covers less while it waits.
///
/// {@category Feedback}
class WeToaster extends StatefulWidget {
  /// Shows toasts over [child].
  const WeToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// Each toast's look over [WeThemeData.toastStyle]: the ground, the words,
  /// the icon, the corner and the padding.
  final WeStyle? style;

  @override
  State<WeToaster> createState() => _WeToasterState();
}

class _WeToasterState extends State<WeToaster> {
  final GlobalKey<RawToasterState> _middle = GlobalKey();
  final GlobalKey<RawToasterState> _foot = GlobalKey();

  Widget _place(GlobalKey<RawToasterState> key, Widget child, {double? rise}) =>
      RawToaster(
        key: key,
        motion: weDialogMotion,
        alignment: rise == null ? Alignment.bottomCenter : Alignment.center,
        maxVisible: 1,
        padding: EdgeInsets.fromLTRB(
          weSide,
          weSide,
          weSide,
          weSide + (rise ?? 0),
        ),
        constraints: const BoxConstraints(maxWidth: 440),
        toastBuilder: (context, details) => _Toast(details, widget.style),
        child: child,
      );

  @override
  Widget build(BuildContext context) => _place(
    _middle,
    _place(_foot, _Places(middle: _middle, foot: _foot, child: widget.child)),
    // A twentieth of the page's width over its middle.
    rise: MediaQuery.sizeOf(context).width / 10,
  );
}

class _Places extends InheritedWidget {
  const _Places({
    required this.middle,
    required this.foot,
    required super.child,
  });

  final GlobalKey<RawToasterState> middle;
  final GlobalKey<RawToasterState> foot;

  @override
  bool updateShouldNotify(_Places old) => false;
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = WePart(
      context,
      [style, WeTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final type = part.type;
    final icon = toast.data is Widget ? toast.data! as Widget : null;
    final title =
        toast.titleWidget ?? (toast.title == null ? null : Text(toast.title!));
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final run = details.runAction;
    final ink = part.ink(const Color(0xE6FFFFFF));
    final quiet = part.text(type.secondary, ink);
    // Under a sign everything stands in the middle, the action too.
    final middle = action == null || icon != null;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: middle
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (icon != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: IconTheme.merge(
              data: IconThemeData(
                color: part.iconInk(ink),
                size: 40,
                applyTextScaling: false,
              ),
              child: icon,
            ),
          ),
        if (title != null)
          DefaultTextStyle(
            style: part.text(type.smallLabel, ink),
            textAlign: middle ? TextAlign.center : null,
            child: title,
          ),
        DefaultTextStyle(
          style: quiet,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          textAlign: middle ? TextAlign.center : null,
          child: toast.messageWidget ?? Text(toast.message),
        ),
      ],
    );
    final waits = toast.duration == null && icon == null;
    // As wide as its words, in the middle of its place.
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: icon == null ? 0 : 132,
          maxWidth: middle ? 320 : double.infinity,
        ),
        child: WeOpening(
          animation: details.animation,
          face: part.face(
            WeFace(
              fill: part.colors.toast,
              radius: part.corners.toast,
              lift: 2,
            ),
          ),
          child: Padding(
            padding: part.padding(
              icon != null
                  ? const EdgeInsets.symmetric(horizontal: 20, vertical: 28)
                  : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: action == null && !waits
                ? Center(widthFactor: 1, heightFactor: 1, child: words)
                : icon != null && action != null && run != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      words,
                      const SizedBox(height: 16),
                      _press(
                        context,
                        run,
                        ink,
                        DefaultTextStyle(
                          style: part.text(type.smallLabel, ink),
                          child: action,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: words),
                      const SizedBox(width: 8),
                      if (action != null && run != null)
                        _press(
                          context,
                          run,
                          ink,
                          DefaultTextStyle(
                            style: part.text(type.smallLabel, ink),
                            child: action,
                          ),
                        )
                      else
                        _press(
                          context,
                          details.dismiss,
                          ink,
                          label: RawWidgetsLocalizations.of(context)
                              .closeButtonLabel,
                          WeIcon(
                            WeIcons.close,
                            size: 16,
                            color: part.iconInk(ink),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // What is pressed in it: words or a cross, on a paler ground.
  Widget _press(
    BuildContext context,
    VoidCallback onPressed,
    Color ink,
    Widget child, {
    String? label,
  }) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    builder: (context, states, _) => WePressable(
      child: WeSurface(
        face: WeFace(
          fill: ink.withValues(
            alpha: states.contains(WidgetState.pressed)
                ? 0.3
                : states.contains(WidgetState.hovered)
                ? 0.2
                : 0.15,
          ),
          radius: 6,
          line: states.contains(WidgetState.focused) ? ink : null,
          lineWidth: 2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: child,
        ),
      ),
    ),
  );
}

/// Shows [message] for a moment on a dark square over the page, and says it to a
/// screen reader.
///
/// With an [icon] it is WeUI's sign that something is done. It goes after two
/// seconds, without one after three, or ten with an action; with [persist] it
/// stays until it is closed, as one with a [WeSpinner] does while work goes on.
///
/// What went wrong is said in a [WeDialog] or beside the field, not here: a
/// reader may miss it.
///
/// ```dart
/// showWeToast(
///   context,
///   const Text('Sent'),
///   icon: const WeIcon(WeIcons.doneFilled),
/// );
/// ```
///
/// {@category Feedback}
RawToastController showWeToast(
  BuildContext context,
  Widget message, {
  Widget? icon,
  Widget? title,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) {
  String? words(Widget? w) =>
      w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;
  final places = context.getInheritedWidgetOfExactType<_Places>();
  final place = actionLabel == null ? places?.middle : places?.foot;
  return (place?.currentState ?? RawToaster.of(context)).show(
    RawToast(
      message: semanticLabel ?? words(message) ?? '',
      title: words(title),
      actionLabel: actionLabel == null ? null : words(actionLabel) ?? '',
      onAction: onAction,
      duration: persist
          ? null
          : duration ??
                Duration(
                  seconds: actionLabel != null
                      ? 10
                      : icon != null
                      ? 2
                      : 3,
                ),
      data: icon,
      messageWidget: message,
      titleWidget: title,
      actionWidget: actionLabel,
    ),
  );
}
