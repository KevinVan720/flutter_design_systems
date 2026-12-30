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
import 'route_theme.dart';

/// The width of a [SpectrumDialog].
///
/// {@category Overlays}
enum SpectrumDialogSize {
  /// 400 wide.
  s(400),

  /// 480 wide.
  m(480),

  /// 640 wide.
  l(640),

  /// 960 wide.
  xl(960);

  const SpectrumDialogSize(this.width);

  /// The width. A dialog is never wider than nine tenths of the window.
  final double width;
}

/// A window over the page with a title, a content and buttons. Open it with
/// [showSpectrumDialog].
///
/// For a short question use a [SpectrumAlertDialog].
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
  /// A dialog with [title].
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

  /// The title.
  final Widget title;

  /// A text at the end of the title's line, below the title on a phone.
  final Widget? header;

  /// A picture at the top, as wide as the dialog.
  final Widget? image;

  /// The content, which scrolls when it is too long.
  final Widget? content;

  /// Something before the buttons, such as a checkbox or a note.
  final Widget? footer;

  /// The buttons, with the main one last. They aren't shown when it
  /// [isDismissible].
  final List<Widget> actions;

  /// The width.
  final SpectrumDialogSize size;

  /// Whether it has a button to close it, instead of the [actions].
  final bool isDismissible;

  /// Its style, over [SpectrumThemeData.dialogStyle]. `foregroundColor` and
  /// `textStyle` change only the title.
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`. Also uses
  /// `maximumSize`, for the width.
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
    final route = _DialogScope.maybeOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: math.min(widest, window.width * 0.9),
        maxHeight: window.height * 0.9,
      ),
      child: SpectrumOpening(
        animation: route?.fade,
        rise: route?.rise,
        from: const Offset(0, 20),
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

/// The kind of a [SpectrumAlertDialog].
///
/// {@category Overlays}
enum SpectrumAlertVariant {
  /// Something that the user is about to do. The main button has the accent
  /// colour.
  confirmation,

  /// Something to know. The main button is black.
  information,

  /// Something that can't be undone. The main button is red.
  destructive,

  /// Something that needs care, with an orange icon.
  warning,

  /// Something that went wrong, with a red icon.
  error,
}

/// A short question that must be answered before anything else, with up to
/// three buttons. Open it with [showSpectrumAlert].
///
/// The buttons close it: the main one returns true, the others false.
///
/// {@category Overlays}
class SpectrumAlertDialog extends StatelessWidget {
  /// An alert with [title].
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

  /// The title, usually a question.
  final Widget title;

  /// A text that says what happens then.
  final Widget content;

  /// The label of the main button.
  final String actionLabel;

  /// The label of the button to cancel; null for none.
  final String? cancelLabel;

  /// The label of a third button; null for none.
  final String? secondaryLabel;

  /// Called when the third button is pressed, which also closes the alert.
  final VoidCallback? onSecondary;

  /// The kind, which sets the icon and the colour of the main button.
  final SpectrumAlertVariant variant;

  /// The width.
  final SpectrumDialogSize size;

  /// Its style, over [SpectrumThemeData.dialogStyle].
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

// The route the dialog stands on.
class _DialogScope extends InheritedWidget {
  const _DialogScope({required this.route, required super.child});

  final SpectrumDialogRoute<Object?> route;

  static SpectrumDialogRoute<Object?>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogScope>()?.route;

  @override
  bool updateShouldNotify(_DialogScope old) => route != old.route;
}

/// Opens a dialog and returns what it is closed with; null when the user closes
/// it another way.
///
/// A press beside it closes it only with [barrierDismissible].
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

/// Opens an alert and returns true when its main button is pressed, false for
/// another button, and null when the user closes it another way.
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
  late final SpectrumDialogRoute<T> route;
  final dressed = spectrumRouteTheme(context);
  route = SpectrumDialogRoute<T>(
    isAlert: isAlert,
    semanticLabel: semanticLabel,
    barrierDismissible: barrierDismissible,
    scrim: theme.colors.scrim,
    builder: (context, details) => dressed(
      _DialogScope(
        route: route,
        child: RawAboveKeyboard(
          child: SafeArea(
            child: Center(child: Builder(builder: builder)),
          ),
        ),
      ),
    ),
  );
  return Navigator.of(context, rootNavigator: true).push<T>(route);
}
