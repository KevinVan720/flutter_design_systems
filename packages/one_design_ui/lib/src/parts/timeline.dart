import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far an [OneTimelineEntry] has come.
///
/// {@category Containers}
enum OneTimelineStatus {
  /// It is over: a tick.
  done,

  /// It goes on now.
  current,

  /// It is still to come: a grey disc.
  upcoming,

  /// It went wrong: a red disc with a cross.
  error,
}

/// One thing that happens on an [OneTimeline].
///
/// {@category Containers}
@immutable
class OneTimelineEntry {
  /// An entry that says [title].
  const OneTimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = OneTimelineStatus.done,
    this.mark,
    this.semanticStatus,
  });

  /// What happens.
  final Widget title;

  /// When.
  final Widget? time;

  /// More about it.
  final Widget? details;

  /// How far it has come.
  final OneTimelineStatus status;

  /// A mark of its own in place of [status]'s, such as an `OneWorkMark`: the
  /// line makes room for it.
  final Widget? mark;

  /// How far it has come, in words for a screen reader; null: what goes on, is
  /// still to come or went wrong is said in the app's language, and [mark]
  /// speaks for itself; empty: nothing.
  final String? semanticStatus;
}

/// What happened and what is to come, from the top down along one line.
///
/// ```dart
/// const OneTimeline(
///   entries: [
///     OneTimelineEntry(title: Text('Packed'), time: Text('09:10')),
///     OneTimelineEntry(
///       title: Text('On its way'),
///       time: Text('11:42'),
///       status: OneTimelineStatus.current,
///     ),
///     OneTimelineEntry(
///       title: Text('Delivered'),
///       status: OneTimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class OneTimeline extends StatelessWidget {
  /// A line of [entries].
  const OneTimeline({super.key, required this.entries, this.style});

  /// What happens, from the top.
  final List<OneTimelineEntry> entries;

  /// Its look over [OneThemeData.timelineStyle]: the feel and the
  /// titles' words.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, entry) in entries.indexed)
        MergeSemantics(
          child: _entry(context, entry, isLast: i == entries.length - 1),
        ),
    ],
  );

  Widget _entry(
    BuildContext context,
    OneTimelineEntry entry, {
    required bool isLast,
  }) {
    final status = entry.status;
    final part = OnePart(
      context,
      [style, OneTheme.of(context).timelineStyle],
      {
        if (status == OneTimelineStatus.current) WidgetState.selected,
        if (status == OneTimelineStatus.error) WidgetState.error,
      },
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final title = part.text(
      type.bodyStrong,
      part.ink(status == OneTimelineStatus.upcoming ? c.inkMuted : c.ink),
    );
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize!) * title.height!;
    final time = entry.time;
    final details = entry.details;
    final words = RawWidgetsLocalizations.of(context);
    final said =
        entry.semanticStatus ??
        switch (status) {
          _ when entry.mark != null => null,
          OneTimelineStatus.done => null,
          OneTimelineStatus.current => words.workStateLabel(
            RawWorkState.working,
          ),
          OneTimelineStatus.upcoming => words.workStateLabel(
            RawWorkState.waiting,
          ),
          OneTimelineStatus.error => words.workStateLabel(RawWorkState.failed),
        };
    return Semantics(
      value: said == '' ? null : said,
      child: _EntryLayout(
        rule: isLast ? null : c.rule,
        line: line,
        direction: part.direction,
        mark:
            entry.mark ??
            _mark(part, status, MediaQuery.textScalerOf(context).scale(20)),
        words: Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DefaultTextStyle(style: title, child: entry.title),
              if (time != null)
                DefaultTextStyle(
                  style: type.secondary.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  child: time,
                ),
              if (details != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: DefaultTextStyle(
                    style: type.secondary.copyWith(color: c.inkMuted),
                    child: details,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(OnePart part, OneTimelineStatus status, double size) {
    final c = part.colors;
    OneFace disc(Color fill) => OneFace(fill: fill, radius: size / 2);
    final (shown, child) = switch (status) {
      OneTimelineStatus.done => (
        disc(part.accent),
        OneIcon(
          OneIcons.check,
          size: size * 0.62,
          weight: 2.6,
          color: part.onAccent,
          applyTextScaling: false,
        ),
      ),
      OneTimelineStatus.current => (
        disc(part.accent.withValues(alpha: 0.2)),
        _Dot(color: part.accent, size: size * 0.5),
      ),
      OneTimelineStatus.upcoming => (disc(c.off), null),
      OneTimelineStatus.error => (
        disc(c.danger),
        OneIcon(
          OneIcons.close,
          size: size * 0.58,
          weight: 2.6,
          color: oneOn(c.danger),
          applyTextScaling: false,
        ),
      ),
    };
    return part.surface(
      shown,
      washes: false,
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: SizedBox.square(dimension: size),
  );
}

enum _Place { mark, words }

// A mark, the words beside it, and the line from under the mark to the next.
class _EntryLayout
    extends SlottedMultiChildRenderObjectWidget<_Place, RenderBox> {
  const _EntryLayout({
    required this.rule,
    required this.line,
    required this.direction,
    required this.mark,
    required this.words,
  });

  final Color? rule;
  // How high the first line of the words is.
  final double line;
  final TextDirection direction;
  final Widget mark, words;

  @override
  Iterable<_Place> get slots => _Place.values;

  @override
  Widget childForSlot(_Place slot) => switch (slot) {
    _Place.mark => mark,
    _Place.words => words,
  };

  @override
  _RenderEntry createRenderObject(BuildContext context) =>
      _RenderEntry(rule, line, direction);

  @override
  void updateRenderObject(BuildContext context, _RenderEntry entry) => entry
    ..rule = rule
    ..line = line
    ..direction = direction;
}

class _RenderEntry extends RenderBox
    with SlottedContainerRenderObjectMixin<_Place, RenderBox> {
  _RenderEntry(this._rule, this._line, this._direction);

  static const double _gap = 14, _air = 4;

  Color? _rule;
  set rule(Color? value) {
    if (value == _rule) return;
    _rule = value;
    markNeedsPaint();
  }

  double _line;
  set line(double value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  RenderBox get _mark => childForSlot(_Place.mark)!;
  RenderBox get _words => childForSlot(_Place.words)!;

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_Place.mark),
    ?childForSlot(_Place.words),
  ];

  // The mark and the first line of the words stand on one middle.
  ({Size size, Offset mark, Offset words}) _place(
    BoxConstraints constraints,
    ChildLayouter layout,
  ) {
    final wide = constraints.maxWidth;
    final mark = layout(_mark, BoxConstraints(maxWidth: wide));
    final room = math.max(0.0, wide - mark.width - _gap);
    final words = layout(
      _words,
      room.isFinite
          ? BoxConstraints.tightFor(width: room)
          : const BoxConstraints(),
    );
    final markTop = math.max(0.0, (_line - mark.height) / 2);
    final wordsTop = math.max(0.0, (mark.height - _line) / 2);
    final size = constraints.constrain(
      Size(
        mark.width + _gap + words.width,
        math.max(markTop + mark.height, wordsTop + words.height),
      ),
    );
    final rtl = _direction == TextDirection.rtl;
    return (
      size: size,
      mark: Offset(rtl ? size.width - mark.width : 0, markTop),
      words: Offset(
        rtl ? size.width - mark.width - _gap - words.width : mark.width + _gap,
        wordsTop,
      ),
    );
  }

  static Offset _at(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  @override
  void performLayout() {
    final placed = _place(constraints, ChildLayoutHelper.layoutChild);
    size = placed.size;
    (_mark.parentData! as BoxParentData).offset = placed.mark;
    (_words.parentData! as BoxParentData).offset = placed.words;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _mark.getMinIntrinsicWidth(double.infinity) +
      _gap +
      _words.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _mark.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _words.getMaxIntrinsicWidth(double.infinity);

  double _high(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMinIntrinsicHeight(double width) => _high(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _high(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    final mark = _at(_mark);
    if (_rule case final color?) {
      final x = mark.dx + _mark.size.width / 2;
      final from = mark.dy + _mark.size.height + _air;
      final to = size.height + mark.dy - _air;
      if (to > from) {
        context.canvas.drawRect(
          Rect.fromLTRB(x - 0.75, from, x + 0.75, to).shift(offset),
          Paint()..color = color,
        );
      }
    }
    context
      ..paintChild(_mark, offset + mark)
      ..paintChild(_words, offset + _at(_words));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_words, _mark]) {
      if (result.addWithPaintOffset(
        offset: _at(child),
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      )) {
        return true;
      }
    }
    return false;
  }
}
