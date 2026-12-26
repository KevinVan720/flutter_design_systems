import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The category labels under a chart's plot, each centred on its own sample at any width. A label takes a second line
/// between its words, never inside one: where that doesn't hold it, every second (or third...) sample is named
/// instead. The first and the last move in from the row's edge rather than break where the others don't.
class NeumorphicAxisLabels extends StatelessWidget {
  /// Labels under a plot whose samples stand at [middle], [slot] apart.
  const NeumorphicAxisLabels({
    super.key,
    required this.labels,
    required this.middle,
    required this.slot,
    required this.style,
    this.now,
    this.nowStyle,
  });

  /// A label per sample.
  final List<String> labels;

  /// Where sample `i` stands in a row `width` wide, from its left edge.
  final double Function(double width, int i) middle;

  /// The room from one sample to the next in a row `width` wide.
  final double Function(double width) slot;

  /// The labels' text.
  final TextStyle style;

  /// The sample whose label takes [nowStyle] and always shows.
  final int? now;

  /// The text of [now]'s label; [style] when null.
  final TextStyle? nowStyle;

  TextStyle _styleOf(int i) => i == now ? nowStyle ?? style : style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final count = labels.length;
        // More than a space between words parts one label from the next.
        final air = scaler.scale(6);
        double room(int every) =>
            math.max(1, math.min(slot(width) * every - air, width));

        final painters = [
          for (final (i, label) in labels.indexed)
            TextPainter(
              text: TextSpan(text: label, style: base.merge(_styleOf(i))),
              textAlign: TextAlign.center,
              textDirection: Directionality.of(context),
              textScaler: scaler,
              textWidthBasis: TextWidthBasis.longestLine,
            )..layout(),
        ];
        // Where label [i] stands from its left edge, inside the row.
        double left(int i) {
          final words = painters[i].width;
          return (middle(width, i) - words / 2).clamp(
            0.0,
            math.max(0.0, width - words),
          );
        }

        final kept = now != null && now! >= 0 && now! < count ? now! : 0;
        bool whole(int every) {
          final own = room(every);
          int? before;
          for (var i = kept % every; i < count; i += every) {
            if (painters[i].minIntrinsicWidth > own) return false;
            painters[i].layout(maxWidth: own);
            if (painters[i].computeLineMetrics().length > 2) return false;
            if (before case final other?) {
              // Right to left the samples run from the right.
              final (a, b) = middle(width, other) < middle(width, i)
                  ? (other, i)
                  : (i, other);
              final gap = left(b) - left(a) - painters[a].width;
              if (gap < air - 0.01) return false;
            }
            before = i;
          }
          return true;
        }

        var every = 1;
        while (every < count && !whole(every)) {
          every++;
        }
        final own = room(every);
        var height = 0.0;
        final starts = <int, double>{};
        for (var i = kept % every; i < count; i += every) {
          painters[i].layout(maxWidth: own);
          height = math.max(height, painters[i].height);
          // The words stand in the middle of their box.
          starts[i] = left(i) - (own - painters[i].width) / 2;
        }
        for (final painter in painters) {
          painter.dispose();
        }
        // The width is the row's own; only the height is the labels'.
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = kept % every; i < count; i += every)
                Positioned(
                  left: starts[i],
                  top: 0,
                  width: own,
                  child: Text(
                    labels[i],
                    style: _styleOf(i),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
