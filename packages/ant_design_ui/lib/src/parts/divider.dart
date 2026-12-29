import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Where the words of an [AntDivider] stand.
///
/// {@category Containers}
enum AntDividerAlign {
  /// Near the start.
  start,

  /// In the middle.
  center,

  /// Near the end.
  end,
}

/// A line between two things, with or without words in it.
///
/// ```dart
/// const AntDivider(child: Text('Earlier'))
/// ```
///
/// {@category Containers}
class AntDivider extends StatelessWidget {
  /// A line along the page, with [child] in it.
  const AntDivider({
    super.key,
    this.align = AntDividerAlign.center,
    this.dashed = false,
    this.plain = false,
    this.size = AntSize.large,
    this.style,
    this.child,
  }) : direction = Axis.horizontal;

  /// A short line between two words in a row.
  const AntDivider.vertical({super.key, this.dashed = false, this.style})
    : direction = Axis.vertical,
      align = AntDividerAlign.center,
      plain = false,
      size = AntSize.large,
      child = null;

  /// Along the page or down it.
  final Axis direction;

  /// Where [child] stands.
  final AntDividerAlign align;

  /// Whether the line is dashed.
  final bool dashed;

  /// Whether [child] looks like running text and not like a heading.
  final bool plain;

  /// How much room it has over and under it: 8, 16 or 24.
  final AntSize size;

  /// Its look over [AntThemeData.dividerStyle]: the line
  /// ([AntStyle.sideColor]), the words and the room round it.
  final AntStyle? style;

  /// The words in it.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).dividerStyle,
    ], const {});
    final c = part.colors;
    final phone = part.isMobile;
    final side = part.rimOr(phone ? c.border : c.split);
    final line = side.color, thick = side.width;
    if (direction == Axis.vertical) {
      final em = DefaultTextStyle.of(context).style.fontSize ?? 14;
      return Padding(
        padding: part.padding(EdgeInsets.symmetric(horizontal: phone ? 16 : 8)),
        child: SizedBox(
          width: thick,
          height: MediaQuery.textScalerOf(context).scale(em) * 0.9,
          child: CustomPaint(painter: _Line(line, dashed: dashed)),
        ),
      );
    }
    Widget rule() => SizedBox(
      height: thick,
      width: double.infinity,
      child: CustomPaint(painter: _Line(line, dashed: dashed, along: true)),
    );
    final words = child;
    final type = part.type;
    return Padding(
      padding: part.padding(
        EdgeInsets.symmetric(
          vertical: phone
              ? 16
              : switch (size) {
                  AntSize.small => part.metrics.xs,
                  AntSize.middle => part.metrics.base,
                  AntSize.large =>
                    words == null ? part.metrics.lg : part.metrics.base,
                },
        ),
      ),
      child: words == null
          ? rule()
          : _Worded(
              line: line,
              thick: thick,
              dashed: dashed,
              before: switch (align) {
                AntDividerAlign.start => phone ? 0.1 : 0.05,
                AntDividerAlign.center => 0.5,
                AntDividerAlign.end => phone ? 0.9 : 0.95,
              },
              direction: part.direction,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: phone
                      ? 16
                      : (plain ? type.base : type.large).fontSize!,
                ),
                child: DefaultTextStyle(
                  style: phone
                      ? part.text(
                          type.base.copyWith(fontSize: 14, height: antOwnLine),
                          part.ink(c.textTertiary),
                        )
                      : part.text(
                          plain
                              ? type.base
                              : type.large.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          part.ink(c.text),
                        ),
                  child: words,
                ),
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('direction', direction))
      ..add(EnumProperty<AntDividerAlign>('align', align))
      ..add(FlagProperty('dashed', value: dashed, ifTrue: 'dashed'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Line extends CustomPainter {
  const _Line(this.color, {required this.dashed, this.along = false});

  final Color color;
  final bool dashed, along;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (!dashed) return canvas.drawRect(Offset.zero & size, paint);
    // Dashes of 3 with gaps of 2, as a browser draws them.
    final length = along ? size.width : size.height;
    for (var at = 0.0; at < length; at += 5) {
      final end = at + 3 < length ? at + 3 : length;
      canvas.drawRect(
        along
            ? Rect.fromLTRB(at, 0, end, size.height)
            : Rect.fromLTRB(0, at, size.width, end),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Line old) =>
      old.color != color || old.dashed != dashed || old.along != along;
}

// Words with a line at either side: what they leave of the width is shared out,
// [before] of it to the line before them.
class _Worded extends SingleChildRenderObjectWidget {
  const _Worded({
    required this.line,
    required this.thick,
    required this.dashed,
    required this.before,
    required this.direction,
    super.child,
  });

  final Color line;
  final double thick;
  final bool dashed;
  final double before;
  final TextDirection direction;

  @override
  _RenderWorded createRenderObject(BuildContext context) => _RenderWorded(this);

  @override
  void updateRenderObject(BuildContext context, _RenderWorded box) => box
    .._own = this
    ..markNeedsLayout();
}

class _RenderWorded extends RenderShiftedBox {
  _RenderWorded(this._own) : super(null);

  _Worded _own;

  double get _start =>
      _own.direction == TextDirection.ltr ? _own.before : 1 - _own.before;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final words = child?.getDryLayout(constraints.loosen()) ?? Size.zero;
    return constraints.constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : words.width,
        words.height,
      ),
    );
  }

  @override
  void performLayout() {
    final words = child!..layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : words.size.width,
        words.size.height,
      ),
    );
    (words.parentData! as BoxParentData).offset = Offset(
      (math.max(0, size.width - words.size.width) * _start).roundToDouble(),
      (size.height - words.size.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final words = child!;
    final left = (words.parentData! as BoxParentData).offset.dx;
    final right = left + words.size.width;
    final y = ((size.height - _own.thick) / 2).roundToDouble();
    final rule = _Line(_own.line, dashed: _own.dashed, along: true);
    for (final (from, to) in [(0.0, left), (right, size.width)]) {
      if (to <= from) continue;
      context.canvas
        ..save()
        ..translate(offset.dx + from, offset.dy + y);
      rule.paint(context.canvas, Size(to - from, _own.thick));
      context.canvas.restore();
    }
    super.paint(context, offset);
  }
}
