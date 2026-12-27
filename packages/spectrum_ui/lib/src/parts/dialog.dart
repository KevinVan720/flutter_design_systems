import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'button.dart';
import 'common.dart';
import 'opening.dart';

/// How wide a [SpectrumDialog] is.
///
/// {@category Overlays}
enum SpectrumDialogSize {
  /// 400.
  s(400),

  /// 480.
  m(480),

  /// 640.
  l(640),

  /// 960.
  xl(960);

  const SpectrumDialogSize(this.width);

  /// Its width, nine tenths of the window at most.
  final double width;
}

/// A panel over the page: a title, what it says or a form, and its buttons at
/// the end of its foot, the main one last.
///
/// One that [isDismissible] has a cross at its top instead of buttons, for
/// something to look at. Open it with [showSpectrumDialog].
///
/// ```dart
/// SpectrumDialog(
///   title: const Text('Share the film'),
///   content: const Text('Everyone with the link can watch it.'),
///   actions: [
///     SpectrumButton(
///       onPressed: () => Navigator.pop(context),
///       variant: SpectrumButtonVariant.secondary,
///       child: const Text('Cancel'),
///     ),
///     SpectrumButton(
///       onPressed: share,
///       variant: SpectrumButtonVariant.accent,
///       child: const Text('Share'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Overlays}
class SpectrumDialog extends StatelessWidget {
  /// A dialog named [title].
  const SpectrumDialog({
    super.key,
    required this.title,
    this.header,
    this.image,
    this.content,
    this.footer,
    this.actions = const [],
    this.size = SpectrumDialogSize.m,
    this.isDismissible = false,
    this.style,
  });

  /// What it is about.
  final Widget title;

  /// Words at the end of the title's line.
  final Widget? header;

  /// A picture over the whole width at its top.
  final Widget? image;

  /// What it says, or the form.
  final Widget? content;

  /// What stands before the buttons: a check box, a note.
  final Widget? footer;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// How wide it is.
  final SpectrumDialogSize size;

  /// Whether a cross closes it, in place of the [actions].
  final bool isDismissible;

  /// Its look over [SpectrumThemeData.dialogStyle]: the panel, the title's
  /// words, the corner, the padding and the largest size.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final window = MediaQuery.sizeOf(context);
    final widest = part.look.maximumSize?.width ?? part.px(size.width);
    final body = type.body.m.copyWith(color: c.body);
    final room = part.padding(const EdgeInsets.all(32));
    final narrow = window.width < 640;
    final end = header;
    final buttons = isDismissible ? const <Widget>[] : actions;
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.panel);

    final name = Semantics(
      header: true,
      namesRoute: true,
      child: DefaultTextStyle(
        style: part.text(type.title.xxl, part.ink(c.heading)),
        child: title,
      ),
    );
    Widget top = end == null
        ? name
        : narrow
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              name,
              DefaultTextStyle(style: body, child: end),
            ],
          )
        : Row(
            spacing: 24,
            children: [
              Expanded(child: name),
              DefaultTextStyle(style: body, child: end),
            ],
          );
    if (isDismissible) {
      top = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(child: top),
          // The cross stands nearer to the corner than the words.
          Transform.translate(
            offset: Offset(
              part.direction == TextDirection.ltr
                  ? room.right - 12
                  : 12 - room.left,
              12 - room.top,
            ),
            child: SpectrumCloseButton(
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
        ],
      );
    }
    final foot = footer;
    final picture = image;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: math.min(widest, window.width * 0.9),
        maxHeight: window.height * 0.9,
      ),
      child: SpectrumOpening(
        animation: _DialogScope.maybeOf(context),
        from: const Offset(0, 20),
        wait: 160 / 410,
        child: SpectrumSurface(
          face: part.face(
            SpectrumFace(
              fill: c.layer2,
              radius: part.corners.panel,
              elevation: SpectrumElevation.none,
            ),
          ),
          child: ClipRRect(
            borderRadius: corners,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (picture != null) SizedBox(height: 140, child: picture),
                Flexible(
                  child: RawScrollingBody(
                    padding: room,
                    minChildHeight:
                        MediaQuery.textScalerOf(context).scale(40) + 40,
                    childMayScroll: true,
                    top: Padding(
                      padding: EdgeInsets.only(
                        bottom: content == null ? 0 : 16,
                      ),
                      child: top,
                    ),
                    bottom: foot == null && buttons.isEmpty
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(top: 32),
                            child: _Foot(
                              footer: foot == null
                                  ? null
                                  : DefaultTextStyle(style: body, child: foot),
                              buttons: buttons,
                            ),
                          ),
                    child: content == null
                        ? const SizedBox(width: double.infinity)
                        : DefaultTextStyle(style: body, child: content!),
                  ),
                ),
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
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(EnumProperty<SpectrumDialogSize>('size', size))
      ..add(
        FlagProperty(
          'isDismissible',
          value: isDismissible,
          ifTrue: 'dismissible',
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The foot: words at the start, the buttons at the end; the buttons under the
// words, and under each other, where they do not fit.
class _Foot extends StatelessWidget {
  const _Foot({required this.footer, required this.buttons});

  final Widget? footer;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final words = footer;
    final row = OverflowBar(
      spacing: 12,
      overflowSpacing: 12,
      alignment: words == null ? MainAxisAlignment.end : null,
      overflowAlignment: OverflowBarAlignment.end,
      children: buttons,
    );
    if (words == null) return row;
    if (buttons.isEmpty) return words;
    return OverflowBar(
      spacing: 24,
      overflowSpacing: 24,
      alignment: MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.start,
      children: [words, row],
    );
  }
}

/// What an alert is about.
///
/// {@category Overlays}
enum SpectrumAlertVariant {
  /// Something the reader is about to do: the button is in the accent.
  confirmation,

  /// Something to know: the button is black.
  information,

  /// Something that cannot be undone: the button is red.
  destructive,

  /// Something that needs care: an orange sign before the title.
  warning,

  /// Something that went wrong: a red sign before the title.
  error,
}

/// A question that has to be answered before anything else: two or three
/// buttons, the main one last.
///
/// Every button closes it with what it stands for: [showSpectrumAlert] gives
/// true for the main one, false for the others, null where the reader went
/// back.
///
/// {@category Overlays}
class SpectrumAlertDialog extends StatelessWidget {
  /// The question [title].
  const SpectrumAlertDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actionLabel,
    this.cancelLabel,
    this.secondaryLabel,
    this.onSecondary,
    this.variant = SpectrumAlertVariant.confirmation,
    this.size = SpectrumDialogSize.m,
    this.style,
  });

  /// What it asks.
  final Widget title;

  /// What follows from it.
  final Widget content;

  /// The words of the main button.
  final String actionLabel;

  /// The words of the button that changes nothing; none when null.
  final String? cancelLabel;

  /// The words of another way out; none when null.
  final String? secondaryLabel;

  /// Called by that one, after the alert has closed.
  final VoidCallback? onSecondary;

  /// What it is about.
  final SpectrumAlertVariant variant;

  /// How wide it is.
  final SpectrumDialogSize size;

  /// Its look over [SpectrumThemeData.dialogStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = SpectrumTheme.of(context).colors;
    final sign = switch (variant) {
      SpectrumAlertVariant.warning => (
        SpectrumIcons.alertDiamond,
        c.mark(c.notice),
      ),
      SpectrumAlertVariant.error => (
        SpectrumIcons.alertTriangle,
        c.negative[900],
      ),
      _ => null,
    };
    SpectrumButton aside(String label, VoidCallback onPressed) =>
        SpectrumButton(
          onPressed: onPressed,
          variant: SpectrumButtonVariant.secondary,
          fillStyle: SpectrumFillStyle.outline,
          child: Text(label),
        );
    return SpectrumDialog(
      size: size,
      style: style,
      title: sign == null
          ? title
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                SizedBox(
                  height: 26,
                  child: SpectrumIcon(sign.$1, size: 20, color: sign.$2),
                ),
                Flexible(child: title),
              ],
            ),
      content: content,
      actions: [
        if (cancelLabel case final label?)
          aside(label, () => Navigator.pop(context, false)),
        if (secondaryLabel case final label?)
          aside(label, () {
            Navigator.pop(context, false);
            onSecondary?.call();
          }),
        SpectrumButton(
          onPressed: () => Navigator.pop(context, true),
          variant: switch (variant) {
            SpectrumAlertVariant.confirmation => SpectrumButtonVariant.accent,
            SpectrumAlertVariant.destructive => SpectrumButtonVariant.negative,
            _ => SpectrumButtonVariant.primary,
          },
          child: Text(actionLabel),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('actionLabel', actionLabel))
      ..add(StringProperty('cancelLabel', cancelLabel, defaultValue: null))
      ..add(EnumProperty<SpectrumAlertVariant>('variant', variant));
  }
}

// How open the dialog's route is.
class _DialogScope extends InheritedWidget {
  const _DialogScope({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogScope>()?.animation;

  @override
  bool updateShouldNotify(_DialogScope old) => animation != old.animation;
}

/// Opens the [SpectrumDialog] that [builder] builds over a darkened page, and
/// gives what it is closed with.
///
/// Escape closes it; a press beside it only where [barrierDismissible] says
/// so.
///
/// ```dart
/// final shared = await showSpectrumDialog<bool>(
///   context: context,
///   builder: (context) => const ShareDialog(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showSpectrumDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
  String? semanticLabel,
}) => _show<T>(
  context,
  builder,
  isAlert: false,
  barrierDismissible: barrierDismissible,
  semanticLabel: semanticLabel,
);

/// Opens the [SpectrumAlertDialog] that [builder] builds: true once its main
/// button is pressed, false for another, null where the reader went back.
///
/// ```dart
/// final sure = await showSpectrumAlert(
///   context: context,
///   builder: (context) => const SpectrumAlertDialog(
///     variant: SpectrumAlertVariant.destructive,
///     title: Text('Delete the film?'),
///     content: Text('Its comments and versions go with it.'),
///     cancelLabel: 'Cancel',
///     actionLabel: 'Delete',
///   ),
/// );
/// ```
///
/// {@category Overlays}
Future<bool?> showSpectrumAlert({
  required BuildContext context,
  required WidgetBuilder builder,
  String? semanticLabel,
}) => _show<bool>(
  context,
  builder,
  isAlert: true,
  barrierDismissible: false,
  semanticLabel: semanticLabel,
);

Future<T?> _show<T>(
  BuildContext context,
  WidgetBuilder builder, {
  required bool isAlert,
  required bool barrierDismissible,
  required String? semanticLabel,
}) {
  final theme = SpectrumTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: spectrumDialogMotion,
      closeMotion: spectrumDialogExit,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => SpectrumTheme(
        data: theme,
        child: _DialogScope(
          animation: details.animation,
          child: RawAboveKeyboard(
            child: SafeArea(
              child: Center(child: Builder(builder: builder)),
            ),
          ),
        ),
      ),
    ),
  );
}
