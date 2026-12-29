part of '../stint_terminal.dart';

extension _Projects on _WorkspaceState {
  /// The projects as a list of processes, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      if (context.isPhone)
        _SignKey(
          _signs[StudioSign.add]!,
          label: w.newProject,
          onPressed: newProject,
        )
      else
        _Key(TermButton(label: Text(w.newProject), onPressed: newProject)),
      ?searchAct,
    ],
    views: TermTabBar(
      key: projectTabs,
      showNumbers: false,
      selectedIndex: c.projectView.index,
      onTap: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [Text(w.projects), Text(w.team)],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectList(),
    ),
  );
}

/// The projects under way, a line for each with its figures in columns, as a
/// monitor lists what runs; the ones delivered under them.
class _ProjectList extends StatelessWidget {
  const _ProjectList();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final grid = context.termGrid;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    if (plans.isEmpty) {
      return kit.empty(
        context,
        title: w.nothingHere,
        act: w.newProject,
        sign: StudioSign.project,
        onAct: context.host.newProject,
      );
    }
    final under = plans.where((plan) => !plan.delivered).toList();
    final delivered = plans.where((plan) => plan.delivered).toList();
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (grid.colsIn(box.maxWidth) >= 96)
            TermPane(
              title: Text(w.projects),
              trailing: Text(w.number(under.length)),
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: _Columns([
                      for (final name in [
                        w.name,
                        w.stage,
                        w.hoursSeries,
                        w.due,
                        w.team,
                      ])
                        Text(
                          name,
                          maxLines: 1,
                          style: context.termTheme.dimStyle,
                        ),
                    ]),
                  ),
                  for (final plan in under) _ProjectLine(plan),
                ],
              ),
            )
          else
            kit.list(
              context,
              title: w.projects,
              aside: w.number(under.length),
              rows: [for (final plan in under) ProjectRow(plan)],
            ),
          if (delivered.isNotEmpty)
            kit.list(
              context,
              title: w.stageName(ProjectStage.delivered),
              rows: [for (final plan in delivered) ProjectRow(plan)],
            ),
        ],
      ),
    );
  }
}

/// The five columns of the projects' list, in cells.
class _Columns extends StatelessWidget {
  const _Columns(this.cells);

  final List<Widget> cells;

  static const _shares = [30, 14, 36, 10, 24];

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: grid.cellWidth),
      child: LayoutBuilder(
        builder: (context, box) {
          final all = grid.colsIn(box.maxWidth) - 2 * (cells.length - 1);
          final sum = _shares.reduce((a, b) => a + b);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: grid.cols(2),
            children: [
              for (final (i, cell) in cells.indexed)
                if (i == 0)
                  Expanded(child: cell)
                else
                  SizedBox(
                    width: grid.cols(all * _shares[i] ~/ sum),
                    child: cell,
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// A project at a glance: how far it is, its hours against its budget, until
/// when, who is on it, and what waits for Maya in it.
class _ProjectLine extends StatelessWidget {
  const _ProjectLine(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final share = plan.budget == 0 ? 0.0 : used / plan.budget;
    return RawButton(
      onPressed: () => context.host.openRoom(id),
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) {
        final focused = states.contains(WidgetState.focused);
        final over =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        return DecoratedBox(
          decoration: BoxDecoration(
            border: focused
                ? Border.all(
                    color: ink.accent,
                    width: 2 * termStrokeWidth(ink, grid),
                  )
                : null,
          ),
          child: _Columns([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: grid.cellWidth,
                  children: [
                    _ProjectMark(id),
                    Flexible(
                      child: Text(
                        c.projectName(id),
                        style: ink.boldStyle.copyWith(
                          color: over ? ink.accent : null,
                        ),
                      ),
                    ),
                    if (needs > 0)
                      context.kit.badge(needs, w.waitingForYou(needs)),
                  ],
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(start: grid.cols(2)),
                  child: Facts([c.clientName(plan.client)]),
                ),
              ],
            ),
            Text(w.stageName(plan.stage)),
            LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TermProgressBar(
                    value: share.clamp(0.0, 1.0),
                    cols: grid.colsIn(box.maxWidth),
                    showPercent: false,
                    color: share > 1 ? ink.danger : null,
                  ),
                  Facts([w.usedOfBudget(used, plan.budget)]),
                ],
              ),
            ),
            Text(w.shortDate(plan.end)),
            TeamFaces(
              ['maya', ...crew.roomOf(id).members],
              size: grid.cols(_Face.cols),
              height: grid.lineHeight,
              gap: grid.cellWidth,
              face: (who) => _Face(who),
              more: (count) => _Face.more(count),
            ),
          ]),
        );
      },
    );
  }
}
