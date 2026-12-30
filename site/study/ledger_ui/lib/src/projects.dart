part of '../stint_ledger.dart';

extension _Projects on _WorkspaceState {
  /// The studio's accounts, a line for each project, or the team.
  Widget overview() => _Page(
    title: w.projects,
    folded: c.projectView == ProjectView.team && _Facing.roomIn(context),
    turns: _Facing.roomIn(context),
    acts: [
      if (context.isPhone)
        _IconAct(icon: LucideIcons.plus, label: w.newProject, act: newProject)
      else
        LedgerButton(
          Text(w.newProject),
          icon: const Icon(LucideIcons.plus),
          size: LedgerButtonSize.medium,
          onPressed: newProject,
        ),
      ?searchAct,
    ],
    views: _Tabs(
      key: projectTabs,
      open: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      names: [w.projects, w.team],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _Accounts(),
    ),
  );
}

/// The projects under way as the accounts of a book: whose each is and how far,
/// and in ruled columns the hours used, the hours agreed and the hours left,
/// which add up at the foot. The ones delivered stand under them.
class _Accounts extends StatelessWidget {
  const _Accounts();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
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
      builder: (context, box) {
        final columns =
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 860;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LedgerSpacing.s40,
          children: [
            if (columns)
              _AccountsTable(under)
            else
              kit.list(
                context,
                rows: [for (final plan in under) ProjectRow(plan)],
              ),
            if (delivered.isNotEmpty && columns)
              _AccountsTable(
                delivered,
                title: w.stageName(ProjectStage.delivered),
              )
            else if (delivered.isNotEmpty)
              kit.list(
                context,
                title: w.stageName(ProjectStage.delivered),
                rows: [for (final plan in delivered) ProjectRow(plan)],
              ),
          ],
        );
      },
    );
  }
}

class _AccountsTable extends StatelessWidget {
  const _AccountsTable(this.plans, {this.title});

  final List<ProjectPlan> plans;

  /// What the projects have in common, over their names.
  final String? title;

  static double _columnOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(92).ceilToDouble();

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, c = context.crew.c, w = c.words;
    final quiet = t.bodySmall.copyWith(color: t.textSecondary);
    // The lines show whole hours, and what they come to is the sum of those.
    final used = plans.fold(
      0,
      (sum, plan) => sum + _whole(c.minutesOn(plan.project)),
    );
    final agreed = plans.fold(0, (sum, plan) => sum + plan.budget);
    final column = _columnOf(context);
    return _ColumnRules(
      [column, 2 * column, 3 * column, 3 * column + 3],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Rule(strong: true),
          ExcludeSemantics(
            child: _AccountCells(
              pad: 9,
              cells: [
                if (title case final title?)
                  Text(_capitals(context, title), style: t.label)
                else
                  Text(w.name, maxLines: 1, style: quiet),
                for (final name in [w.stage, w.due, w.team])
                  Text(title == null ? name : '', maxLines: 1, style: quiet),
              ],
              figures: [
                for (final name in [w.hoursSeries, w.budget, w.leftOver])
                  Text(name, maxLines: 1, style: quiet),
              ],
            ),
          ),
          for (final plan in plans) ...[const _Rule(), _AccountLine(plan)],
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Rule(strong: true),
                if (t.marks.rules.totals == LedgerTotalRule.double) ...[
                  const SizedBox(height: 2),
                  const _Rule(strong: true),
                ],
                _AccountCells(
                  cells: [
                    Text(w.total, style: t.rowTitle.semibold),
                    const SizedBox.shrink(),
                    const SizedBox.shrink(),
                    const SizedBox.shrink(),
                  ],
                  figures: [
                    for (final minutes in [used, agreed, agreed - used])
                      Text(
                        w.wholeHours(minutes),
                        style: t.amount.semibold.copyWith(
                          color: minutes < 0 ? t.over : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The cells of a line: what it is about, then its figures in their columns.
class _AccountCells extends StatelessWidget {
  const _AccountCells({
    required this.cells,
    required this.figures,
    this.pad = 14,
  });

  final List<Widget> cells, figures;
  final double pad;

  static const _flex = [28, 14, 12, 30];

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: pad),
    child: Row(
      children: [
        for (final (i, cell) in cells.indexed)
          Expanded(
            flex: _flex[i],
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: cell,
              ),
            ),
          ),
        for (final figure in figures)
          SizedBox(
            width: _AccountsTable._columnOf(context),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: figure,
              ),
            ),
          ),
      ],
    ),
  );
}

/// A project as a line of the accounts, and what waits for Maya in it.
class _AccountLine extends StatelessWidget {
  const _AccountLine(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, crew = context.crew, c = crew.c;
    final w = c.words, id = plan.project;
    final used = _whole(c.minutesOn(id)), left = plan.budget - used;
    final needs = crew.needsIn(id);
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: _Line.reach, vertical: 1),
      row: LedgerPressable(
        role: LedgerPressRole.link,
        borderRadius: _Line.cornersOf(t),
        ringInsets: _Line.focusRoom,
        onTap: () => context.host.openRoom(id),
        semanticLabel: [
          c.projectName(id),
          w.stageName(plan.stage),
          w.usedOfBudget(used, plan.budget),
          if (needs > 0) w.waitingForYou(needs),
          teamWords(context, id),
        ].join(w.listSeparator),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _Line.reach,
            vertical: 1,
          ),
          child: _AccountCells(
            cells: [
              Row(
                spacing: LedgerSpacing.s12,
                children: [
                  _ProjectMark(id, small: true),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: LedgerSpacing.s2,
                      children: [
                        Text(c.projectName(id), style: t.rowTitle),
                        Facts([c.clientName(plan.client)]),
                      ],
                    ),
                  ),
                  if (needs > 0) context.kit.badge(needs, ''),
                ],
              ),
              Text(w.stageName(plan.stage), style: t.body),
              Text(w.shortDate(plan.end), style: t.body),
              TeamFaces(
                ['maya', ...crew.roomOf(id).members],
                size: _markWidth,
                gap: LedgerSpacing.s4,
                face: (who) => _Face(who, size: _markWidth),
                more: (count) => _Face.more(count, size: _markWidth),
              ),
            ],
            figures: [
              Text(w.wholeHours(used), style: t.amount),
              Text(w.wholeHours(plan.budget), style: t.amount),
              Text(
                w.wholeHours(left),
                style: t.amount.copyWith(color: left < 0 ? t.over : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
