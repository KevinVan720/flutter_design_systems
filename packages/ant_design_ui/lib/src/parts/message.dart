import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'opening.dart';
import 'spin.dart';
import 'status.dart';

/// The kind of a message, which sets its icon. On a phone only a success, an
/// error and a loading one have an icon.
///
/// {@category Feedback}
enum AntMessageType {
  /// Information; blue.
  info,

  /// A success; green.
  success,

  /// A warning; orange.
  warning,

  /// An error; red.
  error,

  /// Something that is still running, with a spinner.
  loading;

  AntTone _tone(AntColors c) => switch (this) {
    success => c.success,
    warning => c.warning,
    error => c.error,
    _ => c.info,
  };

  Widget get _sign => switch (this) {
    info => const AntIcon(AntIcons.infoCircleFilled),
    success => const AntIcon(AntIcons.checkCircleFilled),
    warning => const AntIcon(AntIcons.exclamationCircleFilled),
    error => const AntIcon(AntIcons.closeCircleFilled),
    loading => const AntLoadingIcon(),
  };

  // A phone shows a large sign over the words, or words alone.
  AntIconData? get _large => switch (this) {
    success => AntIcons.checkOutlined,
    error => AntIcons.closeOutlined,
    _ => null,
  };
}

/// Where messages are shown: at the top of the window, or in the middle on a
/// phone. An [AntApp] and an [AntHost] have one.
///
/// {@category Feedback}
class AntMessenger extends StatelessWidget {
  /// Shows messages over [child].
  const AntMessenger({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// The style of each message, over [AntThemeData.messageStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final phone = AntTheme.of(context).isMobile;
    return RawToaster(
      alignment: phone ? Alignment.center : Alignment.topCenter,
      maxVisible: phone ? 1 : 5,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
      swipeDirection: phone ? DismissDirection.none : DismissDirection.up,
      motion: antPopoverMotion,
      constraints: BoxConstraints(maxWidth: phone ? 204 : 640),
      toastBuilder: (context, details) => _Message(details, style),
      child: child,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.details, this.style);

  final RawToastDetails details;
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = AntPart(
      context,
      [style, AntTheme.of(context).messageStyle],
      {if (details.focused) WidgetState.focused},
    );
    final type = switch (toast.data) {
      final AntMessageType own => own,
      _ => AntMessageType.info,
    };
    final still = rawReduceMotionOf(context);
    final phone = part.isMobile;
    return AntEased(
      animation: details.animation,
      curve: antEaseInOut,
      child: Center(
        heightFactor: 1,
        child: phone ? _large(part, type) : _box(part, type),
      ),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, still || phone ? 0 : -64 * (1 - t)),
          child: child,
        ),
      ),
    );
  }

  Widget? get _action {
    final toast = details.toast;
    return toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
  }

  Widget _box(AntPart part, AntMessageType type) {
    final c = part.colors;
    final action = _action;
    return part.surface(
      AntFace(
        fill: c.elevated,
        radius: part.corners.lg,
        shadows: AntElevation.floating.shadows(isDark: c.isDark),
      ),
      child: Padding(
        padding: part.padding(
          EdgeInsets.symmetric(
            horizontal: part.metrics.sm,
            vertical:
                (part.metrics.controlHeightLarge -
                    part.type.base.fontSize! * part.type.base.height!) /
                2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: part.metrics.xs,
          children: [
            IconTheme.merge(
              data: IconThemeData(
                color: part.look.iconColor ?? type._tone(c).base,
                size: part.look.iconSize ?? part.type.large.fontSize,
              ),
              child: type._sign,
            ),
            Flexible(
              child: DefaultTextStyle(
                style: part.text(part.type.base, part.ink(c.text)),
                child:
                    details.toast.messageWidget ?? Text(details.toast.message),
              ),
            ),
            if (action != null)
              AntButton(
                type: AntButtonType.link,
                size: AntSize.small,
                onPressed: details.runAction,
                style: const AntStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 4),
                  ),
                ),
                child: action,
              ),
          ],
        ),
      ),
    );
  }

  Widget _large(AntPart part, AntMessageType type) {
    const white = Color(0xFFFFFFFF);
    final ink = part.ink(white);
    final sign = type == AntMessageType.loading
        ? AntRing(size: 48, color: ink)
        : type._large == null
        ? null
        : AntIcon(type._large!, size: 36, color: part.iconInk(ink));
    final action = _action;
    final words = DefaultTextStyle(
      style: part.text(part.type.base.copyWith(height: 1.5), ink),
      textAlign: sign == null ? TextAlign.start : TextAlign.center,
      child: details.toast.messageWidget ?? Text(details.toast.message),
    );
    return part.surface(
      AntFace(
        fill: const Color.fromRGBO(0, 0, 0, 0.7),
        radius: part.corners.lg,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: sign == null ? 0 : 150),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: 12,
              vertical: sign == null ? 12 : 35,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ?sign,
              words,
              if (action != null)
                AntButton(
                  size: AntSize.small,
                  ghost: true,
                  onPressed: details.runAction,
                  // As the words over it, whatever a button is in the theme.
                  style: AntStyle(
                    backgroundColor: WidgetStatePropertyAll(
                      ink.withValues(alpha: 0),
                    ),
                    foregroundColor: WidgetStatePropertyAll(ink),
                    side: WidgetStatePropertyAll(BorderSide(color: ink)),
                    shadows: const WidgetStatePropertyAll([]),
                  ),
                  child: action,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [message] for a moment at the top of the window, or in the middle on a
/// phone.
///
/// It disappears after 3 seconds, or after [duration]. With a button
/// ([actionLabel]) it stays until that is pressed, unless you set a [duration];
/// with [persist] it stays until you close it with the controller this returns.
///
/// Not everybody sees it in time, so show anything important on the page too.
///
/// ```dart
/// showAntMessage(
///   context,
///   const Text('The film is published'),
///   type: AntMessageType.success,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showAntMessage(
  BuildContext context,
  Widget message, {
  AntMessageType type = AntMessageType.info,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) => RawToaster.of(context).show(
  RawToast(
    message: semanticLabel ?? antWordsOf(message) ?? '',
    actionLabel: actionLabel == null ? null : antWordsOf(actionLabel) ?? '',
    onAction: onAction,
    duration: persist
        ? null
        : duration ?? (actionLabel == null ? const Duration(seconds: 3) : null),
    data: type,
    messageWidget: message,
    actionWidget: actionLabel,
  ),
);
