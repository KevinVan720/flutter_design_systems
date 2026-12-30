import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/relief.dart';
import '../theme/theme.dart';

/// The ground under a part: the body of the part it rests on, or the stage.
Color groundOf(BuildContext context) =>
    Relief.maybeOf(context) ?? PolariscopeTheme.of(context).colors.stage;

/// [child] as a label on relieved plastic: a [Text] with plain words gets
/// the halo; any other widget is shown in [style].
Widget relieved(
  Widget child,
  TextStyle style, {
  int? maxLines,
  TextAlign? textAlign,
}) {
  if (child is Text && child.data != null && child.textSpan == null) {
    return ReliefText(
      child.data!,
      style: style.merge(child.style),
      maxLines: child.maxLines ?? maxLines,
      textAlign: child.textAlign ?? textAlign,
      overflow:
          child.overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      softWrap: child.softWrap,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    child: child,
  );
}

/// A part's height at the usual text size: its style's `minimumSize`, else
/// [base] at the theme's density.
double heightOf(BuildContext context, RawStyleOf look, double base) =>
    look.minimumSize?.height ??
    PolariscopeTheme.of(context).density.height(base, least: 24);

/// The room above and below the words of a one-line field: 12 of its 46 at the
/// standard density, half of what the density takes off less.
double fieldRoom(PolariscopeDensity density) =>
    math.max(0, 12 - (46 - density.height(46, least: 24)) / 2);

/// How high a field of one line is: a control's height, and more where the reader's
/// letters are larger.
double oneLineField(
  BuildContext context, [
  RawStyleOf look = const RawStyleOf([], {}),
]) {
  final theme = PolariscopeTheme.of(context);
  final body = theme.textTheme.body;
  return math.max(
    heightOf(context, look, 46),
    MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) *
            (body.height ?? 22 / 15) +
        2 * fieldRoom(theme.density),
  );
}

/// A pressable part's cursor from its style [layers]; the platform's when
/// none gives one.
WidgetStateMouseCursor? cursorOf(List<RawStyle?> layers) =>
    layers.every((layer) => layer?.mouseCursor == null)
    ? null
    : WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            WidgetStateMouseCursor.clickable.resolve(states),
      );

/// The arrow of a field that opens a list: [glyph], turned [up] while the list
/// is open.
class ListArrow extends StatelessWidget {
  /// An arrow showing [glyph].
  const ListArrow(
    this.glyph, {
    super.key,
    required this.up,
    required this.enabled,
  });

  /// The arrow down.
  final RawGlyph glyph;

  /// Whether the list is open.
  final bool up;

  /// Whether the field can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return IconTheme.merge(
      data: IconThemeData(
        color: enabled ? theme.colors.inkSoft : theme.colors.annealedInk,
        size: 20,
      ),
      child: AnimatedRotation(
        turns: up ? .5 : 0,
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : theme.motion.release,
        curve: Curves.easeOutCubic,
        child: theme.glyphs.build(context, glyph),
      ),
    );
  }
}

/// A horizontal gap.
class Gap extends StatelessWidget {
  /// A gap [size] wide (or tall in a column).
  const Gap(this.size, {super.key});

  /// The gap.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// Whether [states] shows keyboard focus.
bool focusedIn(Set<WidgetState> states) => states.contains(WidgetState.focused);

/// Whether a mouse rests on the control, as [states] report it.
bool hoveredIn(Set<WidgetState> states) => states.contains(WidgetState.hovered);

/// Whether [states] is pressed.
bool pressedIn(Set<WidgetState> states) => states.contains(WidgetState.pressed);

/// Whether [states] is disabled.
bool disabledIn(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled);

/// Whether keyboard focus is inside a group (a segmented control, a tab
/// bar): the group shows focus as a whole while one of its items has it.
class FocusWithin extends StatefulWidget {
  /// Tells [builder] whether keyboard focus is inside what it builds.
  const FocusWithin({super.key, required this.builder, this.typing = false});

  /// Builds the child; `focused` is true while keyboard focus is
  /// inside it and the keyboard is in use, or while any focus is inside a
  /// field typed into ([typing]).
  final Widget Function(BuildContext context, bool focused) builder;

  /// Whether it holds a field typed into: its focus shows however it came.
  final bool typing;

  @override
  State<FocusWithin> createState() => _FocusWithinState();
}

class _FocusWithinState extends State<FocusWithin> {
  bool _has = false;
  bool _keys =
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_mode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_mode);
    super.dispose();
  }

  void _mode(FocusHighlightMode mode) {
    final keys = mode == FocusHighlightMode.traditional;
    if (keys != _keys) setState(() => _keys = keys);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) => setState(() => _has = has),
    child: widget.builder(context, _has && (_keys || widget.typing)),
  );
}

/// The width a row of [labels] needs, each in [style], plus [extra] a label.
double widestLabel(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double extra,
) {
  final scaler = MediaQuery.textScalerOf(context);
  var w = 0.0;
  for (final l in labels) {
    final p = TextPainter(
      text: TextSpan(text: l, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    w = math.max(w, p.width);
    p.dispose();
  }
  return w + extra;
}

/// Calls [then] after this frame, when [state] is still mounted and
/// [changed] says something moved on (a part tracking which item has focus).
void afterFrame(State state, bool Function() changed, VoidCallback then) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (state.mounted && changed()) then();
  });
}
