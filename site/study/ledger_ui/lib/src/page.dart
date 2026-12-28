part of '../stint_ledger.dart';

/// A page of the book on Ledger's paper. On a phone its name stands in the row of
/// its buttons over it; beside the contents its head is the page's first line.
/// In a wide window it keeps to the middle of its room.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.folded = false,
    this.turns = false,
    this.talk = false,
    this.footer,
    required this.body,
  });

  final String title;

  /// What is said of it in small letters.
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The views of the page, under its head.
  final Widget? views;
  final bool scroll;

  /// Whether its body is two pages that face each other: its views then keep to
  /// the first.
  final bool folded;

  /// Whether another of its [views] lies on two pages: the views stay where they
  /// are there.
  final bool turns;

  /// Whether it is a talk: what can be done with it stands beside its name, also
  /// where another page faces it.
  final bool talk;
  final Widget? footer;
  final Widget body;

  /// The most a page takes, or two that face each other.
  static const measure = 1192.0;

  /// What it leaves free at its sides.
  static double sideOf(BuildContext context) =>
      switch (MediaQuery.sizeOf(context).width) {
        < 600 => LedgerSpacing.s24,
        < 1024 => 36,
        _ => LedgerSpacing.s48,
      };

  @override
  Widget build(BuildContext context) {
    // The switch between the views stays the one it is where one of them scrolls
    // with its head and the other under it, so that its mark goes from name to name.
    final views = this.views == null
        ? null
        : KeyedSubtree(key: GlobalObjectKey(context), child: this.views!);
    final facing = _Folds.of(context);
    if (facing != null) return _spread(context, facing, views);
    final phone = context.isPhone;
    return LayoutBuilder(
      builder: (context, box) {
        // A chat with nothing beside it is one column, its head too.
        final alone = PageColumn.widthOf(context) != null;
        final side = math.max(
          sideOf(context),
          ((box.maxWidth - (alone ? context.kit.talkWidth : measure)) / 2)
              .floorToDouble(),
        );
        final margins = EdgeInsets.symmetric(horizontal: side);
        final foot = footer == null
            ? MediaQuery.paddingOf(context).bottom
            : 0.0;
        final head = phone
            ? null
            : _Head(title: title, facts: facts, back: back, acts: acts);
        final over = [
          if (head != null)
            Padding(
              padding: margins.copyWith(
                top: 36,
                bottom: views == null ? 24 : 8,
              ),
              child: head,
            ),
          if (views case final views?)
            Padding(
              padding: margins.copyWith(bottom: phone ? 0 : 20),
              child: folded || turns
                  ? _Facing.onFirst(
                      views,
                      line: folded ? null : context.ledgerTheme.hairline,
                    )
                  : views,
            ),
        ];
        return _Paper(
          side: side,
          child: _Passed(
            builder: (context, passed) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (phone) ...[
                  _Strip(
                    title: title,
                    facts: facts,
                    back: back,
                    acts: acts,
                    ruled: views == null && passed,
                  ),
                  ...over,
                ] else if (!scroll)
                  ...over,
                Expanded(
                  child: scroll
                      ? SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!phone) ...over,
                              StintRoom(
                                padding: margins.copyWith(
                                  top: phone ? 20 : 0,
                                  bottom: 48 + foot,
                                ),
                                child: body,
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: margins.copyWith(top: phone ? 16 : 0),
                          child: body,
                        ),
                ),
                if (footer case final footer?)
                  Padding(
                    padding: margins.copyWith(
                      top: 12,
                      bottom: 16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: footer,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The page and what belongs to it, on two pages that face each other: each has
  /// its own head and scrolls by itself. What can be done with the page stands at
  /// the end of the second, but in a talk, which it is about.
  Widget _spread(BuildContext context, Widget side, Widget? views) =>
      LayoutBuilder(
        builder: (context, box) {
          const top = 36.0;
          final margin = math.max(
            sideOf(context),
            ((box.maxWidth - measure) / 2).floorToDouble(),
          );
          final foot = 48 + MediaQuery.paddingOf(context).bottom;
          final head = Padding(
            padding: EdgeInsets.only(top: top, bottom: views == null ? 24 : 8),
            child: _Head(
              title: title,
              facts: facts,
              back: back,
              acts: talk ? acts : const [],
            ),
          );
          final body = PagePart(child: this.body);
          return _Paper(
            side: margin,
            child: _Facing(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: scroll
                    ? [
                        Expanded(
                          child: _Scrolls(
                            foot: foot,
                            start: margin,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [head, body],
                            ),
                          ),
                        ),
                      ]
                    : [
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: margin,
                            end: _Facing.fold,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              head,
                              if (views case final views?) ...[
                                views,
                                const SizedBox(height: 20),
                              ],
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: margin,
                              end: _Facing.fold,
                            ),
                            child: body,
                          ),
                        ),
                      ],
              ),
              FocusTraversalGroup(
                policy: StintPaneTraversalPolicy(
                  requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                      ?.requestFocusCallback,
                ),
                child: _OverFoot(
                  footer: footer,
                  end: margin,
                  child: _Scrolls(
                    foot: footer == null ? foot : 24,
                    end: margin,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: top),
                        if (!talk && acts.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: _Acts(acts),
                            ),
                          ),
                        side,
                      ],
                    ),
                  ),
                ),
              ),
              whole: true,
            ),
          );
        },
      );
}

/// [child] over the [footer] of a page, which stays at its foot.
class _OverFoot extends StatelessWidget {
  const _OverFoot({
    required this.footer,
    required this.end,
    required this.child,
  });

  final Widget? footer;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) => footer == null
      ? child
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: child),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                _Facing.fold,
                12,
                end,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: footer,
            ),
          ],
        );
}

/// Tells [builder] whether the page has been scrolled past its first line, which
/// then runs under what stands over it.
class _Passed extends StatefulWidget {
  const _Passed({required this.builder});

  final Widget Function(BuildContext context, bool passed) builder;

  @override
  State<_Passed> createState() => _PassedState();
}

class _PassedState extends State<_Passed> {
  bool passed = false;

  bool _hear(ScrollMetrics metrics) {
    if (metrics.axis == Axis.vertical) {
      final now = metrics.extentBefore > 0;
      if (now != passed) setState(() => passed = now);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollUpdateNotification>(
        onNotification: (scroll) => _hear(scroll.metrics),
        child: widget.builder(context, passed),
      );
}

/// One of two pages, which scrolls by itself from its outer edge to the fold.
class _Scrolls extends StatelessWidget {
  const _Scrolls({
    required this.foot,
    this.start = _Facing.fold,
    this.end = _Facing.fold,
    required this.child,
  });

  final double foot, start, end;
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    child: StintRoom(
      padding: EdgeInsetsDirectional.only(start: start, end: end, bottom: foot),
      child: child,
    ),
  );
}

/// The paper of the book, with what the look prints on it. The fold on it runs
/// from the page's top to its foot.
class _Paper extends StatelessWidget {
  const _Paper({required this.side, required this.child});

  /// What the page leaves free at its sides: a margin rule stands there.
  final double side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final rules = t.marks.rules;
    // The entries rule the page themselves: the lines of ruled paper would run
    // through their words.
    final paper = t.marks.paper.grain == LedgerPaperGrain.feint
        ? t.marks.paper.copyWith(grain: LedgerPaperGrain.plain)
        : t.marks.paper;
    return ColoredBox(
      color: t.background,
      child: CustomPaint(
        painter: LedgerPaperPainter.draws(paper, rules)
            ? LedgerPaperPainter(
                grain: paper.grain,
                color: t.hairline,
                margin: rules.margin ? math.max(6, side - 14) : null,
                marginColor: t.danger.withValues(alpha: .45),
                rtl: Directionality.of(context) == TextDirection.rtl,
              )
            : null,
        child: ClipRect(child: RawAboveKeyboard(child: child)),
      ),
    );
  }
}

/// A page's name in the serif, what is said of it over that, and what can be
/// done at the end of the line.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    required this.facts,
    required this.back,
    required this.acts,
  });

  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final name = t.title.copyWith(fontSize: 38, height: 42 / 38);
    final words = Row(
      spacing: LedgerSpacing.s12,
      children: [
        if (back case final back?)
          context.kit.signButton(
            context,
            StudioSign.back,
            context.words.back,
            back,
          ),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LedgerSpacing.s4,
              children: [
                if (facts case final facts?)
                  Text(
                    _capitals(context, facts),
                    semanticsLabel: facts,
                    style: t.meta.copyWith(color: t.textSecondary),
                  ),
                Semantics(
                  header: true,
                  // One word is set smaller rather than broken.
                  child: title.contains(' ')
                      ? Text(title, style: name)
                      : StintTitle(title, style: name),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: LedgerSpacing.s16,
        children: [
          Expanded(child: words),
          _Acts(acts),
        ],
      ),
    );
  }
}

/// What can be done with a page. A sign at the end of them stands on the page's
/// edge, as words do.
class _Acts extends StatelessWidget {
  const _Acts(this.acts);

  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LedgerSpacing.s8,
      children: acts,
    );
    // A sign has its slot round it.
    final sign = acts.lastOrNull is _IconAct || acts.lastOrNull is LedgerBadge;
    if (!sign) return row;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.translate(offset: Offset(rtl ? -10 : 10, 0), child: row);
  }
}

/// The strip over a phone's page: the way back, the page's name and its buttons
/// in one row.
class _Strip extends StatelessWidget {
  const _Strip({
    required this.title,
    required this.facts,
    required this.back,
    required this.acts,
    required this.ruled,
  });

  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;
  final bool ruled;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Container(
      decoration: BoxDecoration(
        color: t.background,
        border: Border(
          bottom: BorderSide(
            color: ruled ? t.border : t.border.withValues(alpha: 0),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: back == null ? LedgerSpacing.s24 : LedgerSpacing.s8,
              top: LedgerSpacing.s4,
              end: LedgerSpacing.s12,
              bottom: LedgerSpacing.s4,
            ),
            child: Row(
              spacing: LedgerSpacing.s4,
              children: [
                if (back case final back?)
                  context.kit.signButton(
                    context,
                    StudioSign.back,
                    context.words.back,
                    back,
                  ),
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: StintTitle(title, style: t.barTitle),
                        ),
                        if (facts case final facts?)
                          Text(
                            facts,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySmall.copyWith(color: t.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ),
                ...acts,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two pages that face each other, the fold of the book between them from top to
/// foot.
class _Facing extends StatelessWidget {
  const _Facing(this.first, this.second, {this.whole = false});

  final Widget first, second;

  /// Whether the two are whole pages, which keep free by themselves what is at
  /// their sides.
  final bool whole;

  /// From a page's lines to the fold.
  static const fold = 40.0;

  /// The narrowest room two pages have beside each other.
  static const least = 820.0;

  /// Whether pages face each other in the window round [context].
  static bool roomIn(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 900 && !largeText(context);

  /// [child] on the first of two pages, and its [line] on to the end where the
  /// two are one.
  static Widget onFirst(Widget child, {Color? line}) {
    final rest = SizedBox(
      height: 1,
      child: line == null ? null : ColoredBox(color: line),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: child),
        SizedBox(width: 2 * fold, child: rest),
        Expanded(child: rest),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return CustomPaint(
      painter: _FoldPainter(
        line: t.border,
        shade: t.isDark ? const Color(0xFF000000) : t.textPrimary,
        depth: t.isDark ? .22 : .07,
      ),
      child: Row(
        crossAxisAlignment: whole
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: [
          Expanded(child: PagePart(child: first)),
          if (!whole) const SizedBox(width: 2 * fold),
          Expanded(child: PagePart(child: second)),
        ],
      ),
    );
  }
}

/// The fold: a line where the pages meet, and the shade they fall into it with.
/// It runs past what it stands behind, and the page cuts it.
class _FoldPainter extends CustomPainter {
  const _FoldPainter({
    required this.line,
    required this.shade,
    required this.depth,
  });

  final Color line, shade;
  final double depth;

  static const _reach = 5000.0, _fall = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = (size.width / 2).roundToDouble();
    for (final way in [-1.0, 1.0]) {
      final strip = Rect.fromLTRB(
        math.min(middle, middle + way * _fall),
        -_reach,
        math.max(middle, middle + way * _fall),
        size.height + _reach,
      );
      canvas.drawRect(
        strip,
        Paint()
          ..shader = LinearGradient(
            begin: way < 0 ? Alignment.centerRight : Alignment.centerLeft,
            end: way < 0 ? Alignment.centerLeft : Alignment.centerRight,
            colors: [
              shade.withValues(alpha: depth),
              shade.withValues(alpha: depth * .3),
              shade.withValues(alpha: 0),
            ],
            stops: const [0, .35, 1],
          ).createShader(strip),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(middle, -_reach, 1, size.height + 2 * _reach),
      Paint()..color = line,
    );
  }

  @override
  bool shouldRepaint(_FoldPainter old) =>
      old.line != line || old.shade != shade || old.depth != depth;
}

/// What belongs to the page under it and stands on the page that faces it.
class _Folds extends InheritedWidget {
  const _Folds({required this.side, required super.child});

  final Widget? side;

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Folds>()?.side;

  @override
  bool updateShouldNotify(_Folds old) => old.side != side;
}

/// Hours and minutes, each in a column of its own, as a book has pounds and
/// pence. Under [_HoursRules] they stand between its lines.
class _HoursCell extends StatelessWidget {
  const _HoursCell(this.minutes, {this.style});

  /// Null leaves the columns empty.
  final int? minutes;
  final TextStyle? style;

  /// How wide each of the two columns is.
  static double columnOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(34).ceilToDouble();

  /// What stays free after them.
  static const end = 28.0;

  static double widthOf(BuildContext context) => 2 * columnOf(context) + end;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme,
        w = context.words,
        column = columnOf(context);
    final minutes = this.minutes;
    Widget figure(String text) => SizedBox(
      width: column,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 7),
        child: Text(
          text,
          textAlign: TextAlign.end,
          maxLines: 1,
          softWrap: false,
          style: t.amount.merge(style),
        ),
      ),
    );
    return SizedBox(
      width: widthOf(context),
      child: minutes == null
          ? null
          : Semantics(
              label: w.duration(minutes),
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  figure(w.number(minutes ~/ 60)),
                  figure(
                    [
                      if (minutes % 60 < 10) w.number(0),
                      w.number(minutes % 60),
                    ].join(),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The lines of the hours' columns, down everything that stands in [child]: two
/// before the hours, one between them and the minutes, one after.
class _HoursRules extends StatelessWidget {
  const _HoursRules({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final column = _HoursCell.columnOf(context);
    return _ColumnRules(
      const [_HoursCell.end] +
          [
            _HoursCell.end + column,
            _HoursCell.end + 2 * column,
            _HoursCell.end + 2 * column + 3,
          ],
      child: child,
    );
  }
}

/// Lines from top to foot of [child], each so far [fromEnd]: a book rules its
/// columns in red.
class _ColumnRules extends StatelessWidget {
  const _ColumnRules(this.fromEnd, {required this.child});

  final List<double> fromEnd;
  final Widget child;

  static Color colorOf(LedgerThemeData t) =>
      Color.lerp(t.background, t.danger, t.isDark ? .5 : .42)!;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _ColumnRulesPainter(
      color: colorOf(context.ledgerTheme),
      fromEnd: fromEnd,
      rtl: Directionality.of(context) == TextDirection.rtl,
    ),
    child: child,
  );
}

class _ColumnRulesPainter extends CustomPainter {
  const _ColumnRulesPainter({
    required this.color,
    required this.fromEnd,
    required this.rtl,
  });

  final Color color;
  final List<double> fromEnd;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final far in fromEnd) {
      final at = (rtl ? far : size.width - far - 1).roundToDouble();
      canvas.drawRect(Rect.fromLTWH(at, 0, 1, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_ColumnRulesPainter old) =>
      old.color != color || !listEquals(old.fromEnd, fromEnd) || old.rtl != rtl;
}

/// The head of a list whose hours stand in columns: what it holds, and which
/// column is which.
class _HoursHead extends StatelessWidget {
  const _HoursHead(this.title, {this.note});

  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, w = context.words;
    // The units as they are written after a figure: 1h 1m.
    final units = [
      for (final part in w.durationParts(61))
        if (part.isUnit) part.text.trim(),
    ];
    final column = _HoursCell.columnOf(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: t.headRule),
          bottom: BorderSide(color: t.hairline),
        ),
      ),
      // Its title stands on one line with that of the page beside it.
      padding: const EdgeInsets.only(top: 11, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              // Enlarged, the note stands under the title.
              child: Flex(
                direction: largeText(context) ? Axis.vertical : Axis.horizontal,
                mainAxisSize: largeText(context)
                    ? MainAxisSize.min
                    : MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: largeText(context)
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: Text(
                        _capitals(context, title),
                        semanticsLabel: title,
                        style: t.label,
                      ),
                    ),
                  ),
                  if (note case final note?)
                    Text(note, style: t.meta.copyWith(color: t.textSecondary)),
                ],
              ),
            ),
          ),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final unit in units.take(2))
                  SizedBox(
                    width: column,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 7),
                      child: Text(
                        unit,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        softWrap: false,
                        style: t.meta.copyWith(color: t.textSecondary),
                      ),
                    ),
                  ),
                const SizedBox(width: _HoursCell.end),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What a column comes to, under the double rule that closes it.
class _Sum extends StatelessWidget {
  const _Sum(this.label, this.minutes, {this.note});

  final String label;
  final int minutes;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, rules = t.marks.rules;
    final rule = BorderSide(color: t.headRule);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rules.totals != LedgerTotalRule.none)
            Container(
              height: rules.totals == LedgerTotalRule.double ? 4 : 1,
              decoration: BoxDecoration(
                border: Border(
                  top: rule,
                  bottom: rules.totals == LedgerTotalRule.double
                      ? rule
                      : BorderSide.none,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: LedgerSpacing.s2,
                    children: [
                      Text(label, style: t.rowTitle.semibold),
                      if (note case final note?)
                        Text(
                          note,
                          style: t.bodySmall.copyWith(color: t.textSecondary),
                        ),
                    ],
                  ),
                ),
                _HoursCell(
                  minutes,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
