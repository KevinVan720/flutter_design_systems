part of '../stint_brutal.dart';

/// A title over a part of a page, in large words, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end, this.small = false});

  final String title;
  final Widget? end;

  /// Over rows it is no larger than it has to be.
  final bool small;

  static TextStyle styleOf(BuildContext context, {bool small = false}) {
    final t = context.brutalTheme.textTheme;
    return small
        ? t.title
        : context.isPhone
        ? t.headline.copyWith(fontSize: 24, height: 28 / 24)
        : t.headline;
  }

  @override
  Widget build(BuildContext context) {
    final style = styleOf(context, small: small);
    return Row(
      spacing: BrutalSpacing.medium,
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: style)),
        ),
        if (end case final end?)
          DefaultTextStyle.merge(
            style: small ? style : context.kit.text(context).quiet,
            child: end,
          ),
      ],
    );
  }
}

/// The questions that wait for Maya, on the page's one block of colour. It goes
/// with the last of them.
class _Needs extends StatelessWidget {
  const _Needs({required this.title, this.count, required this.child});

  final String title;
  final Widget? count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet, waits = context.crew.needs.isNotEmpty;
    final heading = _Heading(title, end: count);
    if (kit.cut) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BrutalSpacing.medium,
        children: [
          heading,
          if (waits) child else _Cell(child: child),
        ],
      );
    }
    final side = kit.room(context).left;
    return _Cell(
      ground: waits ? _Ground.waits : _Ground.paper,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: side,
              vertical: BrutalSpacing.regular,
            ),
            child: heading,
          ),
          if (waits)
            child
          else
            Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                0,
                side,
                BrutalSpacing.regular,
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// A card pasted among a talk's words: framed, and on the colour while it
/// [waits] for Maya.
class _Pasted extends StatelessWidget {
  const _Pasted({this.waits = false, this.padding, required this.child});

  final bool waits;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = context.brutalTheme;
    final ground = waits ? _Ground.waits : _Ground.paper;
    final theme = _On._themeOf(page, ground);
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: waits ? theme.colors.paper : page.colors.surface,
        border: page.ruleColor,
        foreground: theme.colors.foreground,
      ),
      child: _On(
        ground,
        child: _InCell(
          true,
          child: Padding(
            padding:
                padding ??
                EdgeInsets.all(
                  context.isPhone
                      ? BrutalSpacing.medium
                      : BrutalSpacing.regular,
                ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A figure's [style] in the reader's language. Chinese is not set closer: a
/// browser would cut the last stroke of a line, which stands out of it then.
TextStyle _spaced(BuildContext context, TextStyle style) =>
    context.words.language == StintLanguage.zh
    ? style.copyWith(letterSpacing: 0)
    : style;

/// A figure in its cell, as large as the cell takes.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.note});

  final String label, value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet, text = kit.text(context);
    final figure = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.name),
          const SizedBox(height: BrutalSpacing.tight),
          RawStatValue(
            fit: true,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: _spaced(context, context.brutalTheme.textTheme.display),
            ),
          ),
          if (note case final note?) Text(note, style: text.quiet),
        ],
      ),
    );
    return kit.cut
        ? _Cell(child: figure)
        : Padding(padding: kit.room(context), child: figure);
  }
}

/// The board: four columns that share their rules, and in them a piece of paper
/// for each task, with the shadow of what can be taken up. The tasks that wait
/// for Maya are on the colour.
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

  /// How narrow a column gets; enlarged, its words need more. Beside the side
  /// list all four have their place in the window.
  static double _leastOf(BuildContext context) =>
      (context.desk.beside ? 196 : 252) *
      MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final kit = context.sheet;
      final gap = kit.cut ? kit.gutter : 0.0;
      final least = _leastOf(context);
      // Where the pieces don't all fit, they go on to the window's edges.
      final over = kit.cut && box.maxWidth < 4 * least + 3 * gap
          ? kit.margin
          : 0.0;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -over,
            right: -over,
            top: 0,
            bottom: 0,
            child: _board(
              context,
              over: over,
              gap: gap,
              width: math.max(least, (box.maxWidth - 3 * gap) / 4),
            ),
          ),
        ],
      );
    },
  );

  Widget _board(
    BuildContext context, {
    required double over,
    required double gap,
    required double width,
  }) {
    final page = context.brutalTheme, cut = context.sheet.cut;
    _Ground groundOf(RawBoardColumn<Task> column) =>
        column.id == Stage.needsYou && column.items.isNotEmpty
        ? _Ground.waits
        : _Ground.paper;
    return RawBoard<Task>(
      padding: EdgeInsets.symmetric(horizontal: over),
      semanticLabel: label,
      columns: columns,
      columnWidth: width,
      columnSpacing: gap,
      itemSpacing: BrutalSpacing.medium,
      keyOf: (task) => task.id,
      labelOf: (task) => context.words.text(task.title),
      canMove: canMove,
      onMove: onMove,
      onActivate: onOpen,
      motion: page.motion.move,
      itemsPadding: const EdgeInsets.fromLTRB(
        BrutalSpacing.medium,
        BrutalSpacing.medium,
        BrutalSpacing.regular,
        BrutalSpacing.large,
      ),
      // Where the piece would be pasted.
      slotBuilder: (_) => ColoredBox(
        color: page.colors.foreground.withValues(alpha: .16),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) {
        final ground = groundOf(column.column);
        final theme = _On._themeOf(page, ground);
        final inside = _On(
          ground,
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _On(
                  // The column it would go to turns over.
                  column.isTarget ? _Ground.ink : ground,
                  child: Builder(
                    builder: (context) => ColoredBox(
                      color: context.brutalTheme.colors.paper.withValues(
                        alpha: column.isTarget ? 1 : 0,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BrutalSpacing.medium,
                          vertical: 10,
                        ),
                        child: _Heading(
                          column.column.label,
                          small: true,
                          end: Text(context.words.number(column.count)),
                        ),
                      ),
                    ),
                  ),
                ),
                const BrutalRule(),
                Expanded(child: cards),
              ],
            ),
          ),
        );
        return cut
            ? BrutalSurface(
                clipBehavior: Clip.antiAlias,
                decoration: BrutalSurfaceDecoration(
                  fill: ground == _Ground.paper
                      ? page.colors.surface
                      : theme.colors.paper,
                  border: page.ruleColor,
                  foreground: theme.colors.foreground,
                ),
                child: inside,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (column.column != columns.first)
                    const BrutalRule(vertical: true),
                  Expanded(
                    child: ColoredBox(color: theme.colors.paper, child: inside),
                  ),
                ],
              );
      },
      itemBuilder: (context, task, details) {
        final states = details.states;
        return AnimatedBrutalSurface(
          decoration: BrutalSurfaceDecoration(
            fill: page.colors.surface,
            border: page.ruleColor,
            foreground: page.colors.foreground,
            shadow: page.shadowColor,
            depth: details.isDragged ? 2.5 : null,
            travel: states.contains(WidgetState.pressed) && !details.isDragged
                ? 1
                : 0,
            focus: states.contains(WidgetState.focused)
                ? page.focusColorOn(page.colors.foreground)
                : page.colors.foreground.withValues(alpha: 0),
          ),
          child: BrutalTheme(
            data: page,
            child: _InCell(
              true,
              child: Padding(
                padding: const EdgeInsets.all(BrutalSpacing.medium),
                child: SizedBox(width: double.infinity, child: card(task)),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The hours of a few days: framed bars on one line, today's in ink.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 132,
    this.figures = false,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  /// Whether each day's hours are written over its bar.
  final bool figures;

  @override
  Widget build(BuildContext context) {
    final theme = context.brutalTheme, c = theme.colors, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale(minutes);
    final above = figures
        ? MediaQuery.textScalerOf(context).scale(18) + BrutalSpacing.tight
        : 0.0;
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: BarWords(
        words: w,
        names: names,
        minutes: minutes,
        style: text.small,
        figures: figures,
        spacing: BrutalSpacing.small,
        builder: (hours) => SizedBox(
          height:
              height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) => Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: BrutalSpacing.small,
                    children: [
                      for (final (i, minutes) in minutes.indexed)
                        Expanded(
                          child: minutes == 0
                              ? const SizedBox.shrink()
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: figures ? BrutalSpacing.tight : 0,
                                  children: [
                                    if (figures)
                                      Text(
                                        hours[i],
                                        maxLines: 1,
                                        softWrap: false,
                                        style: text.small.copyWith(
                                          color: c.foreground,
                                        ),
                                      ),
                                    SizedBox(
                                      width: double.infinity,
                                      height: math.max(
                                        theme.borderWidth,
                                        (box.maxHeight - above) *
                                            minutes /
                                            scale,
                                      ),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: i == today
                                              ? c.foreground
                                              : null,
                                          border: Border(
                                            top: _side(theme),
                                            left: _side(theme),
                                            right: _side(theme),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                    ],
                  ),
                ),
              ),
              const BrutalRule(),
              const SizedBox(height: BrutalSpacing.tight),
              Row(
                spacing: BrutalSpacing.small,
                children: [
                  for (final (i, name) in names.indexed)
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: i == today
                            ? text.small.copyWith(
                                color: c.foreground,
                                fontWeight: FontWeight.w700,
                              )
                            : text.small,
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

  static BorderSide _side(BrutalThemeData theme) =>
      BorderSide(color: theme.ruleColor, width: theme.borderWidth);
}
