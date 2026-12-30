/// A message at the top of a page, and what is shown in place of an empty list.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../primitives/words.dart';

import 'package:ui_core/ui_core.dart' show RawStyleOf;

import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import 'feedback.dart';

/// A message above what it is about, such as that the connection is lost.
///
/// It stays until you remove it. For a short message, use [showTermToast].
///
/// ```dart
/// TermBanner(
///   tone: TermTone.error,
///   message: Text('connection lost · showing the runs from 2 min ago'),
///   action: TermButton(label: Text('retry'), onPressed: retry),
/// )
/// ```
class TermBanner extends StatelessWidget {
  /// A message that says [message].
  const TermBanner({
    super.key,
    required this.message,
    this.tone = TermTone.info,
    this.title,
    this.action,
    this.style,
  });

  /// Its style, over [TermComponentThemes.banner]. `sideColor` is the colour of the bar at the start.
  ///
  /// Doesn't use `foregroundColor`.
  final TermStyle? style;

  /// What it says.
  final Widget message;

  /// What it means, which sets its colour and its character.
  final TermTone tone;

  /// A bold word before the message.
  final Widget? title;

  /// A button at its end, usually a [TermButton].
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final ink = tone.colorIn(theme);
    final own = RawStyleOf([style, theme.components.banner], const {});
    // Right to left, the title and the message each keep their own
    // direction (U+2068 to U+2069, a first-strong isolate), so a title in
    // Latin letters still stands first, next to its glyph, and not at the
    // far end of a Latin message.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    String apart(String text) => rtl ? '\u2068$text\u2069' : text;
    // Words run on as one paragraph; a widget title or message stands in
    // the line as laid out, the two a cell pair apart.
    final titleWords = title == null ? null : termTextOf(title);
    final messageWords = termTextOf(message);
    final Widget words =
        (title == null || titleWords != null) && messageWords != null
        ? Text.rich(
            TextSpan(
              children: [
                if (titleWords != null)
                  TextSpan(
                    text: '${apart(titleWords)}  ',
                    style: theme.boldStyle
                        .merge(own.textStyle)
                        .copyWith(color: ink),
                  ),
                TextSpan(text: apart(messageWords)),
              ],
            ),
          )
        : Wrap(
            spacing: cw * 2,
            children: [
              if (title != null)
                termLabel(
                  context,
                  title!,
                  style: theme.boldStyle
                      .merge(own.textStyle)
                      .copyWith(color: ink),
                ),
              termLabel(
                context,
                message,
                style: DefaultTextStyle.of(context).style,
              ),
            ],
          );
    final line = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            tone.glyphOf(context.termGlyphs),
            style: theme.boldStyle.merge(own.textStyle).copyWith(color: ink),
          ),
        ),
        SizedBox(width: cw),
        Expanded(child: words),
      ],
    );
    return termSized(
      own,
      termShaped(
        own,
        Directionality.of(context),
        Semantics(
          container: true,
          liveRegion: true,
          child: CustomPaint(
            painter: _BarPainter(
              ground:
                  own.backgroundColor ??
                  Color.alphaBlend(
                    ink.withValues(alpha: 0.12),
                    theme.background,
                  ),
              bar: own.sideColor ?? ink,
              width: cw * 0.5,
              direction: Directionality.of(context),
            ),
            child: Padding(
              padding:
                  own.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.fromSTEB(
                    cw * 2,
                    grid.lineHeight * 0.5,
                    cw,
                    grid.lineHeight * 0.5,
                  ),
              // The action ends the line while the words fit on it whole;
              // when they would wrap, they take the banner's whole width and the
              // action stands under them, at the end.
              child: action == null
                  ? line
                  : _BesideOrUnder(gap: cw, lead: line, action: action!),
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
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(EnumProperty<TermTone>('tone', tone, defaultValue: TermTone.info))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null));
  }
}

/// What is shown in place of an empty list.
///
/// ```dart
/// TermEmptyState(
///   title: Text('no runs match "mobile-gatway"'),
///   message: Text('try fewer letters, or another branch'),
///   action: TermButton(label: Text('clear search'), onPressed: clear),
/// )
/// ```
class TermEmptyState extends StatelessWidget {
  /// An empty list that says [title].
  const TermEmptyState({
    super.key,
    required this.title,
    this.message,
    this.glyph = const Text('∅'),
    this.action,
    this.style,
  });

  /// Its style, over [TermComponentThemes.emptyState]. `sideColor` is the colour of [glyph].
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius`, `corners` and `mouseCursor`.
  final TermStyle? style;

  /// What is empty.
  final Widget title;

  /// What one can do about it.
  final Widget? message;

  /// The icon before the title.
  final Widget glyph;

  /// A button below the text.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final own = RawStyleOf([style, theme.components.emptyState], const {});
    return termSized(
      own,
      Semantics(
        container: true,
        child: Padding(
          padding:
              own.padding(Directionality.of(context)) ??
              EdgeInsets.symmetric(vertical: lh),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: termLabel(
                  context,
                  glyph,
                  style: theme.boldStyle
                      .merge(own.textStyle)
                      .copyWith(color: own.sideColor ?? theme.dim),
                ),
              ),
              SizedBox(width: cw),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    termLabel(
                      context,
                      title,
                      style: theme.boldStyle
                          .merge(own.textStyle)
                          .copyWith(color: own.foregroundColor),
                    ),
                    if (message != null)
                      termLabel(
                        context,
                        message!,
                        style: theme.dimStyle.merge(own.textStyle),
                      ),
                    if (action != null) ...[SizedBox(height: lh), action!],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('glyph', glyph, defaultValue: '∅'));
  }
}

// The banner's ground, and its bar: [width] of the tone's ink down the
// start edge.
class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.ground,
    required this.bar,
    required this.width,
    required this.direction,
  });

  final Color ground;
  final Color bar;
  final double width;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final x = direction == TextDirection.ltr ? 0.0 : size.width - width;
    canvas.drawRect(
      Rect.fromLTWH(x, 0, width, size.height),
      Paint()..color = bar,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.ground != ground ||
      old.bar != bar ||
      old.width != width ||
      old.direction != direction;
}

/// Puts the button beside the text, or below it where there isn't room.
class _BesideOrUnder extends MultiChildRenderObjectWidget {
  _BesideOrUnder({
    required this.gap,
    required Widget lead,
    required Widget action,
  }) : super(children: [lead, action]);

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBesideOrUnder(gap, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBesideOrUnder renderObject,
  ) {
    renderObject
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderBesideOrUnder extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  _RenderBesideOrUnder(this._gap, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _lead => firstChild!;
  RenderBox get _action => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  /// Whether the text fits on one line beside a button that is [action] wide.
  bool _beside(double width, double action) =>
      !width.isFinite ||
      _lead.getMaxIntrinsicWidth(double.infinity) + _gap + action <= width;

  ({Size size, Offset lead, Offset action}) _arrange(
    BoxConstraints constraints,
    ChildLayouter layout,
  ) {
    final width = constraints.maxWidth;
    final action = layout(_action, BoxConstraints(maxWidth: width));
    final rtl = _textDirection == TextDirection.rtl;
    if (_beside(width, action.width)) {
      final leadWidth = width.isFinite
          ? width - _gap - action.width
          : _lead.getMaxIntrinsicWidth(double.infinity);
      final lead = layout(_lead, BoxConstraints.tightFor(width: leadWidth));
      final height = lead.height > action.height ? lead.height : action.height;
      final size = constraints.constrain(
        Size(leadWidth + _gap + action.width, height),
      );
      return (
        size: size,
        lead: Offset(
          rtl ? size.width - lead.width : 0,
          (height - lead.height) / 2,
        ),
        action: Offset(
          rtl ? 0 : size.width - action.width,
          (height - action.height) / 2,
        ),
      );
    }
    final lead = layout(_lead, BoxConstraints.tightFor(width: width));
    final size = constraints.constrain(
      Size(width, lead.height + action.height),
    );
    return (
      size: size,
      lead: Offset(rtl ? size.width - lead.width : 0, 0),
      action: Offset(rtl ? 0 : size.width - action.width, lead.height),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final laid = _arrange(constraints, ChildLayoutHelper.layoutChild);
    size = laid.size;
    (_lead.parentData! as _Slot).offset = laid.lead;
    (_action.parentData! as _Slot).offset = laid.action;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final lead = _lead.getMinIntrinsicWidth(height);
    final action = _action.getMinIntrinsicWidth(height);
    return lead > action ? lead : action;
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _lead.getMaxIntrinsicWidth(height) +
      _gap +
      _action.getMaxIntrinsicWidth(height);

  double _height(double width, double Function(RenderBox, double) of) {
    final action = _action.getMaxIntrinsicWidth(double.infinity);
    if (_beside(width, action)) {
      final lead = of(_lead, width.isFinite ? width - _gap - action : width);
      final own = of(_action, action);
      return lead > own ? lead : own;
    }
    return of(_lead, width) + of(_action, width);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
