part of '../stint_civic.dart';

/// Where a part stands: on the page, or in a card, whose words keep their room
/// from its edge.
class _InCard extends InheritedWidget {
  const _InCard(this.padded, {required super.child});

  /// Whether the card keeps that room itself, or each of its rows does.
  final bool padded;

  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InCard>()?.padded;

  @override
  bool updateShouldNotify(_InCard oldWidget) => padded != oldWidget.padded;
}

/// The room a card keeps round its words.
double _inset(BuildContext context) =>
    context.isPhone ? CivicSpacing.s16 : CivicSpacing.s24;

/// A white card on the page: [child] with room round it, or [rows] to its
/// sides. What [waits] for Maya has the heavy rule of a notice at its start.
class _Card extends StatelessWidget {
  const _Card({
    this.rows = false,
    this.waits = false,
    this.padding,
    required this.child,
  });

  final bool rows, waits;
  final EdgeInsets? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final card = CivicCard(
      style: const CivicStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
      child: _InCard(
        !rows,
        child: rows
            ? child
            : StintRoom(
                padding: padding ?? EdgeInsets.all(_inset(context)),
                child: child,
              ),
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: !waits
          ? card
          : CustomPaint(
              foregroundPainter: _StartRule(
                t.action,
                Directionality.of(context),
              ),
              child: card,
            ),
    );
  }
}

class _StartRule extends CustomPainter {
  const _StartRule(this.color, this.direction);

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTWH(
      direction == TextDirection.ltr ? 0 : size.width - 6,
      0,
      6,
      size.height,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_StartRule old) =>
      color != old.color || direction != old.direction;
}

/// The fine rule between two rows.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 1, child: ColoredBox(color: context.civicTheme.rule));
}

/// Rows under each other with a rule between each two.
class _Ruled extends StatelessWidget {
  const _Ruled(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[if (i > 0) const _Rule(), row],
    ],
  );
}

/// The title of a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: CivicSpacing.s12,
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: text.title)),
        ),
        if (end case final end?)
          DefaultTextStyle.merge(style: text.quiet, child: end),
      ],
    );
  }
}

/// A part of a page: its title, and under it what it is about.
class _Section extends StatelessWidget {
  const _Section(this.title, {this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CivicSpacing.s12,
    children: [
      _Heading(title, end: end),
      child,
    ],
  );
}

/// Parts beside each other, as many to a line as there is room for, all of a
/// line as high as the highest.
class _Grid extends StatelessWidget {
  const _Grid(this.parts, {required this.across});

  final List<Widget> parts;
  final int across;

  @override
  Widget build(BuildContext context) {
    final gap = context.isPhone ? CivicSpacing.s16 : context.kit.gutter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        for (var from = 0; from < parts.length; from += across)
          if (across == 1)
            parts[from]
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  for (var i = from; i < from + across; i++)
                    Expanded(
                      child: i < parts.length
                          ? parts[i]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

/// A name and what it is, on one line: how Civic tells facts.
class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value);

  final String name;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CivicSpacing.s12,
      children: [
        Expanded(flex: 2, child: Text(name, style: text.quiet)),
        Expanded(
          flex: 3,
          child: DefaultTextStyle.merge(style: text.reading, child: value),
        ),
      ],
    );
  }
}

/// Two columns of a page's parts, under each other where the page is narrow.
class _Columns extends StatelessWidget {
  const _Columns(this.first, this.second, {this.shares = (1, 1), this.narrow});

  final List<Widget> first, second;

  /// Their order under each other; null: the first column's, then the second's.
  final List<Widget>? narrow;
  final (int, int) shares;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      Widget column(List<Widget> parts) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CivicSpacing.s32,
        children: parts,
      );
      return box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 760
          ? column(narrow ?? [...first, ...second])
          : context.kit.beside(column(first), column(second), shares: shares);
    },
  );
}

/// The board: four columns under a heavy rule each, the one of what waits for
/// Maya in the colour of an action.
class _Board extends StatelessWidget {
  const _Board({
    required this.label,
    required this.columns,
    required this.canMove,
    required this.onMove,
    required this.onOpen,
    required this.card,
  });

  final String label;
  final List<RawBoardColumn<Task>> columns;
  final bool Function(RawBoardMove<Task> move) canMove;
  final ValueChanged<RawBoardMove<Task>> onMove;
  final ValueChanged<Task> onOpen;
  final Widget Function(Task task) card;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final margin = context.kit.margins(context).left;
      // Beside the side list all four have their place in the window.
      final least =
          (context.desk.beside ? 168.0 : 256.0) *
          MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5);
      const gap = CivicSpacing.s16;
      // Where they don't all fit, they go on to the window's edges.
      final over = box.maxWidth < 4 * least + 3 * gap ? margin : 0.0;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -over,
            right: -over,
            top: 0,
            bottom: 0,
            child: CivicBoard<Task>(
              semanticLabel: label,
              padding: EdgeInsets.symmetric(horizontal: over),
              columns: columns,
              columnWidth: math.max(least, (box.maxWidth - 3 * gap) / 4),
              keyOf: (task) => task.id,
              labelOf: (task) => context.words.text(task.title),
              canMove: canMove,
              onMove: onMove,
              onActivate: onOpen,
              itemBuilder: (context, task) =>
                  _InCard(true, child: Builder(builder: (_) => card(task))),
            ),
          ),
        ],
      );
    },
  );
}

/// The hours of a few days: plain bars on one line, each with its hours
/// written over it.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 148,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale(minutes);
    final line = text.small.fontSize! * (text.small.height ?? 1.4);
    final above =
        MediaQuery.textScalerOf(context).scale(line).ceil() + CivicSpacing.s4;
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: _OneScale(
        columns: names.length,
        spacing: CivicSpacing.s8,
        words: [
          ...names,
          for (final minutes in minutes)
            if (minutes > 0) w.chartHours(minutes / 60),
        ],
        style: text.small.copyWith(fontWeight: FontWeight.w700),
        child: SizedBox(
          height:
              height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) => Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: CivicSpacing.s8,
                    children: [
                      for (final (i, minutes) in minutes.indexed)
                        Expanded(
                          child: minutes == 0
                              ? const SizedBox.shrink()
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: CivicSpacing.s4,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        w.chartHours(minutes / 60),
                                        maxLines: 1,
                                        style: text.small,
                                      ),
                                    ),
                                    SizedBox(
                                      width: double.infinity,
                                      height: math.max(
                                        2,
                                        (box.maxHeight - above) *
                                            minutes /
                                            scale,
                                      ),
                                      child: ColoredBox(
                                        color: i == today
                                            ? t.action
                                            : Color.lerp(
                                                t.action,
                                                t.background,
                                                .6,
                                              )!,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 2, child: ColoredBox(color: t.border)),
              const SizedBox(height: CivicSpacing.s4),
              Row(
                spacing: CivicSpacing.s8,
                children: [
                  for (final (i, name) in names.indexed)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name,
                          maxLines: 1,
                          style: i == today
                              ? text.small.copyWith(
                                  color: t.textPrimary,
                                  fontWeight: FontWeight.w700,
                                )
                              : text.small,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sets the [words] in [child], each in one of [columns] beside each other, in
/// one size: the reader's own, or as large as the widest of them has room for.
class _OneScale extends StatelessWidget {
  const _OneScale({
    required this.columns,
    required this.spacing,
    required this.words,
    required this.style,
    required this.child,
  });

  final int columns;
  final double spacing;
  final List<String> words;
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final media = MediaQuery.of(context);
      final room = (box.maxWidth - spacing * (columns - 1)) / columns;
      final painter = TextPainter(textDirection: Directionality.of(context));
      var widest = 0.0;
      for (final word in words) {
        painter
          ..text = TextSpan(
            text: word,
            style: DefaultTextStyle.of(context).style.merge(style),
          )
          ..layout();
        widest = math.max(widest, painter.width);
      }
      painter.dispose();
      final fits = widest * media.textScaler.scale(1) <= room;
      return MediaQuery(
        data: fits
            ? media
            : media.copyWith(textScaler: TextScaler.linear(room / widest)),
        child: child,
      );
    },
  );
}
