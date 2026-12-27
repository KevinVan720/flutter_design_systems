import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'opening.dart';
import 'popup.dart';

/// A panel over the page: a title, what it says or a form, and its buttons at
/// the end of its foot, the main one last. On a phone it comes up from the
/// window's foot, with its buttons across it.
///
/// Open it with [showAntModal].
///
/// ```dart
/// AntModal(
///   title: const Text('Share the film'),
///   actions: [
///     AntButton(
///       onPressed: () => Navigator.pop(context),
///       child: const Text('Cancel'),
///     ),
///     AntButton(
///       type: AntButtonType.primary,
///       onPressed: share,
///       child: const Text('Share'),
///     ),
///   ],
///   child: const Text('Everyone with the link can watch it.'),
/// )
/// ```
///
/// {@category Overlays}
class AntModal extends StatelessWidget {
  /// A panel named [title].
  const AntModal({
    super.key,
    this.title,
    this.actions = const [],
    this.width = 520,
    this.closable = true,
    this.scrollController,
    this.style,
    required this.child,
  });

  /// What it is about.
  final Widget? title;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// How wide it is on a computer.
  final double width;

  /// Whether a cross closes it.
  final bool closable;

  /// Scrolls [child]; its own when null.
  final ScrollController? scrollController;

  /// Its look over [AntThemeData.modalStyle]: the panel, the title's words, the
  /// corner and the padding.
  final AntStyle? style;

  /// What it says, or the form.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).modalStyle,
    ], const {});
    return part.isMobile ? _sheet(context, part) : _panel(context, part);
  }

  Widget _name(AntPart part, TextStyle style) => Semantics(
    header: true,
    namesRoute: true,
    child: DefaultTextStyle(
      style: part.text(style, part.ink(part.colors.text)),
      child: title!,
    ),
  );

  Widget _panel(BuildContext context, AntPart part) {
    final c = part.colors;
    final type = part.type;
    final room = part.padding(
      EdgeInsets.symmetric(
        horizontal: part.metrics.lg,
        vertical: part.metrics.md,
      ),
    );
    final face = AntFace(
      fill: c.elevated,
      radius: part.corners.lg,
      shadows: AntElevation.floating.shadows(isDark: c.isDark),
    );
    // Where a title of one line and the cross have the same middle.
    final heading = type.heading5;
    final corner =
        (heading.fontSize! * heading.height! +
            2 * part.metrics.base -
            part.metrics.controlHeight) /
        2;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: part.surface(
        face,
        child: ClipRRect(
          borderRadius: part.cornersOf(face),
          child: Stack(
            children: [
              RawScrollingBody(
                padding: room,
                controller: scrollController,
                minChildHeight: MediaQuery.textScalerOf(context).scale(40) + 40,
                childMayScroll: true,
                top: title == null
                    ? null
                    : Padding(
                        padding: EdgeInsetsDirectional.only(
                          bottom: part.metrics.xs,
                          end: closable ? part.metrics.lg : 0,
                        ),
                        child: _name(part, heading),
                      ),
                bottom: actions.isEmpty
                    ? null
                    : Padding(
                        padding: EdgeInsets.only(top: part.metrics.sm),
                        child: _Foot(actions, gap: part.metrics.xs),
                      ),
                child: SizedBox(
                  width: double.infinity,
                  child: DefaultTextStyle(style: type.base, child: child),
                ),
              ),
              if (closable)
                PositionedDirectional(
                  top: corner,
                  end: corner,
                  child: AntModalCross(
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheet(BuildContext context, AntPart part) => AntPopup(
    onClose: closable ? () => Navigator.maybePop(context) : null,
    style: style,
    child: RawScrollingBody(
      controller: scrollController,
      minChildHeight: MediaQuery.textScalerOf(context).scale(40) + 40,
      childMayScroll: true,
      top: title == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                16,
                closable ? 40 : 16,
                0,
              ),
              child: _name(
                part,
                part.type.large.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
      bottom: actions.isEmpty
          ? const SizedBox(height: 12)
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _Across(actions),
            ),
      child: Padding(
        padding: part.padding(const EdgeInsets.fromLTRB(16, 12, 16, 0)),
        child: DefaultTextStyle(style: part.type.base, child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('closable', value: closable, ifFalse: 'no cross'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The buttons at the end of a panel's foot; under each other where they do not
// fit.
class _Foot extends StatelessWidget {
  const _Foot(this.buttons, {required this.gap});

  final List<Widget> buttons;
  final double gap;

  @override
  Widget build(BuildContext context) => OverflowBar(
    spacing: gap,
    overflowSpacing: gap,
    alignment: MainAxisAlignment.end,
    overflowAlignment: OverflowBarAlignment.end,
    children: buttons,
  );
}

// The buttons across a phone's panel, each as wide as the next.
class _Across extends StatelessWidget {
  const _Across(this.buttons);

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      final large = MediaQuery.textScalerOf(context).scale(17) > 24;
      return large || buttons.length > 3
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [for (final button in buttons.reversed) button],
            )
          : Row(
              spacing: 8,
              children: [for (final button in buttons) Expanded(child: button)],
            );
    },
  );
}

/// The cross at a panel's corner on a computer. Not exported.
class AntModalCross extends StatelessWidget {
  /// Calls [onPressed].
  const AntModalCross({super.key, this.size, required this.onPressed});

  /// How wide it is; as high as a button when null.
  final double? size;

  /// Closes the panel.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AntReach(
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final part = AntPart(context, const [], states);
        final c = part.colors;
        final ink = part.isHovered || part.isPressed ? c.text : c.textTertiary;
        return AntPressable(
          minSize: Size.zero,
          child: part.surface(
            AntFace(
              fill: part.isPressed
                  ? c.fill
                  : c.fillSecondary.withValues(
                      alpha: part.isHovered ? null : 0,
                    ),
              radius: part.corners.sm,
            ),
            child: SizedBox.square(
              dimension: size ?? part.metrics.controlHeight,
              child: Center(
                child: AntWords(
                  style: part.type.large.copyWith(color: ink),
                  child: const AntIcon(AntIcons.closeOutlined),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// What a question or a note is about: the colour and the sign before it.
///
/// {@category Overlays}
enum AntConfirmType {
  /// A question; orange.
  confirm,

  /// Something to know; blue.
  info,

  /// Something that worked; green.
  success,

  /// Something that needs care; orange.
  warning,

  /// Something that went wrong; red.
  error;

  AntTone _tone(AntColors c) => switch (this) {
    info => c.info,
    success => c.success,
    error => c.error,
    _ => c.warning,
  };

  AntIconData get _sign => switch (this) {
    info => AntIcons.infoCircleFilled,
    success => AntIcons.checkCircleFilled,
    error => AntIcons.closeCircleFilled,
    _ => AntIcons.exclamationCircleFilled,
  };
}

/// Asks something that has to be answered before anything else: true once its
/// main button is pressed, false for Cancel, null where the reader went back.
///
/// A [type] other than a question has one button. With [danger] the main one is
/// red. On a phone the question stands in the middle of the window with its
/// buttons across its foot.
///
/// ```dart
/// final sure = await showAntConfirm(
///   context: context,
///   title: const Text('Delete the film?'),
///   content: const Text('Its comments and versions go with it.'),
///   okLabel: 'Delete',
///   danger: true,
/// );
/// ```
///
/// {@category Overlays}
Future<bool?> showAntConfirm({
  required BuildContext context,
  required Widget title,
  Widget? content,
  String? okLabel,
  String? cancelLabel,
  AntConfirmType type = AntConfirmType.confirm,
  bool danger = false,
  String? semanticLabel,
  AntStyle? style,
}) => _push<bool>(
  context,
  (context) => _Confirm(
    title: title,
    content: content,
    okLabel: okLabel,
    cancelLabel: cancelLabel,
    type: type,
    danger: danger,
    style: style,
  ),
  isAlert: true,
  barrierDismissible: false,
  semanticLabel: semanticLabel,
);

class _Confirm extends StatelessWidget {
  const _Confirm({
    required this.title,
    required this.content,
    required this.okLabel,
    required this.cancelLabel,
    required this.type,
    required this.danger,
    required this.style,
  });

  final Widget title;
  final Widget? content;
  final String? okLabel, cancelLabel;
  final AntConfirmType type;
  final bool danger;
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).modalStyle,
    ], const {});
    final words = RawWidgetsLocalizations.of(context);
    final ok = okLabel ?? words.okButtonLabel;
    final cancel = type == AntConfirmType.confirm
        ? cancelLabel ?? words.cancelButtonLabel
        : cancelLabel;
    void yes() => Navigator.pop(context, true);
    void no() => Navigator.pop(context, false);
    return part.isMobile
        ? _phone(context, part, ok, cancel, yes, no)
        : _panel(context, part, ok, cancel, yes, no);
  }

  Widget _panel(
    BuildContext context,
    AntPart part,
    String ok,
    String? cancel,
    VoidCallback yes,
    VoidCallback no,
  ) {
    final c = part.colors;
    final words = part.type;
    final heading = words.heading5;
    final sign = words.base.fontSize! * words.base.height!;
    return AntModal(
      width: 416,
      closable: false,
      style: style,
      actions: [
        if (cancel != null) AntButton(onPressed: no, child: Text(cancel)),
        AntButton(
          type: AntButtonType.primary,
          danger: danger,
          onPressed: yes,
          child: Text(ok),
        ),
      ],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: MediaQuery.textScalerOf(context)
                .scale(heading.fontSize! * heading.height!),
            child: AntIcon(type._sign, size: sign, color: type._tone(c).base),
          ),
          SizedBox(width: part.metrics.sm),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: part.metrics.xs,
              children: [
                Semantics(
                  header: true,
                  namesRoute: true,
                  child: DefaultTextStyle(
                    style: part.text(heading, part.ink(c.text)),
                    child: title,
                  ),
                ),
                ?content,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phone(
    BuildContext context,
    AntPart part,
    String ok,
    String? cancel,
    VoidCallback yes,
    VoidCallback no,
  ) {
    final c = part.colors;
    final face = AntFace(fill: c.container, radius: part.corners.lg);
    final more = content;
    final buttons = [
      if (cancel != null) _PhoneButton(label: cancel, onPressed: no),
      _PhoneButton(label: ok, strong: true, danger: danger, onPressed: yes),
    ];
    final stacked =
        MediaQuery.textScalerOf(context).scale(18) > 25 && buttons.length > 1;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 280,
        maxWidth: math.max(280, MediaQuery.sizeOf(context).width * 0.75),
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: IntrinsicWidth(
        child: part.surface(
          face,
          child: ClipRRect(
            borderRadius: part.cornersOf(face),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: part.padding(
                      const EdgeInsets.fromLTRB(12, 20, 12, 20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        Semantics(
                          header: true,
                          namesRoute: true,
                          child: DefaultTextStyle(
                            style: part.text(
                              part.type.heading4,
                              part.ink(c.text),
                            ),
                            textAlign: TextAlign.center,
                            child: title,
                          ),
                        ),
                        if (more != null)
                          DefaultTextStyle(
                            style: part.type.base,
                            textAlign: TextAlign.center,
                            child: more,
                          ),
                      ],
                    ),
                  ),
                ),
                AntThinLine(color: c.border),
                if (stacked)
                  for (final (i, button) in buttons.reversed.indexed) ...[
                    if (i > 0) AntThinLine(color: c.border),
                    button,
                  ]
                else
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, button) in buttons.indexed) ...[
                          if (i > 0)
                            AntThinLine(
                              color: c.border,
                              direction: Axis.vertical,
                            ),
                          Expanded(child: button),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneButton extends StatelessWidget {
  const _PhoneButton({
    required this.label,
    this.strong = false,
    this.danger = false,
    required this.onPressed,
  });

  final String label;
  final bool strong, danger;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      return part.surface(
        AntFace(
          fill: c.container,
          radius: 0,
          veil: part.isPressed ? antVeil : null,
          focusGap: -3,
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: part.type.heading4.copyWith(
              color: danger ? c.error.base : c.primary.base,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      );
    },
  );
}

/// A line half a point wide, as a phone draws between two parts of one piece.
/// Not exported.
class AntThinLine extends StatelessWidget {
  /// A line in [color].
  const AntThinLine({
    super.key,
    required this.color,
    this.direction = Axis.horizontal,
  });

  /// Its colour.
  final Color color;

  /// Along the page or down it.
  final Axis direction;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: direction == Axis.vertical ? 0.5 : null,
    height: direction == Axis.horizontal ? 0.5 : null,
    child: ColoredBox(color: color),
  );
}

/// Where the last press was, for a panel that grows from it. Not exported.
class AntPressPlace extends StatefulWidget {
  /// Watches the presses on [child].
  const AntPressPlace({super.key, required this.child});

  /// The app's pages.
  final Widget child;

  /// Where the window was pressed a moment ago; null when it was not.
  static Offset? of(BuildContext context) =>
      context.findAncestorStateOfType<_AntPressPlaceState>()?._place;

  @override
  State<AntPressPlace> createState() => _AntPressPlaceState();
}

class _AntPressPlaceState extends State<AntPressPlace> {
  // Hears from the start whether a key or a pointer came last, so that a piece
  // that opens with the focus knows whether to show it.
  late final RawFocusShown _input;

  @override
  void initState() {
    super.initState();
    _input = RawFocusShown((_) {});
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Offset? _at;
  final Stopwatch _since = Stopwatch();

  Offset? get _place => _since.elapsedMilliseconds < 100 ? _at : null;

  void _up(PointerUpEvent event) {
    _at = event.position;
    _since
      ..reset()
      ..start();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerUp: _up,
    child: widget.child,
  );
}

// A panel grows from where the window was pressed, and goes back there.
class _Zoom extends StatelessWidget {
  const _Zoom({
    required this.animation,
    required this.from,
    required this.child,
  });

  final Animation<double> animation;
  final Offset? from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final phone = AntTheme.of(context).isMobile;
    final middle = MediaQuery.sizeOf(context).center(Offset.zero);
    return AntOnTime(
      animation: animation,
      motion: phone ? antPhoneDialogMotion : antModalMotion,
      closeMotion: phone ? null : antModalExit,
      builder: (context, seconds, {required closing, child}) {
        final t = phone
            ? animation.value.clamp(0.0, 1.0)
            : closing
            ? 1 - antAt(seconds, antMid, antEaseInOutCirc)
            : antAt(seconds, antSlow, antEaseOutCirc);
        final least = phone ? 0.8 : 0.2;
        return Opacity(
          opacity: t,
          child: Transform.scale(
            scale: still ? 1 : least + (1 - least) * t,
            origin: from == null || phone ? null : from! - middle,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Opens the [AntModal] that [builder] builds over a darkened page, and gives
/// what it is closed with.
///
/// Escape and a press beside it close it, unless [barrierDismissible] is off.
///
/// ```dart
/// final shared = await showAntModal<bool>(
///   context: context,
///   builder: (context) => const ShareFilm(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showAntModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? semanticLabel,
}) => AntTheme.of(context).isMobile
    ? _raise<T>(
        context,
        builder,
        barrierDismissible: barrierDismissible,
        semanticLabel: semanticLabel,
      )
    : _push<T>(
        context,
        builder,
        isAlert: false,
        barrierDismissible: barrierDismissible,
        semanticLabel: semanticLabel,
      );

Future<T?> _raise<T>(
  BuildContext context,
  WidgetBuilder builder, {
  required bool barrierDismissible,
  required String? semanticLabel,
}) {
  final theme = AntTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: antPopupMotion,
      barrierBuilder: antMask(
        theme.colors.mask,
        motion: antPopupMotion,
        phone: true,
      ),
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.mask,
      semanticLabel: semanticLabel,
      coversNavigationBar: true,
      builder: (context, details) => antThemed(
        theme,
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

Future<T?> _push<T>(
  BuildContext context,
  WidgetBuilder builder, {
  required bool isAlert,
  required bool barrierDismissible,
  required String? semanticLabel,
}) {
  final theme = AntTheme.of(context);
  final from = AntPressPlace.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: theme.isMobile ? antPhoneDialogMotion : antModalMotion,
      closeMotion: theme.isMobile ? null : antModalExit,
      barrierBuilder: antMask(
        theme.colors.mask,
        motion: theme.isMobile ? antPhoneDialogMotion : antModalMotion,
        closeMotion: theme.isMobile ? null : antModalExit,
        phone: theme.isMobile,
      ),
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.mask,
      builder: (context, details) => antThemed(
        theme,
        _Zoom(
          animation: details.animation,
          from: from,
          child: RawAboveKeyboard(
            child: SafeArea(
              child: Builder(
                builder: (context) {
                  final height = MediaQuery.sizeOf(context).height;
                  return Padding(
                    padding: theme.isMobile
                        ? EdgeInsets.zero
                        : EdgeInsets.fromLTRB(
                            16,
                            // Less where the window is low.
                            math.min(100, height * 0.16),
                            16,
                            24,
                          ),
                    child: Align(
                      alignment: theme.isMobile
                          ? Alignment.center
                          : Alignment.topCenter,
                      child: Builder(builder: builder),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
