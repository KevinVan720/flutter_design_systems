import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/announce.dart';
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/overhang.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../link/link.dart';

/// An error in a [CivicErrorSummary].
@immutable
class CivicErrorSummaryItem {
  /// An error with [text].
  const CivicErrorSummaryItem({
    required this.text,
    required this.onPressed,
    this.url,
  });

  /// The error, in the same words as at the field.
  final String text;

  /// Called when pressed. Move the focus to the field here.
  final VoidCallback onPressed;

  /// An address for the error, such as `Uri(fragment: 'full-name')`, which
  /// makes it a link for a screen reader. A press still calls [onPressed] only.
  final Uri? url;
}

/// A box at the top of a form with all its errors, each a link to its field.
///
/// It takes the focus when it appears. To take it again each time the form is
/// sent, give [submission] a new value.
///
/// Show each error at its field too.
///
/// ```dart
/// Column(
///   children: [
///     if (errors.isNotEmpty)
///       CivicErrorSummary(
///         title: Text('There is a problem'),
///         submission: sends,
///         errors: [
///           CivicErrorSummaryItem(
///             text: 'Enter your full name',
///             onPressed: nameFocus.requestFocus,
///             url: Uri(fragment: 'full-name'),
///           ),
///         ],
///       ),
///   ],
/// )
/// ```
class CivicErrorSummary extends StatefulWidget {
  /// A summary of [errors].
  const CivicErrorSummary({
    super.key,
    required this.title,
    required this.errors,
    this.autofocus = true,
    this.submission,
    this.focusNode,
    this.style,
  });

  /// The title, such as "There is a problem".
  final Widget title;

  /// The errors, in the order of the fields.
  final List<CivicErrorSummaryItem> errors;

  /// Whether it takes the focus when it appears and when [submission] or the
  /// errors change.
  final bool autofocus;

  /// A value that is new each time the form is sent, such as a counter. When it
  /// changes, the summary takes the focus again, even with the same errors.
  final Object? submission;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [CivicThemeData.errorSummaryStyle].
  ///
  /// Doesn't use `foreground` and `iconSize`.
  final CivicStyle? style;

  @override
  State<CivicErrorSummary> createState() => _CivicErrorSummaryState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(IntProperty('errors', errors.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<Object>(
          'submission',
          submission,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicErrorSummaryState extends State<CivicErrorSummary> {
  FocusNode? _own;
  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'CivicErrorSummary'));
  bool _focused = false;
  // Whether the focus ring shows: focused, and the last input a key
  // (ui_core's RawFocusShown); a tap that focuses the summary shows none.
  bool _ring = false;
  // Made with the summary, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  late final RawFocusShown _shown;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((on) {
      if (mounted && on != _ring) setState(() => _ring = on);
    });
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _node.requestFocus();
        _announce();
        _reveal();
      });
    }
  }

  @override
  void didUpdateWidget(CivicErrorSummary old) {
    super.didUpdateWidget(old);
    final sentAgain =
        widget.submission != old.submission ||
        !listEquals(
          [for (final e in old.errors) e.text],
          [for (final e in widget.errors) e.text],
        );
    if (widget.autofocus && sentAgain) {
      // Another send with problems: the summary takes the focus again and
      // comes back into view, wherever the send was made from.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _node.requestFocus();
        _announce();
        _reveal();
      });
    }
  }

  /// Scrolls the page so that the summary is visible, to the top of the page
  /// when it fits there.
  void _reveal() {
    final box = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    if (box == null || scrollable == null) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final position = scrollable.position;
    final top = viewport.getOffsetToReveal(box, 0).offset;
    final height = box is RenderBox ? box.size.height : 0.0;
    final fromStart =
        top + height <= position.minScrollExtent + position.viewportDimension;
    if (fromStart) {
      if (position.pixels > position.minScrollExtent) {
        position.jumpTo(position.minScrollExtent);
      }
      return;
    }
    if (position.pixels <= top - CivicSpacing.s16) return;
    position.jumpTo(math.max(position.minScrollExtent, top - CivicSpacing.s16));
  }

  void _announce() {
    civicAnnounce(
      context,
      [
        ?civicTextOf(widget.title),
        for (final e in widget.errors) e.text,
      ].join('. '),
    );
  }

  @override
  void dispose() {
    _shown.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf(
      [widget.style, t.errorSummaryStyle],
      {if (_focused) WidgetState.focused},
    );
    final edge = so.sideColor ?? so.side?.color ?? t.danger;
    final frame = so.side?.width ?? CivicMetrics.bar;
    // An app's outline as given; Civic's square box without. The focus ring
    // follows it.
    final outline = civicGivesOutline(so)
        ? civicShape(
            t,
            so,
            RawCorner.none,
            side: BorderSide(color: edge, width: frame),
          )
        : null;
    final scaler = MediaQuery.textScalerOf(context);
    final grown = scaler.scale(1) - 1;
    // The links stand a little apart however tall their targets: a
    // finger's target leaves the room itself, a pointer's shorter one not.
    final line =
        scaler.scale(text.label.fontSize ?? 19) * (text.label.height ?? 1.25);
    final floor = RawTapTargets.of(context).sizeOn().height;
    final gap = math.max(
      math.max(0.0, CivicSpacing.s8 - (floor - line)),
      CivicSpacing.s12 * grown.clamp(0.0, 1.0),
    );
    // A finger's target is taller than a one-line link's words: every link
    // keeps that room round its words, a wrapped one too, so the words stand
    // evenly apart; the last link's room under them comes out of the box's
    // padding ([under]), so the box is as full under its words as over them
    // and the target is laid out whole, a tap anywhere on it landing.
    final spare = math.max(0.0, (floor - line - CivicMetrics.bar) / 2);
    final pad =
        so.padding(Directionality.of(context)) ??
        const EdgeInsets.all(CivicSpacing.s20);
    final under = math.min(spare, pad.bottom);
    final wordStyle = text.body.merge(text.label);
    final direction = Directionality.of(context);
    double wordsAt(String words, double width) {
      final painter = TextPainter(
        text: TextSpan(text: words, style: wordStyle),
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: width);
      final height = painter.height + CivicMetrics.bar;
      painter.dispose();
      return height;
    }

    return Focus(
      focusNode: _node,
      onFocusChange: (v) {
        setState(() => _focused = v);
        _shown.onFocusChange(v);
      },
      child: CivicSpringValue(
        // The box keeps its error edge with the focus; the yellow ring
        // stands outside it while the keyboard is in use (a pointer or a
        // finger that sent the page sees the box itself).
        value: _ring ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, child) => CustomPaint(
          foregroundPainter: _Ring(
            focus: focus,
            color: t.focus,
            shape: outline,
            textDirection: Directionality.of(context),
          ),
          child: child,
        ),
        child: Semantics(
          container: true,
          liveRegion: true,
          child: civicSized(
            so,
            DecoratedBox(
              decoration: switch (outline) {
                final shape? => RawShapeDecoration(
                  color: so.backgroundColor ?? t.background,
                  shape: shape,
                  shadows: so.shadows,
                ),
                null => RawBoxDecoration(
                  color: so.backgroundColor ?? t.background,
                  border: Border.all(color: edge, width: frame),
                  boxShadow: so.shadows,
                ),
              },
              child: Padding(
                padding: pad.copyWith(bottom: pad.bottom - under),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: civicText(
                        widget.title,
                        text.headingM.merge(so.textStyle),
                      ),
                    ),
                    // The title stands off its links further than they stand
                    // apart, so it reads as theirs and not as one of them.
                    const SizedBox(height: CivicSpacing.s16),
                    for (final (i, e) in widget.errors.indexed)
                      // At a large text size a link that wraps fills its tap
                      // height, so the links take room between them.
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == widget.errors.length - 1 ? 0 : gap,
                        ),
                        child: CivicOverhang(
                          // Only what the box's padding could not give.
                          bottom: i == widget.errors.length - 1
                              ? spare - under
                              : 0,
                          child: _EvenRoom(
                            room: spare,
                            words: (width) => wordsAt(e.text, width),
                            child: CivicLink(
                              onPressed: e.onPressed,
                              url: e.url,
                              textStyle: text.label.copyWith(color: t.danger),
                              child: Text(e.text),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A link with the same space around it, whether it has one line or more.
class _EvenRoom extends SingleChildRenderObjectWidget {
  const _EvenRoom({
    required this.room,
    required this.words,
    required Widget super.child,
  });

  final double room;

  /// The height of the text at a width.
  final double Function(double width) words;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEvenRoom(room, words);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderEvenRoom)
      ..room = room
      ..words = words;
  }
}

class _RenderEvenRoom extends RenderProxyBox {
  _RenderEvenRoom(this._room, this._words);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  double Function(double width) _words;
  set words(double Function(double width) value) {
    _words = value;
    markNeedsLayout();
  }

  double _padFor(double height, double width) =>
      math.max(0, _room - (height - _words(width)) / 2);

  double _pad = 0;

  @override
  void performLayout() {
    final c = child!;
    c.layout(
      constraints.loosen().copyWith(maxHeight: double.infinity),
      parentUsesSize: true,
    );
    _pad = _padFor(c.size.height, constraints.maxWidth);
    size = constraints.constrain(Size(c.size.width, c.size.height + 2 * _pad));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child!.getDryLayout(
      constraints.loosen().copyWith(maxHeight: double.infinity),
    );
    return constraints.constrain(
      Size(c.width, c.height + 2 * _padFor(c.height, constraints.maxWidth)),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final h = super.computeMinIntrinsicHeight(width);
    return h + 2 * _padFor(h, width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final h = super.computeMaxIntrinsicHeight(width);
    return h + 2 * _padFor(h, width);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final b = child!.getDistanceToActualBaseline(baseline);
    return b == null ? null : b + _pad;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.paintChild(child!, offset + Offset(0, _pad));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(0, _pad, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(0, _pad),
        position: position,
        hitTest: (result, transformed) =>
            child!.hitTest(result, position: transformed),
      );
}

/// The focus ring around the summary.
class _Ring extends CustomPainter {
  _Ring({
    required this.focus,
    required this.color,
    this.shape,
    this.textDirection,
  });

  final double focus;
  final Color color;

  // An app's outline for the box: the ring stands round it, concentric.
  final OutlinedBorder? shape;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final f = focus.clamp(0.0, 1.0);
    if (f <= 0) return;
    final w = CivicMetrics.focusRing * f;
    final out = CivicMetrics.edge * f + w / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = color;
    final direction = textDirection;
    if (shape case final outline? when direction != null) {
      canvas.drawPath(
        civicOutset(outline, out).getOuterPath(
          (Offset.zero & size).inflate(out),
          textDirection: direction,
        ),
        ring,
      );
      return;
    }
    canvas.drawRect((Offset.zero & size).inflate(out), ring);
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.focus != focus ||
      old.color != color ||
      old.shape != shape ||
      old.textDirection != textDirection;
}
