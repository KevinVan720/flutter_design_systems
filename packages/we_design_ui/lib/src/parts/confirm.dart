import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ring.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The least width of a button that is held.
const double _holdWidth = 184;

/// A slider that confirms an action when it is moved to the end, such as a
/// payment.
///
/// [onConfirm] can return a `Future`: the slider then shows that it works, and
/// that it is done or has failed. To use it again, give it a new key.
///
/// ```dart
/// WeSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class WeSlideToConfirm extends StatelessWidget {
  /// A slider with [label].
  const WeSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label, which says what sliding does.
  final String label;

  /// Called at the end; null disables it. It can't be used again while the
  /// `Future` runs.
  final RawConfirmCallback? onConfirm;

  /// The label while [onConfirm] runs; "Working" in the app's language when
  /// null.
  final String? workingLabel;

  /// The label when it is done; "Done" in the app's language when null.
  final String? doneLabel;

  /// The icon on the handle; an arrow when null.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// Called with the error when [onConfirm] fails; when null, Flutter reports
  /// it.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [WeThemeData.confirmStyle]. `backgroundColor` and
  /// `iconColor` are for the handle, and the height is that of `minimumSize`.
  ///
  /// Doesn't use `iconSize`, `padding` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).confirmStyle,
    ], const {});
    final height =
        (part.look.minimumSize?.height ?? part.height) +
        MediaQuery.textScalerOf(context).scale(22) -
        22;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final failed = details.state == RawWorkState.failed;
    final settled = _isSettled(details);
    final part = WePart(
      context,
      [style, WeTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final way = settled ? 1.0 : details.progress;
    final atEnd = settled || armed && way > 0.5;
    final fill = _fillOf(part, danger: isDestructiveAction);
    final onFill = _onFill(part, danger: isDestructiveAction);
    final round = part.corners.control;
    final corners = part.look.borderRadius?.resolve(part.direction);
    final face = part
        .face(WeFace(fill: c.fill, radius: round))
        .copyWith(fill: c.fill);
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * way;
        // In the middle, clear of the block and of the place it goes to; words
        // longer than that take that place's room, and the block goes over it.
        final clear = height + 4;
        final start = clear + (armed && !atEnd ? at : 0);
        final width =
            _width(context, details.label, words) +
            (failed ? _signRoom(context) : 0);
        final long = width > box.maxWidth - 2 * start;
        Widget said(Color? ink) => IgnorePointer(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: !long
                    ? clear
                    : atEnd
                    ? 20
                    : start,
                end: long && !atEnd && !armed ? 20 : clear,
                top: 8,
                bottom: 8,
              ),
              child: Center(
                heightFactor: 1,
                child: _Words(
                  details.label,
                  style: ink == null ? words : words.copyWith(color: ink),
                  sign: failed ? const WeIcon(WeIcons.error) : null,
                ),
              ),
            ),
          ),
        );
        return WeSurface(
          face: face,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!settled && !(long && !armed))
                  PositionedDirectional(
                    end: 0,
                    width: height,
                    height: height,
                    child: _goal(
                      context,
                      part,
                      armed: armed,
                      fill: fill,
                      ink: onFill,
                    ),
                  ),
                if (!settled) said(null),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: height + at,
                  child: WeSurface(
                    face: WeFace(
                      fill: fill,
                      veil: _veilOf(part),
                      radius: round,
                      corners: corners,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(
                        width: height,
                        child: Center(child: _sign(context, details, onFill)),
                      ),
                    ),
                  ),
                ),
                // Where the block has come over them, the words are light.
                if (settled)
                  said(onFill)
                else if (at > 0)
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Until(at, part.direction),
                      child: said(onFill),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // A block where the track ends, once a press on it confirms.
  Widget _goal(
    BuildContext context,
    WePart part, {
    required bool armed,
    required Color fill,
    required Color ink,
  }) => AnimatedOpacity(
    opacity: armed ? 1 : 0,
    duration: weQuick,
    child: WeSurface(
      face: WeFace(fill: fill, radius: part.corners.control),
      child: Center(child: WeIcon(WeIcons.done, size: 24, color: ink)),
    ),
  );

  Widget _sign(BuildContext context, RawConfirmDetails details, Color ink) =>
      AnimatedSwitcher(
        duration: rawReduceMotionOf(context) ? Duration.zero : weQuick,
        child: KeyedSubtree(
          key: ValueKey(
            _isSettled(details) ? details.state : RawWorkState.waiting,
          ),
          child: switch (details.state) {
            RawWorkState.working => WeRing(size: 24, color: ink),
            RawWorkState.done => WeIcon(WeIcons.done, size: 24, color: ink),
            _ => IconTheme.merge(
              data: IconThemeData(color: ink, size: 24),
              child: icon ?? const WeIcon(WeIcons.arrow),
            ),
          },
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

bool _isSettled(RawConfirmDetails details) =>
    details.state == RawWorkState.working || details.state == RawWorkState.done;

Color _fillOf(WePart part, {required bool danger}) => part.isDisabled
    ? part.colors.line
    : part.look.backgroundColor ??
          (danger ? part.colors.danger : part.colors.accent);

// What lies over that while it is held.
Color? _veilOf(WePart part) =>
    part.isDisabled || !part.states.contains(WidgetState.dragged)
    ? part.mask
    : part.colors.mask;

// What stands on that: the style's icon colour, or black or white, whichever
// reads better.
Color _onFill(WePart part, {required bool danger}) =>
    part.look.iconColor ??
    switch (part.look.backgroundColor) {
      null => danger ? const Color(0xFFFFFFFF) : part.colors.onAccent,
      final own =>
        own.computeLuminance() > 0.3
            ? const Color(0xE6000000)
            : const Color(0xFFFFFFFF),
    };

/// A button that confirms an action when it is held down for a moment, such as
/// deleting.
///
/// [onConfirm] can return a `Future`: the button then shows that it works, and
/// that it is done or has failed. To use it again, give it a new key.
///
/// ```dart
/// WeHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class WeHoldToConfirm extends StatelessWidget {
  /// A button with [label].
  const WeHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label, which says what holding does.
  final String label;

  /// Called when it was held long enough; null disables it. It can't be used
  /// again while the `Future` runs.
  final RawConfirmCallback? onConfirm;

  /// How long it must be held.
  final Duration duration;

  /// The label while [onConfirm] runs; "Working" in the app's language when
  /// null.
  final String? workingLabel;

  /// The label when it is done; "Done" in the app's language when null.
  final String? doneLabel;

  /// An icon before the label; null for none.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// Called with the error when [onConfirm] fails; when null, Flutter reports
  /// it.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [WeThemeData.confirmStyle]. `backgroundColor` and
  /// `iconColor` are for the filled part.
  ///
  /// Doesn't use `iconSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: (context, details) => WePressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final settled = _isSettled(details);
    final part = WePart(
      context,
      [style, WeTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    final onFill = _onFill(part, danger: isDestructiveAction);
    final way = settled ? 1.0 : details.progress;
    final least = part.look.minimumSize;
    Widget? sign(Color ink) => switch (state) {
      RawWorkState.waiting => icon,
      RawWorkState.working => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: WeRing(size: 20, color: ink),
      ),
      RawWorkState.done => const WeIcon(WeIcons.done),
      _ => const WeIcon(WeIcons.error),
    };
    Widget content(Color ink) => ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: least?.width ?? _holdWidth,
        minHeight: least?.height ?? part.height,
      ),
      child: Padding(
        padding: part.padding(
          const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          // As wide as the words at rest, so that a word of help in their place
          // moves nothing beside the button.
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: _Words(
                  label,
                  style: words,
                  sign: icon == null ? null : const SizedBox(width: _signSize),
                ),
              ),
              _Words(
                details.label,
                style: words.copyWith(color: ink),
                sign: sign(ink),
              ),
            ],
          ),
        ),
      ),
    );
    final face = part.face(
      WeFace(fill: c.fill, veil: part.veil, radius: part.corners.control),
    );
    return WeSurface(
      face: face.copyWith(fill: c.fill),
      child: Stack(
        children: [
          content(words.color!),
          // Where the hold has come over it, it is the main button.
          if (way > 0)
            Positioned.fill(
              child: ClipRect(
                clipper: _Until.share(way, part.direction),
                child: WeSurface(
                  face: WeFace(
                    fill: _fillOf(part, danger: isDestructiveAction),
                    radius: part.corners.control,
                    corners: part.look.borderRadius?.resolve(part.direction),
                  ),
                  child: content(onFill),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// What has been filled, from the start of the reading direction: [width] of it,
// or a share of the whole.
class _Until extends CustomClipper<Rect> {
  const _Until(this.width, this.direction) : share = null;
  const _Until.share(double this.share, this.direction) : width = 0;

  final double width;
  final double? share;
  final TextDirection direction;

  @override
  Rect getClip(Size size) {
    final wide = share == null ? width : size.width * share!.clamp(0.0, 1.0);
    return Rect.fromLTWH(
      direction == TextDirection.ltr ? 0 : size.width - wide,
      0,
      wide,
      size.height,
    );
  }

  @override
  bool shouldReclip(_Until old) =>
      width != old.width || share != old.share || direction != old.direction;
}

TextStyle _wordsOf(WePart part, {required bool failed, bool danger = false}) =>
    part.text(
      part.type.label,
      failed
          ? part.colors.danger
          : part.ink(danger ? part.colors.danger : part.colors.ink),
    );

// The sign beside the words, and what it takes of their room.
const double _signSize = 24;

double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(_signSize) + 8;

double _width(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The words after their sign, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = WeWholeWords(
      child: Text(
        text,
        textAlign: TextAlign.center,
        textWidthBasis: TextWidthBasis.longestLine,
        style: style,
      ),
    );
    return ExcludeSemantics(
      child: switch (sign) {
        null => words,
        final sign => IconTheme.merge(
          data: IconThemeData(color: style.color, size: _signSize),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              sign,
              const SizedBox(width: 8),
              Flexible(child: words),
            ],
          ),
        ),
      },
    );
  }
}
