part of '../stint_lacquer.dart';

/// A card printed like a hotel's programme: its title in the middle over a rule
/// with a lozenge, and under that lines that lead to a figure.
class _Programme extends StatelessWidget {
  const _Programme({required this.title, this.facts, required this.children});

  final String title;
  final String? facts;
  final List<Widget> children;

  /// What stays free at the sides of the lines.
  static const margin = 26.0;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    return LacquerCard(
      padding: const EdgeInsets.fromLTRB(margin, 28, margin, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: t.textTheme.title,
            ),
          ),
          if (facts case final facts?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                facts,
                textAlign: TextAlign.center,
                style: t.textTheme.secondary,
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 10, bottom: 10),
            child: Center(child: SizedBox(width: 132, child: _TitleRule())),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// A line, a lozenge, a line.
class _TitleRule extends StatelessWidget {
  const _TitleRule();

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: SizedBox(
        height: 1,
        child: ColoredBox(color: context.lacquerTheme.colors.metal),
      ),
    );
    return Row(spacing: 8, children: [line, const LacquerLozenge(), line]);
  }
}

/// Words that lead to a figure at the end of their line, by dots, as a menu does.
class _Leading extends StatelessWidget {
  const _Leading(this.words, this.figure, {this.strong = false, this.style});

  final String words, figure;
  final bool strong;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    final style =
        this.style ??
        (strong ? _name(t).copyWith(fontWeight: FontWeight.w600) : _name(t));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: CustomPaint(
            painter: _DotsPainter(
              words: words,
              style: style,
              scaler: MediaQuery.textScalerOf(context),
              direction: Directionality.of(context),
              color: t.colors.metal.withValues(alpha: .7),
            ),
            child: Text(words, style: style),
          ),
        ),
        Text(
          figure,
          style: _figure(t, strong: strong).copyWith(
            color: this.style?.color,
            height: style.height! * style.fontSize! / 15,
          ),
        ),
      ],
    );
  }
}

/// Dots from the end of the words' last line to the figure.
class _DotsPainter extends CustomPainter {
  const _DotsPainter({
    required this.words,
    required this.style,
    required this.scaler,
    required this.direction,
    required this.color,
  });

  final String words;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final text = TextPainter(
      text: TextSpan(text: words, style: style),
      textScaler: scaler,
      textDirection: direction,
    )..layout(maxWidth: size.width);
    final last = text.computeLineMetrics().last;
    text.dispose();
    final dot = Paint()..color = color;
    final rtl = direction == TextDirection.rtl;
    for (var x = size.width - 8; x > last.width + 8; x -= 6) {
      canvas.drawCircle(
        Offset(rtl ? size.width - x : x, last.baseline - 1),
        .9,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.words != words ||
      old.style != style ||
      old.scaler != scaler ||
      old.direction != direction ||
      old.color != color;
}
