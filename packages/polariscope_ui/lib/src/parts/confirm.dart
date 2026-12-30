import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/stress.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'whole_words.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the plastic left round its knob, and the least width of a
// key that is held.
const double _track = 52, _rim = 5, _holdWidth = 170;

/// The stress before a knob at the end of its way, and under a finger that has
/// held a key long enough, in full presses.
const double _slideForce = 2.0, _holdForce = 2.4;

/// Slide to confirm: a knob printed on a bar of plastic, for a step that should
/// never happen by accident, like paying. The knob goes with the finger or the
/// mouse and presses the plastic before it together: the further it goes, the
/// more bands crowd there. At the end it confirms and the stress lets go; let go
/// before, it runs back.
///
/// [onConfirm] may return a Future: the knob shows the work, then a check, or it
/// runs back when it fails. Done stays done; to start again, give it a new key.
///
/// Without sliding: press the knob, then the place at the end of the bar. With
/// the keyboard, the arrow keys and End move the knob and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// PolariscopeSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
///
/// {@category Inputs}
class PolariscopeSlideToConfirm extends StatelessWidget {
  /// A bar that says [label] and calls [onConfirm] at its end.
  const PolariscopeSlideToConfirm({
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

  /// The words on the bar: what sliding does.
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

  /// Whether it deletes something: the knob is printed in the danger ink.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style over [PolariscopeThemeData.confirmStyle]: `backgroundColor` (the
  /// ink of its knob), `foregroundColor` and `textStyle` (its words), and its
  /// own light ([PolariscopeBands.asStyle], [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).confirmStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final height = _grown(context, _track);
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
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final off = disabledIn(details.states);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final words = _wordsOf(
      theme,
      off
          ? c.annealedInk
          : failed
          ? c.danger
          : c.ink,
    );
    final knob = height - 2 * _rim;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        final armed = details.isArmed;
        final atEnd = settled || armed && details.progress > 0.5;
        // In the middle, clear of the knob at both ends; words longer than that
        // take the room up to the end the knob isn't at.
        final clear = height + _rim;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            _width(context, details.label, words) +
                (failed ? _signRoom(context) : 0) >
            box.maxWidth - 2 * start;
        final before = math.min(at + height * 0.9, box.maxWidth - _rim);
        return TweenAnimationBuilder<double>(
          tween: Tween(end: settled ? 0 : 1),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : theme.motion.release,
          builder: (context, held, child) {
            final force = _slideForce * details.progress * held;
            // Only the knob answers a press: the track round it is not loaded.
            return IgnorePointer(
              child: Moulding(
                kind: PolariscopeSlideToConfirm,
                mould: Mould(
                  ground: off ? c.annealed : groundOf(context),
                  radius: roundEnd(theme, height / 2),
                  annealed: off,
                  loads: [
                    if (force > 0.01)
                      PolariscopeLoad(
                        Offset(
                          rtl ? box.maxWidth - before : before,
                          height / 2,
                        ),
                        force,
                        13,
                      ),
                  ],
                ),
                focused: focusedIn(details.states),
                enabled: !off,
                core: 11,
                child: child,
              ),
            );
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: !long
                        ? clear
                        : atEnd
                        ? 16
                        : start,
                    end: long && !atEnd && !armed ? 16 : clear,
                    top: 8,
                    bottom: 8,
                  ),
                  child: ExcludeSemantics(
                    child: _Words(
                      details.label,
                      relieved: settled ? 0 : details.progress,
                      style: words,
                      sign: failed
                          ? theme.glyphs.build(context, RawGlyph.error)
                          : null,
                    ),
                  ),
                ),
                if (armed)
                  PositionedDirectional(
                    end: _rim,
                    width: knob,
                    height: knob,
                    child: const _Place(),
                  ),
                PositionedDirectional(
                  start: _rim + at,
                  width: knob,
                  height: knob,
                  child: settled
                      ? MediaQuery.withNoTextScaling(
                          child: PolariscopeWorkMark(
                            state: details.state,
                            size: knob,
                            semanticLabel: '',
                          ),
                        )
                      : _Knob(
                          ink: off
                              ? c.annealedInk
                              : isDestructiveAction
                              ? c.danger
                              : c.key,
                          words: off
                              ? c.annealed
                              : isDestructiveAction
                              ? c.onDanger
                              : c.onKey,
                          keepsHue: isDestructiveAction,
                          child:
                              icon ??
                              theme.glyphs.build(context, RawGlyph.forward),
                        ),
                ),
              ],
            ),
          ),
        );
      },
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Hold to confirm: a key of plastic that is loaded further and further while it
/// is held, for a step that should never happen by accident, like deleting. The
/// bands spread from the finger until they fill the key, and its outline is drawn
/// in ink from its start as far as it has come; then it confirms. Let go before,
/// both draw back and it says to keep holding.
///
/// [onConfirm] may return a Future: the key shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// PolariscopeHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
///
/// {@category Inputs}
class PolariscopeHoldToConfirm extends StatelessWidget {
  /// A key that says [label] and calls [onConfirm] once it is full.
  const PolariscopeHoldToConfirm({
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

  /// The words on the key: what holding does.
  final String label;

  /// Called once it is full; null turns it off. While the Future it returns
  /// runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon before the words; null: none.
  final Widget? icon;

  /// Whether it deletes something: its words are in the danger ink.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style over [PolariscopeThemeData.confirmStyle]: `foregroundColor` and
  /// `textStyle` (its words), `borderRadius`, and its own light
  /// ([PolariscopeBands.asStyle], [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).confirmStyle,
  ], _build);

  Widget _build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: (context, details) => RawTapTargetPadding(
      child: _HeldKey(part: this, details: details),
    ),
  );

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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The key that is held: loaded where the finger is, or in the middle by the
// keyboard, over more and more of it.
class _HeldKey extends StatefulWidget {
  const _HeldKey({required this.part, required this.details});

  final PolariscopeHoldToConfirm part;
  final RawConfirmDetails details;

  @override
  State<_HeldKey> createState() => _HeldKeyState();
}

class _HeldKeyState extends State<_HeldKey> {
  Offset? _finger;

  Size get _size => switch (context.findRenderObject()) {
    final RenderBox box when box.hasSize => box.size,
    _ => const Size(_holdWidth, 40),
  };

  // From the finger to the end of the key further from it.
  double _far(Size size) {
    final x = (_finger ?? size.center(Offset.zero)).dx;
    return math.max(x, size.width - x);
  }

  @override
  void didUpdateWidget(_HeldKey old) {
    super.didUpdateWidget(old);
    if (widget.details.progress == 0 && !pressedIn(widget.details.states)) {
      _finger = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final part = widget.part;
    final details = widget.details;
    final state = details.state;
    final off = disabledIn(details.states);
    final failed = state == RawWorkState.failed;
    final red = part.isDestructiveAction || failed;
    final words = _wordsOf(
      theme,
      off
          ? c.annealedInk
          : red && state != RawWorkState.done
          ? c.danger
          : c.ink,
    );
    final glyph = MediaQuery.textScalerOf(context).scale(20);
    final sign = switch (state) {
      RawWorkState.waiting => part.icon,
      _ => PolariscopeWorkMark(state: state, semanticLabel: ''),
    };
    return Listener(
      onPointerDown: (event) => _finger = event.localPosition,
      onPointerMove: (event) => _finger = event.localPosition,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: state == RawWorkState.waiting ? 1 : 0),
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : theme.motion.release,
        builder: (context, held, child) {
          final share = details.progress * held;
          final size = _size;
          return Moulding(
            kind: PolariscopeHoldToConfirm,
            mould: Mould(
              ground: off ? c.annealed : groundOf(context),
              radius: theme.shapes.control,
              annealed: off,
              notch: failed,
              loads: [
                if (share > 0.01)
                  PolariscopeLoad(
                    _finger ?? size.center(Offset.zero),
                    _holdForce * share,
                    // A fingertip's field ends 1.6 cores out: over all of the
                    // key at last, and never up through the plate behind it.
                    8 + math.max(0, _far(size) / 1.6 - 8) * share,
                    tip: true,
                  ),
              ],
            ),
            pressed: pressedIn(details.states),
            focused: focusedIn(details.states),
            enabled: !off,
            child: CustomPaint(
              painter: share > 0
                  ? _Drawn(
                      share: share,
                      color: red ? c.danger : c.ink,
                      radius: theme.shapes.control,
                      direction: Directionality.of(context),
                    )
                  : null,
              child: child,
            ),
          );
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _holdWidth,
            minHeight: theme.density.height(40, least: 24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: ExcludeSemantics(
              // As wide as the words at rest, so that a word of help in their
              // place moves nothing beside the key.
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Visibility.maintain(
                    visible: false,
                    child: _Words(
                      part.label,
                      style: words,
                      sign: part.icon == null ? null : SizedBox(width: glyph),
                    ),
                  ),
                  _Words(
                    details.label,
                    relieved: state == RawWorkState.waiting
                        ? details.progress
                        : 0,
                    style: words,
                    sign: sign,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The knob: a disc of ink on the bar, the bands under it showing through.
class _Knob extends StatelessWidget {
  const _Knob({
    required this.ink,
    required this.words,
    required this.keepsHue,
    required this.child,
  });

  final Color ink;
  final Color words;
  final bool keepsHue;
  final Widget child;

  @override
  Widget build(BuildContext context) => PolariscopeSurface(
    optics: opticsOf(context),
    mould: Mould(
      ground: ink,
      radius: math.max(0, roundEnd(PolariscopeTheme.of(context)) - _rim),
      residual: 0,
      print: MouldPrint(color: ink, words: words, keepsHue: keepsHue),
    ),
    child: Center(
      child: IconTheme.merge(
        data: IconThemeData(
          color: words,
          size: MediaQuery.textScalerOf(context).scale(20),
          applyTextScaling: false,
        ),
        // Its glyph is relieved to the print, not to the plastic round the knob.
        child: Relief(ground: ink, printed: true, child: child),
      ),
    ),
  );
}

// The place at the end that confirms: the knob's own size in clear plastic with
// its edge standing out, and a check.
class _Place extends StatelessWidget {
  const _Place();

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return PolariscopeSurface(
      optics: opticsOf(context),
      mould: Mould(
        ground: groundOf(context),
        radius: math.max(0, roundEnd(theme) - _rim),
        residual: 0,
        outline: 1,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: theme.colors.ink,
            size: MediaQuery.textScalerOf(context).scale(20),
            applyTextScaling: false,
          ),
          child: theme.glyphs.build(context, RawGlyph.check),
        ),
      ),
    );
  }
}

double _grown(BuildContext context, double base) =>
    PolariscopeTheme.of(context).density.height(base, least: 32) +
    math.max(0, MediaQuery.textScalerOf(context).scale(20) - 20);

TextStyle _wordsOf(PolariscopeThemeData theme, Color ink) => theme
    .textTheme
    .label
    .copyWith(color: ink, fontVariations: const [FontVariation.weight(580)]);

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(20) + 8;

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

// The words on a bar or a key after their sign, on as many lines as large text
// takes. While the plastic round them is loaded they stand on clear plastic of one
// piece: [relieved] is how far the load has come.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign, this.relieved = 0});

  final String text;
  final TextStyle style;
  final Widget? sign;
  final double relieved;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final words = WholeWords(
      child: Text(
        text,
        textAlign: TextAlign.center,
        textWidthBasis: TextWidthBasis.longestLine,
        style: style,
      ),
    );
    final ground = groundOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: (relieved * 4).clamp(0, 1)),
      duration: rawReduceMotionOf(context) ? Duration.zero : theme.motion.press,
      builder: (context, shown, child) => CustomPaint(
        painter: shown > 0 ? _Clear(ground, shown) : null,
        child: child,
      ),
      child: switch (sign) {
        null => words,
        final sign => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme.merge(
              data: IconThemeData(color: style.color, size: 20),
              child: sign,
            ),
            const Gap(8),
            Flexible(child: words),
          ],
        ),
      },
    );
  }
}

// The clear plastic the words stand on, its edge running out softly.
class _Clear extends CustomPainter {
  const _Clear(this.ground, this.shown);

  final Color ground;
  final double shown;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTRB(-6, 0, size.width + 6, size.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(box.height / 2)),
      Paint()
        ..color = ground.withValues(alpha: 0.86 * shown)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(_Clear old) => old.ground != ground || old.shown != shown;
}

// The outline of a key drawn in ink as far as it has been held: from the middle of
// its start both ways round, to the middle of its end.
class _Drawn extends CustomPainter {
  const _Drawn({
    required this.share,
    required this.color,
    required this.radius,
    required this.direction,
  });

  final double share;
  final Color color;
  final double radius;
  final TextDirection direction;

  static const double _stroke = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(_stroke / 2);
    final r = Radius.circular(
      math.min(math.max(0, radius - _stroke / 2), box.shortestSide / 2),
    );
    final middle = box.center.dy;
    final half = Path()
      ..moveTo(box.left, middle)
      ..lineTo(box.left, box.top + r.y)
      ..arcToPoint(Offset(box.left + r.x, box.top), radius: r)
      ..lineTo(box.right - r.x, box.top)
      ..arcToPoint(Offset(box.right, box.top + r.y), radius: r)
      ..lineTo(box.right, middle);
    final way = half.computeMetrics().first;
    final drawn = way.extractPath(0, way.length * share.clamp(0, 1));
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.save();
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..drawPath(drawn, ink)
      ..translate(0, size.height)
      ..scale(1, -1)
      ..drawPath(drawn, ink)
      ..restore();
  }

  @override
  bool shouldRepaint(_Drawn old) =>
      old.share != share ||
      old.color != color ||
      old.radius != radius ||
      old.direction != direction;
}
