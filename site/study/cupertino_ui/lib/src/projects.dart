part of '../stint_cupertino.dart';

extension _Projects on _WorkspaceState {
  /// The projects as a list, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [_SignAct(StudioSign.add, w.newProject, newProject), ?searchAct],
    under: kit.views(
      context,
      StudioViews(
        label: w.projects,
        names: [w.projects, w.team],
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectList(),
    ),
  );
}

/// The projects under way, each with its hours in its own colour, as Settings
/// shows what an app takes; the ones delivered under them.
class _ProjectList extends StatelessWidget {
  const _ProjectList();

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 28,
      children: [
        for (final delivered in [false, true])
          if (plans.where((plan) => plan.delivered == delivered).toList()
              case final some when some.isNotEmpty)
            delivered
                ? kit.list(
                    context,
                    title: w.stageName(ProjectStage.delivered),
                    rows: [for (final plan in some) ProjectRow(plan)],
                  )
                : Column(
                    spacing: 12,
                    children: [for (final plan in some) _ProjectGroup(plan)],
                  ),
      ],
    );
  }
}

/// A project at a glance: how far it is, its hours, until when, who is on it,
/// and what waits for Maya in it.
class _ProjectGroup extends StatelessWidget {
  const _ProjectGroup(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final quiet = context.type(15).copyWith(color: context.quiet);
    final (_, hue) = _ProjectMark.of(context, id);
    return _Press(
      label: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      onPressed: () => context.host.openRoom(id),
      builder: (context, pressed) => _Group(
        color: pressed
            ? Color.alphaBlend(
                context.ios(CupertinoColors.systemFill),
                context.ios(CupertinoColors.secondarySystemGroupedBackground),
              )
            : null,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 12,
              children: [
                _ProjectMark(id, size: 40),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.projectName(id),
                        style: context.type(17, FontWeight.w600),
                      ),
                      Text(
                        [
                          c.clientName(plan.client),
                          w.stageName(plan.stage),
                        ].join(w.dot),
                        style: quiet,
                      ),
                    ],
                  ),
                ),
                if (needs > 0) _Count(needs, waits: true),
                const CupertinoListTileChevron(),
              ],
            ),
            const SizedBox(height: 14),
            _Spent(used, of: plan.budget, hue: context.ios(hue)),
            const SizedBox(height: 8),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(w.usedOfBudget(used, plan.budget), style: quiet),
                ),
                Text(w.shortDate(plan.end), style: quiet),
              ],
            ),
            const SizedBox(height: 12),
            TeamFaces(
              ['maya', ...crew.roomOf(id).members],
              size: 28,
              gap: 4,
              face: (who) => _Face(who, size: 28),
              more: (count) => _Face.more(count, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}
