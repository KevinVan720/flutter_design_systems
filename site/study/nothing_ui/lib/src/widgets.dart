part of '../stint_nothing.dart';

/// Builds with the studio's clock, each second while Maya's timer runs.
class _Ticks extends StatelessWidget {
  const _Ticks({required this.builder});

  final Widget Function(DateTime now) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    if (c.data.timer == null) return builder(c.repository.now());
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(seconds: 1)),
      initialData: c.repository.now(),
      builder: (_, now) => builder(now.data!),
    );
  }
}

/// The squares of a home screen, [across] of them in a line. A line is as high
/// as it is wide for one, or higher where large words need it.
class _Grid extends StatelessWidget {
  const _Grid({required this.across, required this.children});

  final int across;
  final List<Widget> children;

  static const gap = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = ((box.maxWidth - gap * (across - 1)) / across)
          .floorToDouble();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          for (var from = 0; from < children.length; from += across)
            StintColumns(
              minWidth: 1,
              spacing: gap,
              children: [
                for (var i = from; i < from + across; i++)
                  i < children.length
                      ? ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: across == 1 ? 0 : side,
                          ),
                          child: children[i],
                        )
                      : const SizedBox.shrink(),
              ],
            ),
        ],
      );
    },
  );
}

/// A square of the home screen: something at its head, words at its foot.
class _Square extends StatelessWidget {
  const _Square({
    required this.head,
    required this.foot,
    this.label,
    this.onPressed,
    this.tight = false,
  });

  final Widget head, foot;

  /// What a screen reader hears for all of it; its own words when null.
  final String? label;
  final VoidCallback? onPressed;

  /// With less room round what is on it, for the most that a phone's square can
  /// hold.
  final bool tight;

  @override
  Widget build(BuildContext context) => NothingCard(
    onTap: onPressed,
    semanticLabel: label,
    style: NothingStyle(
      borderRadius: WidgetStatePropertyAll(
        BorderRadius.circular(context.look.corners.dialog),
      ),
      padding: tight
          ? const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            )
          : null,
    ),
    child: ExcludeSemantics(
      excluding: label != null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tight ? 6 : 12,
        children: [head, foot],
      ),
    ),
  );
}

/// A square that stands for somebody or something: its picture, what is new or
/// how long at the other corner, its name at the foot.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.picture,
    this.corner,
    required this.title,
    this.facts,
    this.under,
    required this.label,
    required this.onPressed,
  });

  final Widget picture;
  final Widget? corner;
  final String title;
  final String? facts;
  final Widget? under;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return _Square(
      label: label,
      onPressed: onPressed,
      head: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          picture,
          Expanded(
            child: corner == null
                ? const SizedBox.shrink()
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.topEnd,
                    child: corner,
                  ),
          ),
        ],
      ),
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: text.name,
          ),
          if (facts case final facts?) ...[
            const SizedBox(height: 2),
            Text(
              facts,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.quiet,
            ),
          ],
          if (under case final under?) ...[const SizedBox(height: 12), under],
        ],
      ),
    );
  }
}

/// A small name in capitals over a figure.
class _Over extends StatelessWidget {
  const _Over(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    upperCaseFor(text, Localizations.maybeLocaleOf(context)),
    semanticsLabel: text,
    style: context.look.textTheme.caps,
  );
}

/// A share as a line of dots, and in red what is over it.
class _DotLine extends StatelessWidget {
  const _DotLine(this.share);

  final double share;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 6),
    painter: _DotLinePainter(
      share,
      on: context.colors.ink,
      off: context.colors.dotOff,
      over: context.colors.danger,
      rtl: Directionality.of(context) == TextDirection.rtl,
    ),
  );
}

class _DotLinePainter extends CustomPainter {
  const _DotLinePainter(
    this.share, {
    required this.on,
    required this.off,
    required this.over,
    required this.rtl,
  });

  final double share;
  final Color on, off, over;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = ((size.width - 6) / 11).floor() + 1;
    final step = (size.width - 6) / math.max(1, count - 1);
    // Where the plan ends, when more than it was used.
    final end = share <= 1 ? count : (count / share).round();
    final lit = share <= 1 ? (share * count).round() : count;
    for (var i = 0; i < count; i++) {
      final x = 3 + i * step;
      canvas.drawCircle(
        Offset(rtl ? size.width - x : x, size.height / 2),
        3,
        Paint()
          ..color = i >= lit
              ? off
              : i >= end
              ? over
              : on,
      );
    }
  }

  @override
  bool shouldRepaint(_DotLinePainter old) =>
      old.share != share || old.on != on || old.off != off || old.rtl != rtl;
}

/// A few days as columns of dots, a dot for each hour.
class _DayDots extends StatelessWidget {
  const _DayDots({
    this.label,
    required this.names,
    required this.said,
    required this.minutes,
    required this.today,
  });

  /// What a screen reader calls them all.
  final String? label;

  /// The days, as they are written and as they are read out.
  final List<String> names, said;
  final List<int> minutes;
  final int today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.look.textTheme, w = context.words;
    final most = math.max(6, (minutes.max / 60).ceil());
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, box) {
          // As large as its square lets them be.
          final dot = (box.maxWidth / 30).clamp(5.0, 9.0);
          return Row(
            children: [
              for (final (i, minutes) in minutes.indexed)
                Expanded(
                  child: Semantics(
                    container: true,
                    label: said[i],
                    value: w.duration(minutes),
                    excludeSemantics: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: dot,
                      children: [
                        CustomPaint(
                          size: Size(dot, (most * 2 - 1) * dot),
                          painter: _HoursPainter(
                            minutes / 60,
                            of: most,
                            on: c.ink,
                            off: c.dotOff,
                          ),
                        ),
                        Text(
                          names[i],
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: (dot < 8 ? type.caption : type.secondary)
                              .copyWith(
                                color: i == today ? c.ink : null,
                                fontWeight: i == today ? FontWeight.w500 : null,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

extension on List<int> {
  int get max => fold(0, math.max);
}

/// A column of dots, [value] of them lit from its foot; the last is as strong as
/// its share.
class _HoursPainter extends CustomPainter {
  const _HoursPainter(
    this.value, {
    required this.of,
    required this.on,
    required this.off,
  });

  final double value;
  final int of;
  final Color on, off;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = size.width;
    for (var i = 0; i < of; i++) {
      final share = value - i;
      canvas.drawCircle(
        Offset(dot / 2, size.height - dot / 2 - i * dot * 2),
        dot / 2,
        Paint()
          ..color = share <= .1
              ? off
              : share >= .95
              ? on
              : Color.lerp(off, on, share * .76)!,
      );
    }
  }

  @override
  bool shouldRepaint(_HoursPainter old) =>
      old.value != value || old.of != of || old.on != on || old.off != off;
}

/// The pictures of dots over what a page says when it has nothing to show.
abstract final class _Pictures {
  static const search = NothingDotPicture([
    '.###.',
    '#...#',
    '...#.',
    '..#..',
    '.....',
    '..#..',
  ], dot: 7);

  static const check = NothingDotPicture([
    '.......#',
    '......##',
    '#....##.',
    '##..##..',
    '.####...',
    '..##....',
  ]);

  static const folder = NothingDotPicture([
    '.###.....',
    '#...####.',
    '#.......#',
    '#.......#',
    '#.......#',
    '#.......#',
    '.#######.',
  ]);

  static const clock = NothingDotPicture([
    '...###...',
    '.##...##.',
    '.#..#..#.',
    '#...#...#',
    '#...###.#',
    '#.......#',
    '.#.....#.',
    '.##...##.',
    '...###...',
  ]);

  static const chat = NothingDotPicture([
    '.#######.',
    '#.......#',
    '#.......#',
    '#.......#',
    '.#######.',
    '..##.....',
    '..#......',
  ]);

  static const warning = NothingDotPicture([
    '#',
    '#',
    '#',
    '#',
    '.',
    '#',
  ], dot: 8);

  static const person = NothingDotPicture([
    '..###..',
    '..###..',
    '..###..',
    '.......',
    '.#####.',
    '#######',
    '#######',
  ], dot: 6);
}
