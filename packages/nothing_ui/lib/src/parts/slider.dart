import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/shape.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { handle, steps, thick }

/// A slider: a thin line with a round knob on it.
///
/// With [divisions] it is a thick bar with a dot at every step and a thin
/// upright handle, between a minus and a plus that go one step each;
/// [stepButtons] leaves those two out. [NothingSlider.steps] is a row of short bars for a few values, and
/// [NothingSlider.thick] a tall pill that fills up, with an icon in it.
///
/// ```dart
/// NothingSlider(
///   value: hours,
///   max: 12,
///   divisions: 12,
///   label: '${hours.round()} h',
///   semanticLabel: 'Hours a day',
///   onChanged: (value) => setState(() => hours = value),
/// )
/// ```
///
/// {@category Inputs}
class NothingSlider extends StatelessWidget {
  /// A slider at [value], from [min] to [max].
  const NothingSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.stepButtons = true,
    this.decreaseLabel,
    this.increaseLabel,
    this.label,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max, 'min is below max'),
       _kind = _Kind.handle,
       icon = null;

  /// A row of [divisions] short bars, those up to [value] filled.
  const NothingSlider.steps({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    required int this.divisions,
    this.stepButtons = false,
    this.decreaseLabel,
    this.increaseLabel,
    this.label,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max, 'min is below max'),
       _kind = _Kind.steps,
       icon = null;

  /// A tall pill, full up to [value].
  const NothingSlider.thick({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.icon,
    this.label,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max, 'min is below max'),
       _kind = _Kind.thick,
       stepButtons = false,
       decreaseLabel = null,
       increaseLabel = null;

  final _Kind _kind;

  /// Where it stands.
  final double value;

  /// Called with each value a drag or a key asks for; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps it moves in; any value when null.
  final int? divisions;

  /// Whether a minus and a plus stand at the ends of a slider with
  /// [divisions].
  final bool stepButtons;

  /// What a screen reader calls the minus; [semanticLabel] and "−" when null.
  final String? decreaseLabel;

  /// What a screen reader calls the plus; [semanticLabel] and "+" when null.
  final String? increaseLabel;

  /// The value in words, over the knob while it moves.
  final String? label;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader says for a value; its share of the whole when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// An icon at the start of a thick slider: a sun, a speaker.
  final Widget? icon;

  /// Its look over [NothingThemeData.sliderStyle]: the filled part
  /// ([NothingStyle.backgroundColor]) and the handle or the icon
  /// ([NothingStyle.iconColor]).
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).sliderStyle];
    final slider = _slider(context, layers);
    final steps = divisions;
    if (steps == null || !stepButtons) return slider;
    final change = onChanged;
    final step = (max - min) / steps;
    // One button: a step from where the value stands, to the next place there
    // is one.
    Widget button(int way) {
      final at = (value - min) / step;
      final to = way > 0 ? (at + 0.001).floor() + 1 : (at - 0.001).ceil() - 1;
      final next = min + to.clamp(0, steps) * step;
      return _StepButton(
        way: way,
        isLast: to == 0 || to == steps,
        icon: way > 0 ? _more : _less,
        semanticLabel: way > 0
            ? increaseLabel ?? [?semanticLabel, '+'].join(' ')
            : decreaseLabel ?? [?semanticLabel, '−'].join(' '),
        onPressed: change == null || to < 0 || to > steps
            ? null
            : () {
                onChangeStart?.call(value);
                change(next);
                onChangeEnd?.call(next);
              },
      );
    }

    return Row(
      children: [
        button(-1),
        const SizedBox(width: 12),
        Expanded(child: slider),
        const SizedBox(width: 12),
        button(1),
      ],
    );
  }

  Widget _slider(BuildContext context, List<NothingStyle?> layers) {
    final shown = label;
    final thin = divisions == null;
    final desk =
        NothingTheme.of(context).textTheme.density == NothingDensity.compact;
    final (double height, Size thumb) = switch (_kind) {
      _Kind.handle when thin => (
        desk ? 28 : 44,
        Size(nothingDotSize, desk ? 28 : 44),
      ),
      _Kind.handle => (44, const Size(16, 44)),
      _Kind.steps => (40, const Size(1, 40)),
      _Kind.thick => (56, const Size(56, 56)),
    };
    return SizedBox(
      height: height,
      child: RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        thumbSize: thumb,
        trackBuilder: (context, details) {
          final part = NothingPart(context, layers, {
            ...details.states,
            if (!details.enabled) WidgetState.disabled,
          });
          return switch (_kind) {
            _Kind.handle => NothingValueTrack(
              part: part,
              fraction: details.fraction,
              inset: details.inset,
              thin: thin,
              divisions: divisions,
            ),
            _Kind.steps => _Steps(
              part: part,
              count: divisions!,
              fraction: details.fraction,
            ),
            _Kind.thick => _Thick(
              part: part,
              fraction: details.fraction,
              icon: icon,
            ),
          };
        },
        thumbBuilder: (context, details) => _kind == _Kind.handle
            ? (thin ? nothingDot : nothingKnob)(
                context,
                NothingPart(context, layers, {
                  ...details.states,
                  ...details.thumbStates,
                  if (!details.enabled) WidgetState.disabled,
                }),
              )
            : const SizedBox.shrink(),
        valueIndicatorBuilder: shown == null
            ? null
            : (context, details) => _Readout(shown),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        FlagProperty(
          'stepButtons',
          value: stepButtons,
          ifFalse: divisions == null ? null : 'no buttons',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// The minus or the plus at an end of a slider with steps.
// As wide as in a row's icon, thinner than the two of a number field.
const _less = NothingIconData('M2.8 12h18.4');
const _more = NothingIconData('M2.8 12h18.4M12 2.8v18.4');

class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.way,
    required this.isLast,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final int way;

  // Whether there is no step after the next one.
  final bool isLast;
  final NothingIconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  void _press() {
    // At the last step it goes off, and the keyboard stays with the slider.
    if (widget.isLast && _node.hasPrimaryFocus) {
      widget.way > 0 ? _node.previousFocus() : _node.nextFocus();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) => RawButton(
    focusNode: _node,
    onPressed: widget.onPressed == null ? null : _press,
    semanticLabel: widget.semanticLabel,
    builder: (context, states, _) {
      final part = NothingPart(context, const [], states);
      final size = part.isCompact ? 32.0 : 40.0;
      return NothingPressable(
        child: part.surface(
          NothingFace(fill: part.veil, radius: part.corners.control),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: NothingIcon(
                widget.icon,
                size: part.isCompact ? 20 : 24,
                color: part.iconInk(part.colors.main),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// The value over the handle.
class _Readout extends StatelessWidget {
  const _Readout(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: NothingSurface(
        face: NothingFace(
          fill: theme.colors.main,
          radius: theme.corners.control,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Text(
            words,
            style: theme.textTheme.label.copyWith(
              color: theme.colors.onMain,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// A bar that is filled from [start] to [fraction], open round the handles
/// that stand there: a slider's and a range's.
class NothingValueTrack extends StatelessWidget {
  /// A track with [fraction] of it full.
  const NothingValueTrack({
    super.key,
    required this.part,
    required this.fraction,
    this.start,
    this.inset = 0,
    this.thin = false,
    this.thickness = 16,
    this.divisions,
  });

  /// The part it belongs to.
  final NothingPart part;

  /// Where the value ends, 0 to 1.
  final double fraction;

  /// Where a range begins, 0 to 1; null for a value that begins at the start.
  final double? start;

  /// How far the ends of the travel stand from the track's ends.
  final double inset;

  /// Whether it is a line that runs on under a round knob, rather than a bar
  /// that stops beside an upright handle.
  final bool thin;

  /// How thick the bar is.
  final double thickness;

  /// A dot at every step; none when null.
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final faint = part.isDisabled ? 0.38 : 1.0;
    Color shown(Color color) => color.withValues(alpha: color.a * faint);
    final empty = c.ink.withValues(
      alpha: thin ? (c.isDark ? 0.33 : 0.29) : (c.isDark ? 0.12 : 0.18),
    );
    return Center(
      child: CustomPaint(
        size: Size(double.infinity, thin ? 2 : thickness),
        painter: _TrackPainter(
          start: start,
          end: fraction,
          inset: inset,
          gap: thin || inset == 0 ? 0 : 6,
          divisions: thin ? null : divisions,
          full: shown(part.look.backgroundColor ?? c.main),
          empty: shown(empty),
          onFull: shown(Color.alphaBlend(empty, c.card)),
          onEmpty: shown(c.main),
          focus: part.isFocused && inset > 0 && !thin ? c.ink : null,
          direction: part.direction,
        ),
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.start,
    required this.end,
    required this.inset,
    required this.gap,
    required this.divisions,
    required this.full,
    required this.empty,
    required this.onFull,
    required this.onEmpty,
    required this.focus,
    required this.direction,
  });

  final double? start;
  final double end, inset;

  // The bar stops this far from a handle's middle.
  final double gap;
  final int? divisions;
  final Color full, empty, onFull, onEmpty;
  final Color? focus;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(w, 0)
        ..scale(-1, 1);
    }
    double at(double share) => inset + (w - 2 * inset) * share;
    final paint = Paint();
    final outer = Radius.circular(h / 2), inner = Radius.circular(h / 8);
    void piece(double from, double to, Color color) {
      if (to - from < 0.5) return;
      Radius corner(bool edge) => edge ? outer : inner;
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          from,
          0,
          to,
          h,
          topLeft: corner(from <= 0),
          bottomLeft: corner(from <= 0),
          topRight: corner(to >= w),
          bottomRight: corner(to >= w),
        ).scaleRadii(),
        paint..color = color,
      );
    }

    final from = start;
    if (from != null) piece(0, at(from) - gap, empty);
    piece(from == null ? 0 : at(from) + gap, at(end) - gap, full);
    piece(at(end) + gap, w, empty);
    final steps = divisions;
    // Stops that lie close would read as a pattern, not as places to go to.
    if (steps != null && steps > 0 && (w - 2 * inset) / steps >= 24) {
      for (var i = 0; i <= steps; i++) {
        final share = i / steps;
        final x = at(share);
        if ((x - at(end)).abs() < gap + 2) continue;
        if (from != null && (x - at(from)).abs() < gap + 2) continue;
        final on = share <= end && (from == null || share >= from);
        canvas.drawCircle(
          Offset(x, h / 2),
          2,
          paint..color = on ? onFull : onEmpty,
        );
      }
    }
    if (focus case final ink?) {
      canvas.drawRRect(
        RRect.fromLTRBR(-3, -3, w + 3, h + 3, Radius.circular(h / 2 + 3)),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ink,
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.start != start ||
      old.end != end ||
      old.inset != inset ||
      old.gap != gap ||
      old.divisions != divisions ||
      old.full != full ||
      old.empty != empty ||
      old.onFull != onFull ||
      old.onEmpty != onEmpty ||
      old.focus != focus ||
      old.direction != direction;
}

/// The handle of a slider: a thin upright line, thinner while it is held. Not
/// exported.
Widget nothingKnob(BuildContext context, NothingPart part) {
  final held =
      !part.isDisabled &&
      (part.isPressed || part.states.contains(WidgetState.dragged));
  final color = part.look.iconColor ?? part.look.backgroundColor;
  return Center(
    child: AnimatedContainer(
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 120),
      width: held ? 2 : 4,
      height: 44,
      decoration: BoxDecoration(
        color: (color ?? part.colors.main).withValues(
          alpha: part.isDisabled ? 0.38 : 1,
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

/// How wide the round knob of a slider without steps is. Not exported.
const double nothingDotSize = 12;

/// The round knob of a slider without steps. Not exported.
Widget nothingDot(BuildContext context, NothingPart part) {
  final color = part.look.iconColor ?? part.look.backgroundColor;
  return Center(
    child: NothingSurface(
      face: NothingFace(
        // It hides the line under it when it is off.
        fill: part.isDisabled
            ? Color.lerp(part.colors.card, color ?? part.colors.main, 0.38)!
            : color ?? part.colors.main,
        radius: double.infinity,
        focus: part.isFocused && !part.isDisabled ? 1 : 0,
      ),
      child: const SizedBox.square(dimension: nothingDotSize),
    ),
  );
}

// Short bars side by side, the last filled one higher while it is held.
class _Steps extends StatelessWidget {
  const _Steps({
    required this.part,
    required this.count,
    required this.fraction,
  });

  final NothingPart part;
  final int count;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final on = (fraction * count).round();
    final calm = rawReduceMotionOf(context);
    final held = part.isPressed || part.states.contains(WidgetState.dragged);
    return NothingSurface(
      face: part
          .face(NothingFace(fill: c.disc.withValues(alpha: 0), radius: 8))
          .copyWith(fill: c.disc.withValues(alpha: 0)),
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(width: count > 16 ? 3 : 7),
            Expanded(
              child: AnimatedContainer(
                duration: calm
                    ? Duration.zero
                    : const Duration(milliseconds: 120),
                height: held && !calm && i == on - 1 ? 12 : 8,
                decoration: BoxDecoration(
                  color:
                      (i < on
                              ? part.look.backgroundColor ?? c.bar
                              : part.isHovered
                              ? c.rim
                              : c.dotOff)
                          .withValues(alpha: part.isDisabled ? 0.38 : 1),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// A pill that fills up; empty it is still a full disc at its start.
class _Thick extends StatelessWidget {
  const _Thick({required this.part, required this.fraction, this.icon});

  final NothingPart part;
  final double fraction;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    return NothingSurface(
      face: part
          .face(NothingFace(fill: c.disc, radius: part.corners.control))
          .copyWith(fill: c.disc),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 56 + (box.maxWidth - 56) * fraction,
              child: NothingSurface(
                face: NothingFace(
                  fill: part.look.backgroundColor ?? c.main,
                  radius: part.corners.control,
                  opacity: part.isDisabled ? 0.38 : 1,
                ),
              ),
            ),
            if (icon case final glyph?)
              PositionedDirectional(
                start: 18,
                top: 18,
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: part.look.iconColor ?? c.onMain,
                    size: 20,
                    applyTextScaling: false,
                  ),
                  child: glyph,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
