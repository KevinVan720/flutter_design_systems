import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a knob on a track, for a step that should never happen by
/// accident, like paying. The knob goes with the finger or the mouse and leaves
/// colour behind it. At the end it confirms; let go before, it runs back.
///
/// [onConfirm] may return a Future: a circle turns on the knob while it works,
/// then there is a check on it, or it runs back when it fails. Done stays done;
/// to start again, give it a new key.
///
/// Without sliding: press the knob, then the place at the end. With the
/// keyboard, the arrow keys and End move the knob and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// SpectrumSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class SpectrumSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const SpectrumSlideToConfirm({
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

  /// The icon on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it destroys something: it is red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [SpectrumThemeData.confirmStyle]: the knob
  /// ([SpectrumStyle.backgroundColor]), the icon on it, the words and the
  /// cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {});
    final height =
        part.px(40) +
        MediaQuery.textScalerOf(context).scale(part.line) -
        part.line;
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
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final hue = isDestructiveAction || failed ? c.negative : c.accent;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    final knob = height - 2 * _rim;
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        // In the middle, clear of the knob at both ends; words longer than that
        // take the room up to the end the knob isn't at.
        final clear = height + 4;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            _width(context, details.label, words) +
                (failed ? _signRoom(context) : 0) >
            box.maxWidth - 2 * start;
        return SpectrumSurface(
          face: part.rimmed(
            SpectrumFace(
              fill: part.isDisabled ? c.disabledFill : c.gray[100],
              line: failed ? hue[900] : null,
              radius: double.infinity,
              focus: part.isFocused,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!part.isDisabled)
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: at + height,
                    // It comes up as the knob sets off.
                    child: Opacity(
                      opacity: (details.progress * 5).clamp(0.0, 1.0),
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: hue[c.isDark ? 400 : 300],
                        ),
                      ),
                    ),
                  ),
                // The knob goes over them.
                IgnorePointer(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: !long
                          ? clear
                          : atEnd
                          ? 16
                          : start,
                      end: long && !atEnd && !armed ? 16 : clear,
                      top: 6,
                      bottom: 6,
                    ),
                    child: _Words(
                      details.label,
                      style: words,
                      sign: failed
                          ? const SpectrumIcon(SpectrumIcons.alertTriangle)
                          : null,
                    ),
                  ),
                ),
                if (armed)
                  PositionedDirectional(
                    end: _rim,
                    width: knob,
                    height: knob,
                    child: SpectrumSurface(
                      face: SpectrumFace(
                        line: c.gray[800],
                        lineWidth: 2,
                        radius: double.infinity,
                      ),
                      child: Center(
                        child: SpectrumMark(
                          SpectrumMarks.checkmark100,
                          width: part.px(10),
                          color: c.body,
                        ),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  start: _rim + at,
                  width: knob,
                  height: knob,
                  child: _knob(context, part, details, hue),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _knob(
    BuildContext context,
    SpectrumPart part,
    RawConfirmDetails details,
    SpectrumRamp hue,
  ) {
    final c = part.colors;
    final done = details.state == RawWorkState.done;
    final (rest, active) = c.strongFill(hue);
    final ink = part.iconInk(
      part.isDisabled ? c.disabled : const Color(0xFFFFFFFF),
    );
    return SpectrumSurface(
      face: SpectrumFace(
        fill: part.isDisabled
            ? c.gray[200]
            : part.look.backgroundColor ?? (part.isActive ? active : rest),
        radius: double.infinity,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: ink,
            size: part.look.iconSize ?? part.px(18),
          ),
          child: details.state == RawWorkState.working
              ? SpectrumProgressCircle(
                  dimension: part.px(16),
                  size: SpectrumSize.s,
                  staticColor: SpectrumStaticColor.white,
                  semanticLabel: '',
                )
              : AnimatedSwitcher(
                  duration: RawMotion.durationOf(
                    const RawMotion.timed(
                      duration: Duration(milliseconds: 150),
                    ),
                    mode: RawMotionScope.of(context),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(done),
                    child: done
                        ? SpectrumMark(
                            SpectrumMarks.checkmark200,
                            width: part.px(12),
                            color: ink,
                          )
                        : icon ??
                              RotatedBox(
                                quarterTurns:
                                    part.direction == TextDirection.rtl ? 2 : 0,
                                child: SpectrumMark(
                                  SpectrumMarks.arrow100,
                                  width: part.px(12),
                                  color: ink,
                                ),
                              ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a button that fills with colour from its start while it is
/// held, for a step that should never happen by accident, like deleting. Once it
/// is full it confirms. Let go before, it goes back and says to keep holding.
///
/// [onConfirm] may return a Future: a circle turns on the button while it works,
/// then there is a check on it, or it says that it failed. Done stays done; to
/// start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// SpectrumHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class SpectrumHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const SpectrumHoldToConfirm({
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

  /// Whether it destroys something: red words, and red behind them.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [SpectrumThemeData.confirmStyle]: the face, the words, the
  /// icon, the padding and the least size.
  final SpectrumStyle? style;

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
        SpectrumPressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final hue = isDestructiveAction || failed ? c.negative : c.accent;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    final sign = switch (state) {
      RawWorkState.waiting => icon,
      _ => SpectrumWorkMark(state: state, size: 16, semanticLabel: ''),
    };
    final least = part.look.minimumSize;
    return part.surface(
      SpectrumFace(
        fill: part.isDisabled
            ? c.disabledFill
            : c.gray[part.isHovered || part.isFocused ? 200 : 100],
        line: failed ? hue[900] : null,
        radius: double.infinity,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: state == RawWorkState.waiting ? 1 : 0),
        duration: RawMotion.durationOf(
          const RawMotion.timed(duration: Duration(milliseconds: 200)),
          mode: RawMotionScope.of(context),
        ),
        builder: (context, held, child) => Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: _held(details.progress * held, hue[c.isDark ? 400 : 300]),
            ),
            child!,
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? part.px(140),
            minHeight: least?.height ?? part.height,
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(
                horizontal: part.height / 2,
                vertical: (part.height - part.line) / 2,
              ),
            ),
            // As wide as the words at rest, so that a word of help in their
            // place moves nothing beside the button.
            child: Stack(
              alignment: Alignment.center,
              children: [
                Visibility.maintain(
                  visible: false,
                  child: _Words(
                    label,
                    style: words,
                    sign: icon == null ? null : const SizedBox(width: 18),
                  ),
                ),
                _Words(
                  details.label,
                  style: words,
                  sign: sign,
                  icon: part.look.iconColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The part of the button the hold has come over.
  Widget _held(double share, Color fill) {
    if (share <= 0) return const SizedBox.shrink();
    return ClipPath(
      clipper: const ShapeBorderClipper(shape: StadiumBorder()),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: share.clamp(0.0, 1.0),
          heightFactor: 1,
          child: ColoredBox(color: fill),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The room round the knob of a slide.
const double _rim = 4;

TextStyle _wordsOf(
  SpectrumPart part, {
  required bool failed,
  bool danger = false,
}) => part.text(
  spectrumWeight(part.words, 700),
  part.ink(
    part.isDisabled
        ? part.colors.disabled
        : failed || danger
        ? part.colors.negative[1000]
        : part.colors.body,
  ),
);

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(18) + 8;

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
  const _Words(this.text, {required this.style, this.sign, this.icon});

  final String text;
  final TextStyle style;
  final Widget? sign;
  final Color? icon;

  @override
  Widget build(BuildContext context) {
    final words = RawWholeLetters(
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
          data: IconThemeData(color: icon ?? style.color, size: 18),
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
