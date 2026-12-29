part of '../stint_carbon.dart';

enum _Ground { card, group }

/// What a part of a page stands on already: a tile, or a place in a table.
class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// The head of a part of a page: its name, and how much is in it.
class _Band extends StatelessWidget {
  const _Band(this.title, {this.end, this.plain = false});

  final String title;
  final Widget? end;

  /// Whether it stands on the ground of what is under it: over a table's own
  /// head, or over some of its rows.
  final bool plain;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: plain ? context.colors.layer01 : context.colors.layerAccent01,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: context.look.fieldHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          spacing: 16,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: context.type.headingCompact01),
              ),
            ),
            if (end case final end?)
              DefaultTextStyle.merge(
                style: context.kit.text(context).small,
                child: end,
              ),
          ],
        ),
      ),
    ),
  );
}

/// The columns of a table, the same in its head and in every row, and at the end
/// the room of what is pressed there.
class _Cells extends StatelessWidget {
  const _Cells(this.shares, {required this.cells, this.endWidth = 0});

  final List<int> shares;
  final List<Widget> cells;
  final double endWidth;

  /// Whether a table has room for its columns, or its rows stand in two lines.
  static bool fit(BuildContext context, double width) =>
      width / MediaQuery.textScalerOf(context).scale(1) >= 760;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    children: [
      for (final (i, cell) in cells.indexed)
        Expanded(flex: shares[i], child: cell),
      if (endWidth > 0) SizedBox(width: endWidth),
    ],
  );
}

/// A column's name in a table's head, and what a press on it does.
class _Column {
  const _Column(this.name, {this.onSort, this.sorted, this.end = false});

  final String name;
  final VoidCallback? onSort;

  /// Whether the rows go by it, from the least or the first (true) or from the
  /// most; null where they don't.
  final bool? sorted;

  /// Whether its figures end the column.
  final bool end;
}

/// Carbon's head of a table: the names of its columns, and an arrow on the one its
/// rows go by.
class _TableHead extends StatelessWidget {
  const _TableHead(this.shares, {required this.columns, this.endWidth = 0});

  final List<int> shares;
  final List<_Column> columns;
  final double endWidth;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.layerAccent01,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _Cells(
        shares,
        endWidth: endWidth,
        cells: [for (final column in columns) _HeadCell(column)],
      ),
    ),
  );
}

class _HeadCell extends StatelessWidget {
  const _HeadCell(this.column);

  final _Column column;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, w = context.words;
    final _Column(:name, :onSort, :sorted, :end) = column;
    Widget cell(Set<WidgetState> states) {
      final sign = switch (sorted) {
        true => CarbonIcons.arrowUp,
        false => CarbonIcons.arrowDown,
        null
            when states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) =>
          CarbonIcons.arrowsVertical,
        null => null,
      };
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: context.look.fieldHeight),
        child: Row(
          mainAxisAlignment: end
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          spacing: 8,
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.headingCompact01,
              ),
            ),
            if (sign != null) CarbonIcon(sign, size: 16, color: c.iconPrimary),
          ],
        ),
      );
    }

    if (onSort == null) return cell(const {});
    return RawButton(
      onPressed: onSort,
      semanticLabel: [w.sort, name].join(w.listSeparator),
      semanticSelected: sorted != null,
      excludeSemantics: true,
      builder: (context, states, _) => CarbonFocusBorder(
        shown: states.contains(WidgetState.focused),
        child: cell(states),
      ),
    );
  }
}

/// How far a task is, as Carbon signs a status: still, whoever is at work on it.
class _StageSign extends StatelessWidget {
  const _StageSign(this.stage);

  final Stage stage;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (stage == Stage.needsYou) {
      return context.kit.state(RawWorkState.needsYou);
    }
    final (icon, color) = switch (stage) {
      Stage.done => (CarbonIcons.checkmarkFilled, c.supportSuccess),
      Stage.todo => (CarbonIcons.circleDash, c.iconSecondary),
      _ => (CarbonIcons.inProgress, c.interactive),
    };
    return CarbonIcon(icon, size: 16, color: color);
  }
}

/// The table of tasks: what each is, its project, what goes on with it and when it
/// is due; who does it and the row's menu at the end. A narrower one leaves out the
/// project, then what goes on.
class _TaskTable {
  const _TaskTable(this.width);

  final double width;

  static const _end = 80.0;

  /// The columns there is room for, by their shares.
  List<(_TaskCell, int)> _columns(BuildContext context) {
    final room = width / MediaQuery.textScalerOf(context).scale(1);
    return [
      (_TaskCell.title, 6),
      if (room >= 760) (_TaskCell.project, 3),
      if (room >= 560) (_TaskCell.status, 4),
      (_TaskCell.due, room >= 560 ? 2 : 3),
    ];
  }

  Widget head(BuildContext context, StudioHost host) {
    final c = host.c, w = host.w, columns = _columns(context);
    _Column by(TaskSort sort) => _Column(
      w.sortName(sort),
      sorted: c.filters.sort == sort ? true : null,
      onSort: () => c.filter((f) => f.sort = sort),
    );
    return _TableHead(
      [for (final (_, share) in columns) share],
      endWidth: _end,
      columns: [
        for (final (cell, _) in columns)
          switch (cell) {
            _TaskCell.title => by(TaskSort.title),
            _TaskCell.project => _Column(w.project),
            _TaskCell.status => _Column(w.status),
            _TaskCell.due => by(TaskSort.due),
          },
      ],
    );
  }

  Widget cells(BuildContext context, TaskRow row, Widget? mark, Widget name) {
    final crew = row.host.crew, w = row.host.w, task = row.task;
    final stage = crew.stageOf(task), columns = _columns(context);
    Widget line(String words) =>
        Text(words, maxLines: 1, overflow: TextOverflow.ellipsis);
    return _Cells(
      [for (final (_, share) in columns) share],
      endWidth: _end,
      cells: [
        for (final (cell, _) in columns)
          switch (cell) {
            _TaskCell.title => Row(
              spacing: 16,
              children: [
                ?mark,
                Expanded(child: name),
              ],
            ),
            _TaskCell.project => line(crew.c.projectName(task.project)),
            _TaskCell.status => Row(
              spacing: 8,
              children: [
                _StageSign(stage),
                Expanded(
                  child: SaysHowFar(
                    task.id,
                    builder: (context) =>
                        line(crew.doingOf(task.id) ?? w.taskStage(stage)),
                  ),
                ),
              ],
            ),
            _TaskCell.due => line(w.shortDate(task.due)),
          },
      ],
    );
  }
}

enum _TaskCell { title, project, status, due }

/// Rows on one ground with a line between them.
class _Group extends StatelessWidget {
  const _Group(this.rows, {this.ruled = true});

  final List<Widget> rows;
  final bool ruled;

  @override
  Widget build(BuildContext context) => _On(
    _Ground.group,
    child: ColoredBox(
      color: context.colors.layer01,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0 && ruled) const _Rule(),
            row,
          ],
        ],
      ),
    ),
  );
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.colors.borderSubtle01),
  );
}

/// A tile. Its fields take the next layer's colour.
class _Tile extends StatelessWidget {
  const _Tile({this.padding = const EdgeInsets.all(16), required this.child});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.layer01,
    child: CarbonLayer(
      level: 1,
      // Its room hears a press beside a sign that ends on the edge.
      child: StintRoom(
        padding: padding,
        child: _On(_Ground.card, child: child),
      ),
    ),
  );
}

/// A part of a page: its head, and what it holds right under it.
class _Part extends StatelessWidget {
  const _Part({
    required this.title,
    this.end,
    this.plain = false,
    required this.child,
  });

  final String title;
  final Widget? end;
  final bool plain;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Band(title, end: end, plain: plain),
      child,
    ],
  );
}

/// The light Carbon lays under a row an agent is behind: from its start to its
/// middle.
class _AiLight extends StatelessWidget {
  const _AiLight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [Color(0x294589FF), Color(0x004589FF)],
        stops: [0, .5],
      ),
    ),
    child: child,
  );
}

/// The columns of the register on Today: who, what, where, for how long, and a
/// key at the end.
class _WorkCells extends StatelessWidget {
  const _WorkCells({
    required this.who,
    required this.what,
    required this.where,
    required this.time,
    required this.end,
  });

  final String who;
  final Widget what, where, time;
  final Widget end;

  /// Where the second column begins.
  static const double before = 152;

  static bool fit(BuildContext context, double width) =>
      width / MediaQuery.textScalerOf(context).scale(1) >= 640;

  @override
  Widget build(BuildContext context) {
    final agent = agentOf(who) != null;
    return Row(
      children: [
        SizedBox(
          width: before,
          child: Row(
            spacing: 12,
            children: [
              ExcludeSemantics(child: context.kit.face(context, who, size: 24)),
              Flexible(
                child: Text(
                  context.crew.shortName(who),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.bodyCompact01,
                ),
              ),
              if (agent) const _AiLabel(),
              const SizedBox(width: 4),
            ],
          ),
        ),
        Expanded(flex: 5, child: what),
        const SizedBox(width: 16),
        Expanded(flex: 2, child: where),
        const SizedBox(width: 16),
        SizedBox(
          // A long day's in every language and text size.
          width: math.max(
            56,
            textWidth(
              context,
              context.words.duration(10 * 60 + 59),
              context.kit.text(context).small,
            ),
          ),
          child: Align(alignment: AlignmentDirectional.centerEnd, child: time),
        ),
        SizedBox(
          width: 48,
          child: Align(alignment: AlignmentDirectional.centerEnd, child: end),
        ),
      ],
    );
  }
}
