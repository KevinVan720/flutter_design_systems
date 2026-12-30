import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'paint.dart';
import 'spring.dart';
import 'style_slots.dart';

/// The mark in a checkbox or a radio button.
enum CivicMark {
  /// None.
  none,

  /// A check mark.
  tick,

  /// A dash, for a checkbox that is partly checked.
  dash,

  /// A dot, for a selected radio button.
  dot,
}

/// A checkbox or a radio button with its label and help text.
class CivicOptionRow extends StatelessWidget {
  /// An option.
  const CivicOptionRow({
    super.key,
    required this.mark,
    required this.round,
    required this.onPressed,
    this.styles = const [],
    this.labelText,
    this.helperText,
    this.focusNode,
    this.autofocus = false,
    this.checked,
    this.inMutuallyExclusiveGroup = false,
    this.isError = false,
  });

  /// The mark.
  final CivicMark mark;

  /// Whether it is round, as a radio button.
  final bool round;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The styles, the first one wins. Fill, border, corners and sizes are for
  /// the box, padding for the row, and foreground and text style for the text.
  final List<CivicStyle?> styles;

  /// The label; null shows only the box.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Whether it is checked, for a screen reader; null when partly checked.
  final bool? checked;

  /// Whether only one of its group can be selected.
  final bool inMutuallyExclusiveGroup;

  /// Whether its group has an error; a screen reader says so.
  final bool isError;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    isError: isError,
    focusNode: focusNode,
    autofocus: autofocus,
    role: inMutuallyExclusiveGroup
        ? RawButtonRole.radio
        : RawButtonRole.checkbox,
    checked: checked ?? false,
    mixed: !inMutuallyExclusiveGroup && checked == null,
    semanticLabel: labelText,
    semanticHint: helperText,
    excludeSemantics: true,
    mouseCursor: onPressed == null
        ? SystemMouseCursors.basic
        : SystemMouseCursors.click,
    builder: (context, states, _) {
      final face = CivicOptionContent(
        states: states,
        mark: mark,
        round: round,
        styles: styles,
        labelText: labelText,
        helperText: helperText,
      );
      // With words beside it the row is the target; a box alone keeps the
      // least width a tap needs.
      return labelText == null
          ? RawTapTargetPadding(
              alignment: AlignmentDirectional.centerStart,
              child: face,
            )
          : face;
    },
  );
}

/// What a checkbox or a radio button shows, without the pressing.
class CivicOptionContent extends StatelessWidget {
  /// The content in [states].
  const CivicOptionContent({
    super.key,
    required this.states,
    required this.mark,
    required this.round,
    this.styles = const [],
    this.labelText,
    this.helperText,
    this.leading,
  });

  /// The states to show.
  final Set<WidgetState> states;

  /// The mark.
  final CivicMark mark;

  /// Whether it is round, as a radio button.
  final bool round;

  /// The styles, the first one wins; see [CivicOptionRow.styles].
  final List<CivicStyle?> styles;

  /// The label; null shows only the box.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// Something before the label, such as a colour or a flag.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final words = text.body;
    final line = (words.fontSize ?? 19) * (words.height ?? 1.45);
    final scaled = MediaQuery.textScalerOf(context).scale(line);
    // The first line's middle on the box's: the words drop by what is left,
    // or, at a large text size, the box by what the line has over it.
    final so = RawStyleOf(styles, states);
    // The box: an app's size and outline as given, else Civic's square (a
    // radio's circle) at the theme's choice box.
    final boxSize = civicAskedSize(so, Size.square(t.choiceBox));
    final outline = !round
        ? civicBoxOutline(t, so, boxSize.shortestSide)
        : civicGivesOutline(so)
        ? civicShape(t, so, RawCorner.none)
        : null;
    final direction = Directionality.of(context);
    final drop = math.max(0.0, (boxSize.height - scaled) / 2);
    final boxDrop = math.max(0.0, (scaled - boxSize.height) / 2);
    final label = labelText;
    final helper = helperText;
    final disabled = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused);
    // A pointer over it rings the box in the rule's grey, a press a
    // shade deeper: the box answers before it is ticked.
    final touch = disabled
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 2.0
        : states.contains(WidgetState.hovered)
        ? 1.0
        : 0.0;
    final ink =
        so.foregroundColor ?? (disabled ? t.textDisabled : t.textPrimary);
    final box = CivicSpringValue(
      value: touch,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, halo, _) => CivicSpringValue(
        value: focused ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) => CustomPaint(
          painter: _HaloPainter(
            color: halo <= 1
                ? t.rule.withValues(alpha: t.rule.a * halo.clamp(0, 1))
                : Color.lerp(t.rule, t.textSecondary, 0.35 * (halo - 1))!,
            hidden: focus,
            round: round && outline == null,
            shape: outline,
            textDirection: direction,
          ),
          child: CivicSpringValue(
            value: mark == CivicMark.none ? 0 : 1,
            role: CivicMotionRole.press,
            effects: true,
            builder: (context, on, _) => CustomPaint(
              size: boxSize,
              painter: CivicWellPainter(
                fill:
                    so.backgroundColor ??
                    (disabled ? t.disabledFill : t.background),
                stateSide: civicSignalSide(t, so),
                edgeColor:
                    so.sideColor ??
                    (disabled
                        ? t.rule
                        : so.side?.color ?? civicFieldEdgeColor(t)),
                edge: so.side?.width ?? civicFieldEdge(t),
                focus: focus,
                focusColor: t.focus,
                focusEdgeColor: t.border,
                circle: round && outline == null,
                shape: outline,
                textDirection: direction,
              ),
              foregroundPainter: _MarkPainter(
                mark: mark,
                amount: on,
                color: ink,
                direction: Directionality.of(context),
              ),
            ),
          ),
        ),
      ),
    );
    final place = _OnCard.placeOf(context);
    final card = place != null;
    // A lit row's hairlines stand aside: the row's fill spans the card while
    // a hairline starts at the words, which would print a two-toned edge.
    place?.tell(lit: !disabled && touch > 0);
    return ColoredBox(
      // On a card the whole row answers a pointer, as an app's row does.
      color: card && !disabled && touch > 0
          ? Color.lerp(t.surface, t.rule, 0.3 * (touch - 1).clamp(0.0, 1.0))!
          : const Color(0x00000000),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // The whole row is the target: never under the tap floor, however
          // small an app's box or control height.
          minHeight: math.max(
            card ? t.density.height(56) : t.controlHeight,
            RawTapTargets.of(context).sizeOn().height,
          ),
        ),
        child: Padding(
          padding:
              so.padding(direction) ??
              (card
                  ? const EdgeInsets.symmetric(
                      horizontal: CivicSpacing.s16,
                      vertical: CivicSpacing.s8,
                    )
                  : const EdgeInsets.symmetric(vertical: CivicSpacing.s4)),
          // One line stands on the middle of its row, which may be higher.
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: label == null ? 1 : null,
            heightFactor: 1,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: label == null ? MainAxisSize.min : MainAxisSize.max,
              children: [
                if (label == null)
                  box
                else
                  Padding(
                    padding: EdgeInsets.only(top: boxDrop),
                    child: box,
                  ),
                if (label != null) ...[
                  const SizedBox(width: CivicSpacing.s12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: drop),
                      child: _withLeading(
                        leading,
                        scaled,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: words
                                  .merge(so.textStyle)
                                  .copyWith(color: ink),
                            ),
                            if (helper != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: CivicSpacing.s4,
                                ),
                                child: Text(helper, style: text.caption),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [words] with [leading] before its first line.
Widget _withLeading(Widget? leading, double line, Widget words) =>
    leading == null
    ? words
    : Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: line,
            child: Center(child: leading),
          ),
          const SizedBox(width: CivicSpacing.s12),
          Expanded(child: words),
        ],
      );

/// A card with options one below the other, as on a phone.
class CivicOptionCard extends StatelessWidget {
  /// A card with [children].
  const CivicOptionCard({super.key, required this.children});

  /// The options.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return ClipPath.shape(
      shape: t.shapeScheme.corners.border(RawCorner.medium),
      child: ColoredBox(
        color: t.background,
        child: CivicCardScope(child: _CardRows(children: children)),
      ),
    );
  }
}

// Which of a card's rows are lit, so the hairlines beside them stand aside.
class _LitRows extends ChangeNotifier {
  final _lit = <int>{};
  bool _gone = false;

  void report(int index, {required bool lit}) {
    if (_gone) return;
    if (lit ? _lit.add(index) : _lit.remove(index)) notifyListeners();
  }

  // Whether the hairline over the row at [index] meets a lit row.
  bool meets(int index) => _lit.contains(index) || _lit.contains(index - 1);

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

class _CardRows extends StatefulWidget {
  const _CardRows({required this.children});

  final List<Widget> children;

  @override
  State<_CardRows> createState() => _CardRowsState();
}

class _CardRowsState extends State<_CardRows> {
  final _lit = _LitRows();

  @override
  void dispose() {
    _lit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, child) in widget.children.indexed) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: CivicSpacing.s16,
              ),
              child: SizedBox(
                height: 1,
                child: ListenableBuilder(
                  listenable: _lit,
                  builder: (context, _) => ColoredBox(
                    color: _lit.meets(i) ? const Color(0x00000000) : t.hairline,
                  ),
                ),
              ),
            ),
          _OnCard(
            key: child.key == null ? null : ValueKey<Key>(child.key!),
            rows: _lit,
            index: i,
            child: child,
          ),
        ],
      ],
    );
  }
}

/// Tells that something is already on a card, so that it doesn't get a second
/// one.
class CivicCardScope extends InheritedWidget {
  /// [child] on a card.
  const CivicCardScope({super.key, required super.child});

  /// Whether [context] is on a card.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicCardScope>() != null;

  /// Whether something at [context] needs a card of its own: in a window below
  /// [CivicLayout.expanded], when it isn't on one already.
  static bool cards(BuildContext context) =>
      CivicLayout.isApp(MediaQuery.sizeOf(context).width) && !of(context);

  @override
  bool updateShouldNotify(CivicCardScope oldWidget) => false;
}

class _OnCard extends InheritedWidget {
  const _OnCard({
    super.key,
    required this.rows,
    required this.index,
    required super.child,
  });

  // The card's lit rows, and where this row stands among them.
  final _LitRows rows;
  final int index;

  static _OnCard? placeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnCard>();

  // Tells the card, after this frame, whether the row is lit.
  void tell({required bool lit}) {
    if (rows._lit.contains(index) == lit) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => rows.report(index, lit: lit),
    );
  }

  @override
  bool updateShouldNotify(_OnCard oldWidget) =>
      rows != oldWidget.rows || index != oldWidget.index;
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.mark,
    required this.amount,
    required this.color,
    required this.direction,
  });

  final CivicMark mark;
  final double amount;
  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final a = amount.clamp(0.0, 1.0);
    if (a <= 0 || mark == CivicMark.none) return;
    final c = size.center(Offset.zero);
    // The strokes are given for a box of 40 and shrink or grow with it.
    final k = size.shortestSide / 40;
    final paint = Paint()..color = color;
    switch (mark) {
      case CivicMark.none:
        return;
      case CivicMark.dot:
        canvas.drawCircle(c, 10 * a * k, paint);
      case CivicMark.dash:
        canvas.drawRect(
          Rect.fromCenter(center: c, width: 20 * a * k, height: 5 * k),
          paint,
        );
      case CivicMark.tick:
        // A tick of two square-ended strokes, drawn in as it arrives. It
        // reads the same way in either direction (a tick is not words).
        final stroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * k
          ..strokeCap = StrokeCap.square
          ..strokeJoin = StrokeJoin.miter;
        final p0 = c + const Offset(-10, 0) * k;
        final p1 = c + const Offset(-3, 7) * k;
        final p2 = c + const Offset(11, -8) * k;
        final path = Path()..moveTo(p0.dx, p0.dy);
        final first = (p1 - p0).distance;
        final second = (p2 - p1).distance;
        final drawn = (first + second) * a;
        if (drawn <= first) {
          final q = Offset.lerp(p0, p1, drawn / first)!;
          path.lineTo(q.dx, q.dy);
        } else {
          path.lineTo(p1.dx, p1.dy);
          final q = Offset.lerp(p1, p2, (drawn - first) / second)!;
          path.lineTo(q.dx, q.dy);
        }
        canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark ||
      old.amount != amount ||
      old.color != color ||
      old.direction != direction;
}

/// The ring around a checkbox while it is hovered or pressed.
class _HaloPainter extends CustomPainter {
  _HaloPainter({
    required this.color,
    required this.hidden,
    required this.round,
    this.shape,
    this.textDirection,
  });

  final Color color;
  final double hidden;
  final bool round;

  // An app's outline for the box: the ring follows it.
  final ShapeBorder? shape;
  final TextDirection? textDirection;

  static const double _width = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final c = color.withValues(alpha: color.a * (1 - hidden.clamp(0.0, 1.0)));
    if (c.a <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..color = c;
    final ring = (Offset.zero & size).inflate(_width / 2);
    if (shape case final outline?) {
      canvas.drawPath(
        civicOutset(
          outline,
          _width / 2,
        ).getOuterPath(ring, textDirection: textDirection),
        paint,
      );
    } else if (round) {
      canvas.drawOval(ring, paint);
    } else {
      canvas.drawRect(ring, paint);
    }
  }

  @override
  bool shouldRepaint(_HaloPainter old) =>
      old.color != color ||
      old.hidden != hidden ||
      old.round != round ||
      old.shape != shape ||
      old.textDirection != textDirection;
}
