import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'outset.dart';
import 'spin.dart';
import 'status.dart';
import 'steps.dart';

/// One thing that happens on an [AntTimeline].
///
/// {@category Data}
@immutable
class AntTimelineItem {
  /// An item that says [child].
  const AntTimelineItem({
    required this.child,
    this.label,
    this.status = AntStatus.processing,
    this.icon,
    this.loading = false,
    this.semanticLabel,
  });

  /// What happens.
  final Widget child;

  /// When: before the line.
  final Widget? label;

  /// Its ring's colour: blue, or a status's; grey for a neutral one.
  final AntStatus status;

  /// A sign in place of the ring.
  final Widget? icon;

  /// Whether it goes on now: an arc turns in place of the ring, and the line to
  /// it is dotted.
  final bool loading;

  /// What a screen reader says of its ring or sign.
  final String? semanticLabel;
}

/// What happened, from the top down along one line.
///
/// ```dart
/// const AntTimeline(
///   items: [
///     AntTimelineItem(child: Text('Script agreed')),
///     AntTimelineItem(
///       status: AntStatus.success,
///       child: Text('Filmed at the harbour'),
///     ),
///     AntTimelineItem(loading: true, child: Text('Being cut')),
///   ],
/// )
/// ```
///
/// {@category Data}
class AntTimeline extends StatelessWidget {
  /// A line of [items].
  const AntTimeline({super.key, required this.items, this.style});

  /// What happens, from the top.
  final List<AntTimelineItem> items;

  /// Its look over [AntThemeData.timelineStyle]: the words and the line
  /// ([AntStyle.sideColor]).
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).timelineStyle,
    ], const {});
    final labelled = items.any((item) => item.label != null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          MergeSemantics(child: _item(part, i, labelled: labelled)),
      ],
    );
  }

  Widget _item(AntPart part, int i, {required bool labelled}) {
    final item = items[i];
    final c = part.colors;
    final isLast = i == items.length - 1;
    final words = part.text(part.type.base, part.ink(c.text));
    final line =
        MediaQuery.textScalerOf(part.context).scale(words.fontSize!) *
        words.height!;
    final dotted = !isLast && items[i + 1].loading;
    final rail = part.look.sideColor ?? c.borderSecondary;
    final label = item.label;
    // An icon grows with the text, and its column with it.
    final grown = items.any((item) => item.icon != null || item.loading)
        ? math.max(1.0, MediaQuery.textScalerOf(part.context).scale(14) / 14)
        : 1.0;
    final phone = part.isMobile;
    final m = part.metrics;
    final side = phone ? 10.0 : m.controlHeight * 10 / 32;
    final gap = (phone ? 16.0 : m.base) - (labelled ? 1 : 0);
    // Two lines stand this far apart at least.
    final between = labelled
        ? (phone || m.base > 8 ? 22.0 : 12.0)
        : phone
        ? 26.0
        : m.controlHeight * 1.5 - words.fontSize! * words.height!;
    final own = AntRailed(
      side: side * grown,
      gap: gap * grown,
      line: line,
      railGap: item.icon != null || item.loading ? 4 : 0,
      railWidth: 2,
      direction: part.direction,
      mark: _mark(part, item),
      rail: isLast
          ? null
          : dotted
          ? CustomPaint(painter: _Dots(rail))
          : ColoredBox(color: rail),
      child: Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : between),
        child: DefaultTextStyle(style: words, child: item.child),
      ),
    );
    if (!labelled) return own;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: side / 2 + gap),
            child: label == null
                ? null
                : DefaultTextStyle(
                    style: words,
                    textAlign: TextAlign.end,
                    child: label,
                  ),
          ),
        ),
        // The line stands in the middle.
        Expanded(
          child: AntOutset(start: side / 2 * grown, child: own),
        ),
      ],
    );
  }

  Widget _mark(AntPart part, AntTimelineItem item) {
    final c = part.colors;
    final tone =
        antStatusTone(c, item.status)?.base ??
        (item.status == AntStatus.processing
            ? c.primary.base
            : Color.alphaBlend(c.textQuaternary, c.container));
    final icon = item.icon;
    final Widget mark;
    if (item.loading || icon != null) {
      mark = IconTheme.merge(
        data: IconThemeData(
          color: part.iconInk(tone),
          size: part.isMobile ? 12 : part.type.small.fontSize,
        ),
        child: icon ?? const AntLoadingIcon(),
      );
    } else {
      mark = AntSurface(
        face: AntFace(
          fill: c.container,
          line: tone,
          lineWidth: 2,
          radius: double.infinity,
        ),
        child: SizedBox.square(
          dimension: part.isMobile ? 10 : part.metrics.controlHeight * 10 / 32,
        ),
      );
    }
    final said = item.semanticLabel;
    return said == null
        ? ExcludeSemantics(child: mark)
        : Semantics(label: said, excludeSemantics: true, child: mark);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Dots extends CustomPainter {
  const _Dots(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 1.0; y < size.height; y += 4) {
      canvas.drawCircle(Offset(size.width / 2, y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}
