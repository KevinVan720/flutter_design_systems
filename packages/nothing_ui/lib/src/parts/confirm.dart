import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dots.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The room left round the disc of a slide, and the least width of a button that
// is held.
const double _rim = 3, _holdWidth = 160;

/// Slide to confirm: a black disc on a grey track, for a step that should never
/// happen by accident, like paying. It goes with the finger or the mouse and
/// draws out into a pill, as a thick slider does, until the track is full, and
/// there it confirms. Let go before, it runs back.
///
/// [onConfirm] may return a Future: dots run at the pill's end while it works,
/// then there is a tick, or it runs back when it fails. Done stays done; to
/// start again, give it a new key.
///
/// Without sliding: press the disc, then the one that comes at the end. With the
/// keyboard, the arrow keys and End move it and Enter confirms at the end. In a
/// right-to-left page it runs to the left.
///
/// ```dart
/// NothingSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class NothingSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const NothingSlideToConfirm({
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

  /// The words on the track: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs, it
  /// can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The sign on the disc; null: an arrow.
  final Widget? icon;

  /// Whether it destroys something: it is red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [NothingThemeData.confirmStyle]: the disc and its pill
  /// ([NothingStyle.backgroundColor]), what stands on them
  /// ([NothingStyle.iconColor]), the words on the track, the corner and the
  /// height.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).confirmStyle,
    ], const {});
    final height =
        (part.look.minimumSize?.height ?? (part.isCompact ? 48 : 56)) +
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
    final part = NothingPart(
      context,
      [style, NothingTheme.of(context).confirmStyle],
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
        .face(NothingFace(fill: c.disc, radius: round))
        .copyWith(fill: c.disc);
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * way;
        // In the middle, clear of the disc and of the place it goes to; words
        // longer than that take that place's room, and the disc goes over it.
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
                  sign: failed ? const NothingIcon(NothingIcons.error) : null,
                ),
              ),
            ),
          ),
        );
        return NothingSurface(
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
                  child: Padding(
                    padding: const EdgeInsets.all(_rim),
                    child: NothingSurface(
                      face: NothingFace(
                        fill: fill,
                        radius: round,
                        corners: corners,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: SizedBox(
                          width: height - 2 * _rim,
                          child: Center(child: _sign(context, details, onFill)),
                        ),
                      ),
                    ),
                  ),
                ),
                // Where the pill has come over them, the words are light.
                if (settled)
                  said(onFill)
                else if (at > 0)
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Until(at + _rim, part.direction),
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

  // A dot where the track ends; a disc once a press on it confirms.
  Widget _goal(
    BuildContext context,
    NothingPart part, {
    required bool armed,
    required Color fill,
    required Color ink,
  }) => Center(
    child: AnimatedSwitcher(
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 160),
      child: armed
          ? Padding(
              key: const ValueKey(true),
              padding: const EdgeInsets.all(_rim),
              child: NothingSurface(
                face: NothingFace(fill: fill, radius: part.corners.control),
                child: Center(
                  child: NothingIcon(NothingIcons.tick, size: 22, color: ink),
                ),
              ),
            )
          : SizedBox.square(
              dimension: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: part.ink(part.colors.ink),
                ),
              ),
            ),
    ),
  );

  Widget _sign(BuildContext context, RawConfirmDetails details, Color ink) =>
      AnimatedSwitcher(
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        child: KeyedSubtree(
          key: ValueKey(
            _isSettled(details) ? details.state : RawWorkState.waiting,
          ),
          child: switch (details.state) {
            RawWorkState.working => NothingDotsAtWork(color: ink),
            RawWorkState.done => NothingIcon(
              NothingIcons.tick,
              size: 22,
              color: ink,
            ),
            _ => IconTheme.merge(
              data: IconThemeData(color: ink, size: 24),
              child: icon ?? const NothingIcon(NothingIcons.forward),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

bool _isSettled(RawConfirmDetails details) =>
    details.state == RawWorkState.working || details.state == RawWorkState.done;

// Full while it is held, a shade off under a pointer.
Color _fillOf(NothingPart part, {required bool danger}) {
  final own =
      part.look.backgroundColor ?? (danger ? part.danger : part.colors.main);
  return part.isPressed || part.states.contains(WidgetState.dragged)
      ? own
      : part.overSolid(own);
}

// What stands on that: the style's icon colour, or black or white, whichever
// reads better.
Color _onFill(NothingPart part, {required bool danger}) =>
    part.look.iconColor ??
    switch (part.look.backgroundColor) {
      null => danger ? const Color(0xFFFFFFFF) : part.colors.onMain,
      final own =>
        own.computeLuminance() > 0.3
            ? const Color(0xFF1C1C1C)
            : const Color(0xFFFFFFFF),
    };

/// Hold to confirm: a button with an edge that fills from its start while it is
/// held, for a step that should never happen by accident, like deleting. Once it
/// is full it confirms. Let go before, it goes back and says to keep holding.
///
/// [onConfirm] may return a Future: dots run beside the words while it works,
/// then there is a tick, or it says that it failed. Done stays done; to start
/// again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// NothingHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class NothingHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const NothingHoldToConfirm({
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

  /// The words on the button: what holding does.
  final String label;

  /// Called at the end of [duration]; null turns it off. While the Future it
  /// returns runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// An icon before the words.
  final Widget? icon;

  /// Whether it destroys something: it is red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [NothingThemeData.confirmStyle]: what it fills with
  /// ([NothingStyle.backgroundColor]) and what stands on that
  /// ([NothingStyle.iconColor]), the edge, the words, the corner, the padding
  /// and the least size.
  final NothingStyle? style;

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
    builder: (context, details) =>
        NothingPressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final settled = _isSettled(details);
    final part = NothingPart(
      context,
      [style, NothingTheme.of(context).confirmStyle],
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
        child: NothingDotsAtWork(dot: 3.6, gap: 2.6, color: ink),
      ),
      RawWorkState.done => const NothingIcon(NothingIcons.tick),
      _ => const NothingIcon(NothingIcons.error),
    };
    Widget content(Color ink) => ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: least?.width ?? _holdWidth,
        minHeight: least?.height ?? part.wideHeight,
      ),
      child: Padding(
        padding: part.padding(
          const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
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
      NothingFace(fill: part.veil, line: c.rim, radius: part.corners.control),
    );
    return NothingShrink(
      pressed: part.isPressed && !part.isDisabled,
      to: 0.97,
      child: NothingSurface(
        face: face.copyWith(fill: part.veil),
        child: Stack(
          children: [
            content(words.color!),
            // Where the hold has come over it, it is a main button.
            if (way > 0)
              Positioned.fill(
                child: ClipRect(
                  clipper: _Until.share(way, part.direction),
                  child: NothingSurface(
                    face: NothingFace(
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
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

TextStyle _wordsOf(
  NothingPart part, {
  required bool failed,
  bool danger = false,
}) => part.text(
  part.type.label.copyWith(
    fontSize: part.type.label.fontSize! + (part.isCompact ? 0.5 : 1.4),
  ),
  failed
      ? part.dangerText
      : part.ink(danger ? part.dangerText : part.colors.ink),
);

// The sign beside the words, and what it takes of their room.
const double _signSize = 20;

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
    final words = NothingWholeWords(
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
